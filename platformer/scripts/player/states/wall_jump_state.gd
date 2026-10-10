class_name WallJumpState
extends State

@export var jump_state: State
@export var fall_state: State
@export var dash_state: State
@export var wall_slide_state: State

@export var wall_jump_length       : float =   25.0
@export var wall_jump_velocity     : float = -500.0
@export var wall_jump_deceleration : float = 1500.0

var saved_position : Vector2 = Vector2.ZERO


func enter() -> void:
	player.playback.travel("jump")
	player.velocity.y = wall_jump_velocity
	player.set_facing_direction(-player.facing_direction)
	saved_position = player.position


func physics_update(delta: float) -> void:
	# Manually set velocity.y so handle_movement call isn't made until after distance calc
	player.velocity.y = move_toward(
		player.velocity.y,
		0,
		wall_jump_deceleration * delta
	)
	var distance := absf(player.position.x - saved_position.x)

	if distance >= wall_jump_length or player.can_wall_slide():
		state_machine.change_state(jump_state)
	else:
		player.handle_movement(delta, player.facing_direction)

	if Input.is_action_just_released("jump") or player.velocity.y >= 0:
		player.velocity.y = 0
		state_machine.change_state(fall_state)

	elif Input.is_action_just_pressed("dash") and player.can_dash:
		state_machine.change_state(dash_state)
