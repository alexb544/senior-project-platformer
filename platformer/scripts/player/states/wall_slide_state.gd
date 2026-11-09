class_name WallSlideState
extends State

@export var move_state: State
@export var fall_state: State
@export var dash_state: State
@export var ledge_climb_state: State
@export var wall_jump_state: State

@export var wall_slide_velocity: float = 500.0
@export var wall_slide_gravity : float = 400.0


func enter() -> void:
	player.playback.travel("wall_slide")
	player.velocity.y = 0
	player.can_dash = true
	player.can_double_jump = true

	# Reset air dashes when grabbing a wall
	player.air_dashes_remaining = player.max_air_dashes


func physics_update(delta: float) -> void:
	if player.velocity.y <= 15.0: # slower descent at start
		player.handle_fall(delta, wall_slide_velocity, 50.0, player.facing_direction)
	else:
		player.handle_fall(delta, wall_slide_velocity, wall_slide_gravity, player.facing_direction)

	if player.is_on_floor():
		player.set_facing_direction(-player.facing_direction)
		state_machine.change_state(move_state)

	# Ledge climb if possible
	elif player.is_ledge() and player.is_space():
		state_machine.change_state(ledge_climb_state)

	# if wall has a gap before floor player moves away from wall
	elif not player.can_wall_slide() or Input.get_axis("left", "right") == -player.facing_direction:
		player.set_facing_direction(-player.facing_direction)
		state_machine.change_state(fall_state)

	elif Input.is_action_just_pressed("jump"):
		state_machine.change_state(wall_jump_state)


func handle_input(event: InputEvent):
	if event.is_action_pressed("dash") and not player.is_input_toward_facing():
		# face the player away from the wall
		player.set_facing_direction(-player.facing_direction)
		state_machine.change_state(dash_state)
