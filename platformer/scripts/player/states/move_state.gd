class_name RunState
extends State

@export var jump_state: State
@export var fall_state: State
@export var dash_state: State


func enter() -> void:
	player.playback.travel("move")
	player.can_double_jump = true


func physics_update(delta: float) -> void:
	player.handle_movement(delta)

	if not player.is_on_floor():
		state_machine.change_state(fall_state)


func handle_input(event: InputEvent):
	if event.is_action_pressed("jump"):
		if player.is_on_floor() or not player.coyote_timer.is_stopped():
			state_machine.change_state(jump_state)

	elif event.is_action_pressed("dash") and !player.has_dashed:
		state_machine.change_state(dash_state)
