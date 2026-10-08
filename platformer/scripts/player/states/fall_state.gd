class_name FallState
extends State

@export var idle_state: State
@export var move_state: State
@export var jump_state: State
@export var dash_state: State
@export var double_jump_state: State
@export var ledge_climb_state: State
@export var wall_slide_state: State

@export var fall_velocity : float = 1500.0
@export var fall_gravity  : float = 1500.0


func enter() -> void:
	player.playback.travel("jump")


func physics_update(delta: float) -> void:
	player.handle_movement()

	player.velocity.y = move_toward(
		player.velocity.y,
		fall_velocity,
		fall_gravity * delta
	)

	player.velocity.x = move_toward(
		player.velocity.x,
		player.direction.x * player.speed,
		player.acceleration * delta
	)

	if player.is_on_floor():
		if player.direction.x:
			state_machine.change_state(move_state)
		else:
			player.playback.travel("land")
			state_machine.change_state(idle_state)

	elif player.is_input_toward_facing() and player.is_ledge() and player.is_space():
		state_machine.change_state(ledge_climb_state)

	elif player.is_input_toward_facing() and player.can_wall_slide():
		state_machine.change_state(wall_slide_state)

func handle_input(event: InputEvent):
	if event.is_action_pressed("dash") and !player.has_dashed:
		state_machine.change_state(dash_state)

	elif event.is_action_pressed("jump"):
		if not player.coyote_timer.is_stopped():
			state_machine.change_state(jump_state)
		elif player.can_double_jump:
			state_machine.change_state(double_jump_state)
