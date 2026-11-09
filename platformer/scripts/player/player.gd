class_name Player
extends CharacterBody2D


@export var base_speed        : float = 200.0
@export var acceleration      : float = 1500.0
@export var deceleration      : float = 2000.0
@export var turn_acceleration : float = 4000.0


@export var apex_threshold: float = 100.0
@export var apex_gravity_multiplier: float = 0.40


var facing_direction: float = 1.0


var is_jump_buffered : bool = false
var can_double_jump  : bool = false
var can_dash         : bool = true
var was_on_floor     : bool = true


@export var max_air_dashes: int = 2
var air_dashes_remaining: int = 2


# DASH PROGRESSION
var permanent_speed_bonus: float = 0.0
var dash_momentum: float = 0.0


# RESPAWN
var respawn_point: Vector2 = Vector2.ZERO


# BOOST PAD
var boost_timer: float = 0.0
var boost_strength: float = 0.0


@onready var state_machine: StateMachine = %StateMachine
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var playback: AnimationNodeStateMachinePlayback = animation_tree.get("parameters/playback")
@onready var camera: Camera2D = $Camera2D


# Timers
@onready var dash_cooldown     : Timer = %DashCooldownTimer
@onready var coyote_timer      : Timer = %CoyoteTimer
@onready var jump_buffer_timer : Timer = %JumpBufferTimer


# RayCast2Ds
@onready var ledge_climb_ray_cast : RayCast2D = %LedgeClimbRayCast
@onready var ledge_space_ray_cast : RayCast2D = %LedgeSpaceRayCast
@onready var wall_slide_ray_cast  : RayCast2D = %WallSlideRayCast




func _ready() -> void:
	animation_tree.active = true
	ledge_climb_ray_cast.add_exception(self)

	respawn_point = global_position

	if state_machine.initial_state:
		state_machine.change_state(state_machine.initial_state)




func _physics_process(_delta: float) -> void:
	was_on_floor = is_on_floor()

	if Input.is_action_just_pressed("restart"):
		respawn_at(respawn_point)

	if is_on_floor():
		air_dashes_remaining = max_air_dashes

	# Save jump input for buffer
	if not is_on_floor() and Input.is_action_just_pressed("jump"):
		is_jump_buffered = true
		jump_buffer_timer.start()

	# BOOST PAD
	if boost_timer > 0.0:
		velocity.x = boost_strength * facing_direction
		boost_timer -= _delta

	# DASH MOMENTUM DECAY
	if dash_momentum > 0.0:
		dash_momentum = move_toward(
			dash_momentum,
			0.0,
			800.0 * _delta
		)

		velocity.x += dash_momentum * facing_direction

	move_and_slide()
	update_animations()

	# Check after move_and_slide() if player just fell
	if was_on_floor and not is_on_floor() and velocity.y >= 0:
		coyote_timer.start()




func update_animations():
	animation_tree.set("parameters/move/blend_position", velocity.x)

	if state_machine.current_state is JumpState:
		animation_tree.set(
			"parameters/jump/blend_position",
			clamp(velocity.y / 600.0, -1.0, 1.0)
		)
	elif state_machine.current_state is FallState:
		animation_tree.set("parameters/jump/blend_position", 1.0)




func handle_movement(delta: float, direction_x: float = 0.0, on_floor: bool = false) -> void:
	if direction_x == 0:
		direction_x = signf(Input.get_axis("left", "right"))

	set_facing_direction(direction_x)

	var current_acceleration := acceleration

	if on_floor:
		if direction_x == 0:
			current_acceleration = deceleration
		elif velocity.x * direction_x < 0.0:
			current_acceleration = turn_acceleration

	velocity.x = move_toward(
		velocity.x,
		direction_x * (base_speed + permanent_speed_bonus),
		current_acceleration * delta
	)




func handle_jump(delta: float, _deceleration: float, direction_x: float = 0.0, apex_hang: bool = false) -> void:
	var current_deceleration := _deceleration

	if apex_hang and absf(velocity.y) < apex_threshold:
		current_deceleration *= apex_gravity_multiplier

	velocity.y = move_toward(
		velocity.y,
		0,
		current_deceleration * delta
	)

	handle_movement(delta, direction_x)




func handle_fall(delta: float, fall_velocity: float, gravity: float, direction_x: float = 0.0):
	var current_gravity := gravity

	velocity.y = move_toward(
		velocity.y,
		fall_velocity,
		current_gravity * delta
	)

	handle_movement(delta, direction_x)




func set_facing_direction(direction: float) -> void:
	if direction:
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
	can_dash = true




func _on_jump_buffer_timer_timeout() -> void:
	is_jump_buffered = false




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




func respawn_at(target_position: Vector2) -> void:
	global_position = target_position
	velocity = Vector2.ZERO

	can_dash = true
	can_double_jump = false
	air_dashes_remaining = max_air_dashes
	permanent_speed_bonus = 0.0
	dash_momentum = 0.0
	is_jump_buffered = false




func apply_boost(strength: float, duration: float) -> void:
	boost_strength = strength
	boost_timer = duration
