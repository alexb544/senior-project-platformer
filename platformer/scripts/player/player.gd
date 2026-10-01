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


func handle_movement():
	if direction.x:
		# prevent the player's sprite from turning mid-dash
		if state_machine.current_state != DashState:
			dir_facing = direction.x

		sprite.flip_h = direction.x < 0

		# update raycast for ledge grab
		ledge_climb_ray_cast.position.x = direction.x * absf(ledge_climb_ray_cast.position.x)
		ledge_climb_ray_cast.target_position.x = direction.x * absf(ledge_climb_ray_cast.target_position.x)
		ledge_climb_ray_cast.force_raycast_update()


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
	var ledge_position := ledge_climb_ray_cast.get_collision_point()
	var shape := collision_shape.shape as CapsuleShape2D

	var bottom_offset := collision_shape.position.y + shape.height * 0.5
	var horizontal_offset := shape.radius * 2.0 - 10

	return Vector2(
		ledge_position.x + horizontal_offset * dir_facing, 
		ledge_position.y - bottom_offset
	)