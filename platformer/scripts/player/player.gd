class_name Player
extends CharacterBody2D

@export var base_speed   : float =   200.0
@export var acceleration : float =  1400.0
@export var deceleration : float =  2200.0

var facing_direction : float = 1.0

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
	was_on_floor = is_on_floor()
	
	move_and_slide()
	update_animations()

	# Check after move_and_slide() if player just fell
	if was_on_floor and not is_on_floor() and velocity.y >= 0:
		coyote_timer.start()


func update_animations():
	animation_tree.set("parameters/move/blend_position", velocity.x)

	if state_machine.current_state is JumpState:
		animation_tree.set("parameters/jump/blend_position", clamp(velocity.y / 600.0, -1.0, 1.0))

	elif state_machine.current_state is FallState:
		animation_tree.set("parameters/jump/blend_position", 1.0)


func handle_movement(delta: float = base_speed, input_direction: float = 0.0) -> void:
	if input_direction == 0:
		input_direction = signf(Input.get_axis("left", "right"))
	
	set_facing_direction(input_direction)
	velocity.x = move_toward(
		velocity.x,
		input_direction * base_speed,
		acceleration * delta
	)


func set_facing_direction(direction: float) -> void:
	if direction:
		if state_machine.current_state != DashState: # prevents sprite flip-h mid dash
			facing_direction = direction

		sprite.flip_h = direction < 0

		# Update ledge grab raycast
		ledge_climb_ray_cast.position.x = direction * absf(ledge_climb_ray_cast.position.x)
		ledge_climb_ray_cast.target_position.x = direction * absf(ledge_climb_ray_cast.target_position.x)
		ledge_climb_ray_cast.force_raycast_update()

		# Update wall slide raycast
		wall_slide_ray_cast.position.x = direction * absf(wall_slide_ray_cast.position.x)
		wall_slide_ray_cast.target_position.x = direction * absf(wall_slide_ray_cast.target_position.x)
		wall_slide_ray_cast.force_raycast_update()


func _on_dash_cooldown_timer_timeout() -> void:
	has_dashed = false


func is_input_toward_facing() -> bool:
	return signf(Input.get_axis("left", "right")) == facing_direction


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