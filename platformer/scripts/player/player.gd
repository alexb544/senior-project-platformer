class_name Player
extends CharacterBody2D

@export var speed        : float =   200.0
@export var acceleration : float =  1400.0
@export var deceleration : float =  2200.0

var gravity    : float = 1000.0
var dir_facing : float = 1.0
var direction  : Vector2 = Vector2.ZERO

var has_dashed      : bool = false
var was_on_floor    : bool = true
var can_double_jump : bool = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var state_machine: StateMachine = %StateMachine
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var playback: AnimationNodeStateMachinePlayback = animation_tree.get("parameters/playback")
@onready var camera: Camera2D = $Camera2D

@onready var dash_cooldown : Timer = %DashCooldownTimer
@onready var coyote_timer  : Timer = %CoyoteTimer

@onready var collision_shape      : CollisionShape2D = $CollisionShape2D
@onready var ledge_climb_ray_cast : RayCast2D = %LedgeClimbRayCast
@onready var ledge_space_ray_cast : RayCast2D = %LedgeSpaceRayCast
@onready var wall_slide_ray_cast  : RayCast2D = %WallSlideRayCast


func _ready() -> void:
	animation_tree.active = true
	ledge_climb_ray_cast.add_exception(self)

	if state_machine.initial_state:
		state_machine.change_state(state_machine.initial_state)


func _physics_process(_delta: float) -> void:
	direction.x = Input.get_axis("left", "right")
	was_on_floor = is_on_floor()
	
	# reset double jump
	if is_on_floor():
		can_double_jump = true

	move_and_slide()
	update_animations()

	# must check after move_and_slide() to see if player fell
	if was_on_floor and not is_on_floor() and velocity.y >= 0:
		coyote_timer.start()


func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta


func update_animations():
	animation_tree.set("parameters/move/blend_position", direction.x)

	if state_machine.current_state is JumpState:
		animation_tree.set("parameters/jump/blend_position", clamp(velocity.y / 600.0, -1.0, 1.0))

	elif state_machine.current_state is FallState:
		animation_tree.set("parameters/jump/blend_position", 1.0)


func handle_movement(dir: float = 0.0) -> void:
	if dir == 0:
		dir = signf(Input.get_axis("left", "right"))
	
	set_facing_direction(dir)
	velocity.x = dir * speed


func set_facing_direction(dir_x: float) -> void:
	if dir_x:
		# prevent the player's sprite from turning mid-dash
		if state_machine.current_state != DashState:
			dir_facing = dir_x

		sprite.flip_h = dir_x < 0

		# update raycast for ledge grab
		ledge_climb_ray_cast.position.x = dir_x * absf(ledge_climb_ray_cast.position.x)
		ledge_climb_ray_cast.target_position.x = dir_x * absf(ledge_climb_ray_cast.target_position.x)
		ledge_climb_ray_cast.force_raycast_update()

		# update raycast for wall slide
		wall_slide_ray_cast.position.x = dir_x * absf(wall_slide_ray_cast.position.x)
		wall_slide_ray_cast.target_position.x = dir_x * absf(wall_slide_ray_cast.target_position.x)
		wall_slide_ray_cast.force_raycast_update()



func _on_dash_cooldown_timer_timeout() -> void:
	has_dashed = false


func is_input_toward_facing() -> bool:
	return signf(Input.get_axis("left", "right")) == dir_facing


func is_ledge() -> bool:
	return is_on_wall_only() and \
		ledge_climb_ray_cast.is_colliding() and \
		ledge_climb_ray_cast.get_collision_normal().is_equal_approx(Vector2.UP)


func is_space() -> bool:
	ledge_space_ray_cast.global_position = ledge_climb_ray_cast.get_collision_point()
	ledge_space_ray_cast.force_raycast_update()
	return not ledge_space_ray_cast.is_colliding()


func get_ledge_climb_offset() -> Vector2:
	var shape := collision_shape.shape as CapsuleShape2D
	return Vector2(shape.radius * 2.0, -shape.height * 0.5)


func can_wall_slide() -> bool:
	return is_on_wall_only() and wall_slide_ray_cast.is_colliding()