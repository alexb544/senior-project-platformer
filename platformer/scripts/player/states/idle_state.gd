class_name IdleState
extends State

@export var move_state: State
@export var jump_state: State
@export var dash_state: State


func enter() -> void:
	player.playback.travel("move")


func physics_update(delta: float) -> void:
	player.velocity.x = move_toward(
		player.velocity.x,
		0,
		player.deceleration * delta
	)

	if player.direction.x != 0:
		state_machine.change_state(move_state)


func handle_input(event: InputEvent):
	if event.is_action_pressed("jump") and player.is_on_floor():
		state_machine.change_state(jump_state)

	if event.is_action_pressed("dash") and !player.has_dashed:
		state_machine.change_state(dash_state)
