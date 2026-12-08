class_name Player
extends CharacterBody2D

const DEATH_BURST_SCENE: PackedScene = preload("res://scenes/effects/death_burst.tscn")

@export var base_speed        : float =  200.0
@export var acceleration      : float = 1500.0
@export var deceleration      : float = 2000.0
@export var turn_acceleration : float = 4000.0

@export var apex_threshold: float = 100.0
@export var apex_gravity_multiplier: float = 0.40

var facing_direction  : float = 1.0

var external_velocity : Vector2 = Vector2.ZERO
var external_friction : float = 0.0

var is_jump_buffered : bool = false
var can_double_jump  : bool = false
var can_dash         : bool = true
var was_on_floor     : bool = true


@onready var state_machine: StateMachine = %StateMachine
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var playback: AnimationNodeStateMachinePlayback = animation_tree.get("parameters/playback")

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

	if state_machine.initial_state:
		state_machine.change_state(state_machine.initial_state)


func _physics_process(delta: float) -> void:
	was_on_floor = is_on_floor()

	# Save jump input for buffer
	if not is_on_floor() and Input.is_action_just_pressed("jump"):
		is_jump_buffered = true
		jump_buffer_timer.start()

	if external_velocity.y != 0:
		velocity.y = external_velocity.y
		external_velocity.y = 0

	move_and_slide()
	update_animations()
	
	# Gradually remove any external velocity
	external_velocity.x = move_toward(
		external_velocity.x, 
		0.0, 
		external_friction * delta
	)

	# Check after move_and_slide() if player just fell
	if was_on_floor and not is_on_floor() and velocity.y >= 0:
		coyote_timer.start()


func update_animations():
	animation_tree.set("parameters/move/blend_position", velocity.x)
	if state_machine.current_state is JumpState:
		animation_tree.set("parameters/jump/blend_position", clamp(velocity.y / 600.0, -1.0, 1.0))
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
		direction_x * base_speed + external_velocity.x, 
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
		ledge_climb_ray_cast.get_collision_normal().dot(Vector2.UP) > 0.9


func is_space() -> bool:
	ledge_space_ray_cast.global_position = ledge_climb_ray_cast.get_collision_point()
	ledge_space_ray_cast.force_raycast_update()
	return not ledge_space_ray_cast.is_colliding()


func get_ledge_climb_offset() -> Vector2:
	var shape := collision_shape.shape as CapsuleShape2D
	return Vector2(shape.radius * 2.0, -shape.height * 0.5)


func can_wall_slide() -> bool:
	return is_on_wall_only() and wall_slide_ray_cast.is_colliding()


func deactivate() -> void:
	hide()
	_set_controls_enabled(false)


func activate() -> void:
	external_velocity = Vector2.ZERO
	is_jump_buffered = false
	can_double_jump = false
	can_dash = true
	dash_cooldown.stop()
	coyote_timer.stop()
	jump_buffer_timer.stop()
	animation_tree.active = true
	playback.start(&"move")
	state_machine.change_state(state_machine.initial_state)
	_set_controls_enabled(true)
	show()


func explode() -> DeathBurst:
	var burst_position := sprite.global_position
	deactivate()
	var burst := DEATH_BURST_SCENE.instantiate() as DeathBurst
	get_parent().add_child(burst)
	burst.global_position = burst_position
	return burst


func _set_controls_enabled(enabled: bool) -> void:
	velocity = Vector2.ZERO
	set_physics_process(enabled)
	state_machine.set_process(enabled)
	state_machine.set_physics_process(enabled)
	state_machine.set_process_input(enabled)
	collision_shape.set_deferred("disabled", not enabled)


## For applying external force on the player.
func apply_impulse(impulse: Vector2, friction: float = 0.5) -> void:
	external_velocity += impulse
	external_friction = friction

	if is_instance_of(state_machine.current_state, DashState):
		state_machine.change_state(get_node("StateMachine/Move"))