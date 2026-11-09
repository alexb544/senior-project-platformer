class_name DashState
extends State


@export var move_state: State
@export var jump_state: State
@export var fall_state: State
@export var ledge_climb_state: State
@export var wall_slide_state: State


@export var dash_speed: float = 500.0
@export var dash_timer: float = 0.6
@export var dash_duration: float = 0.25
@export var air_dash_cooldown: float = 0.1

# Permanent movement speed gained every dash
@export var speed_gain_per_dash: float = 25.0

# How much velocity remains after a dash ends
@export var dash_exit_multiplier: float = 0.7


var dash_direction: float
var dash_vector: Vector2
var is_air_dashing: bool = false


@onready var effect_sprite: AnimatedSprite2D = %EffectSprite




func enter() -> void:
	dash_timer = dash_duration
	is_air_dashing = not player.is_on_floor()

	# Gain movement speed EVERY dash
	player.permanent_speed_bonus += speed_gain_per_dash

	if player.is_on_floor():
		dash_direction = player.facing_direction
		dash_vector = Vector2(dash_direction, 0.0)

		player.dash_cooldown.start()

	else:
		if player.air_dashes_remaining <= 0:
			state_machine.change_state(fall_state)
			return

		player.air_dashes_remaining -= 1

		var input_direction := Vector2(
			Input.get_axis("left", "right"),
			Input.get_axis("up", "down")
		)

		if input_direction == Vector2.ZERO:
			input_direction = Vector2(player.facing_direction, 0.0)

		dash_vector = input_direction.normalized()
		dash_direction = sign(dash_vector.x)

		if dash_direction == 0.0:
			dash_direction = player.facing_direction

		player.dash_cooldown.start(air_dash_cooldown)

	player.velocity = Vector2.ZERO
	player.playback.travel("dash")




func exit() -> void:
	pass




func physics_update(delta: float) -> void:
	player.set_facing_direction(dash_direction)

	if not is_facing_wall_on_floor():
		player.velocity = dash_vector * dash_speed

		dash_timer -= delta

		if dash_timer <= 0.0:
			# Keep some velocity instead of stopping hard
			player.velocity *= dash_exit_multiplier

			if player.is_on_floor():
				state_machine.change_state(move_state)
			else:
				state_machine.change_state(fall_state)

		elif player.is_ledge() and player.is_space():
			state_machine.change_state(ledge_climb_state)

		elif player.can_wall_slide():
			state_machine.change_state(wall_slide_state)

	else:
		player.velocity = Vector2.ZERO
		player.playback.travel("dash_into_wall")

		if not player.sprite.is_playing() or Input.get_axis("left", "right"):
			player.playback.next()
			state_machine.change_state(move_state)

		elif Input.is_action_pressed("jump"):
			player.playback.next()
			state_machine.change_state(jump_state)




func set_dust_fx() -> void:
	effect_sprite.position = player.position
	effect_sprite.flip_h = player.sprite.flip_h




func is_facing_wall_on_floor() -> bool:
	return player.wall_slide_ray_cast.is_colliding() and player.is_on_floor()
