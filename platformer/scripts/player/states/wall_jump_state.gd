class_name WallJumpState
extends State

@export var idle_state: State
@export var jump_state: State
@export var double_jump_state: State
@export var fall_state: State

@export var wall_jump_length   : float =   30.0
@export var wall_jump_velocity : float = -500.0
@export var wall_jump_deceleration : float = 1500.0

var saved_position : Vector2 = Vector2.ZERO


func enter() -> void:
	player.playback.travel("jump")
	player.velocity.y = wall_jump_velocity
	player.handle_movement(-player.dir_facing)
	saved_position = player.position


func physics_update(delta: float) -> void:
	player.velocity.y = move_toward(
		player.velocity.y,
		0,
		wall_jump_deceleration * delta
	)
	player.velocity.x = move_toward(
		player.velocity.x,
		player.direction.x * player.speed,
		player.acceleration * delta
	)
	var distance := absf(player.position.x - saved_position.x)

	if distance >= wall_jump_length or player.can_wall_slide():
		state_machine.change_state(jump_state)
	else:
		player.handle_movement(player.dir_facing)


func handle_input(event: InputEvent):
	if event.is_action_released("jump") or player.velocity.y >= 0:
		player.velocity.y = 0
		state_machine.change_state(fall_state)
