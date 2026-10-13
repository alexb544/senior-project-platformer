class_name MoveState
extends State

@export var jump_state: State
@export var fall_state: State
@export var dash_state: State


func enter() -> void:
	player.playback.travel("move")
	player.can_double_jump = true

	if not player.dash_cooldown.is_stopped():
		player.can_dash = false
	else:
		player.can_dash = true

func physics_update(delta: float) -> void:
	player.handle_movement(delta, 0, true)
	
	if player.is_jump_buffered:
		state_machine.change_state(jump_state)
		
	elif not player.is_on_floor():
		state_machine.change_state(fall_state)


func handle_input(event: InputEvent):
	if event.is_action_pressed("jump"):
		if player.is_on_floor() or not player.coyote_timer.is_stopped():
			state_machine.change_state(jump_state)

	elif event.is_action_pressed("dash") and player.can_dash:
		state_machine.change_state(dash_state)
