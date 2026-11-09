class_name WallJumpState
extends State

@export var fall_state: State
@export var dash_state: State
@export var double_jump_state: State
@export var wall_slide_state: State

@export var wall_jump_length       : float = 20.0
@export var wall_jump_velocity     : float = -500.0
@export var wall_jump_deceleration : float = 1500.0
@export var jump_cut_velocity      : float = -150.0
@export var recovery_acceleration  : float = 2500.0

var saved_position: Vector2 = Vector2.ZERO
var jump_direction: float
var pushing_away: bool


func enter() -> void:
	player.playback.travel("jump")
	saved_position = player.global_position
	pushing_away = true

	jump_direction = signf(player.get_wall_normal().x)

	var vertical_input := 0

	if Input.is_action_pressed("up"):
		vertical_input = -1
	elif Input.is_action_pressed("down"):
		vertical_input = 1

	match vertical_input:
		-1:
			# 45° upward away from wall
			player.velocity.x = jump_direction * player.base_speed
			player.velocity.y = wall_jump_velocity

		0:
			# Horizontal away from wall
			player.velocity.x = jump_direction * player.base_speed * 1.5
			player.velocity.y = 0.0

		1:
			# 45° downward away from wall
			player.velocity.x = jump_direction * player.base_speed
			player.velocity.y = abs(wall_jump_velocity) * 0.5

	player.set_facing_direction(jump_direction)

	player.can_double_jump = true


func physics_update(delta: float) -> void:
	var distance := absf(player.global_position.x - saved_position.x)

	if pushing_away:
		if not Input.is_action_pressed("jump") or distance >= wall_jump_length:
			pushing_away = false

	if pushing_away:
		player.handle_jump(delta, wall_jump_deceleration, jump_direction)
	else:
		player.velocity.y = move_toward(
			player.velocity.y,
			0.0,
			wall_jump_deceleration * delta
		)

		var direction := Input.get_axis("left", "right")

		player.velocity.x = move_toward(
			player.velocity.x,
			direction * player.base_speed,
			recovery_acceleration * delta
		)

		if direction != 0.0:
			player.set_facing_direction(direction)

	if player.velocity.y >= 0.0:
		if player.can_wall_slide():
			state_machine.change_state(wall_slide_state)
		else:
			state_machine.change_state(fall_state)


func handle_input(event: InputEvent) -> void:
	if event.is_action_released("jump"):
		var direction := Input.get_axis("left", "right")

		player.velocity.y = maxf(player.velocity.y, jump_cut_velocity)
		pushing_away = false

		if direction * jump_direction < 0.0:
			player.velocity.x = direction * player.base_speed

	elif event.is_action_pressed("jump") and not pushing_away:
		state_machine.change_state(double_jump_state)

	elif event.is_action_pressed("dash"):
		state_machine.change_state(dash_state)
