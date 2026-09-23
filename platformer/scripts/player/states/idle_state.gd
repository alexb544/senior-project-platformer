class_name IdleState
extends State

@export var move_state: State
@export var jump_state: State
@export var dash_state: State


func physics_update(delta: float) -> void:
	player.velocity.x = move_toward(
		player.velocity.x,
		0,
		player.deceleration * delta
	)

	if player.direction.x != 0:
		state_machine.change_state(move_state)


func handle_input(event: InputEvent):
	if Input.is_action_pressed("jump"):
		if player.is_on_floor() or not player.coyote_timer.is_stopped():
			state_machine.change_state(jump_state)

	if event.is_action_pressed("dash") and !player.has_dashed:
		state_machine.change_state(dash_state)
