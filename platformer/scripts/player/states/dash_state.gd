class_name DashState
extends State

@export var move_state: State
@export var jump_state: State
@export var fall_state: State
@export var ledge_climb_state: State
@export var wall_slide_state: State

@export var dash_speed    : float = 500.0
@export var dash_timer    : float = 0.6
@export var dash_duration : float = 0.2 # match with dash animation time in AnimationPlayer

var dash_direction: float
var dash_vector: Vector2

@onready var effect_sprite: AnimatedSprite2D = %EffectSprite


func enter() -> void:
	dash_timer = dash_duration
	dash_direction = player.facing_direction
	player.velocity = Vector2.ZERO
	player.playback.travel("dash")

	if player.is_on_floor():
		player.dash_cooldown.start()
		dash_vector = Vector2(dash_direction, 0.0)
	else:
		var input_direction := Vector2(
			Input.get_axis("left", "right"),
			Input.get_axis("up", "down")
		)
		if input_direction == Vector2.ZERO:
			input_direction = Vector2(player.facing_direction, 0.0)

		dash_vector = input_direction.normalized()
		dash_direction = signf(dash_vector.x)

		if dash_direction == 0.0:
			dash_direction = player.facing_direction


func exit() -> void:
	if not is_facing_wall_on_floor():
		player.can_dash = false


func physics_update(delta: float) -> void:
	player.set_facing_direction(dash_direction)

	if not is_facing_wall_on_floor():
		player.velocity = dash_vector * dash_speed
		# player.velocity.x = dash_direction * dash_speed
		dash_timer -= delta
		
		if dash_timer <= 0.0:
			if player.is_on_floor():
				# stop moving after dash only if no direction is being held
				if signf(Input.get_axis("left", "right")) == 0:
					player.velocity.x = 0
				state_machine.change_state(move_state)
			else:
				state_machine.change_state(fall_state)

		elif player.is_ledge() and player.is_space():
			state_machine.change_state(ledge_climb_state)

		elif player.can_wall_slide():
			state_machine.change_state(wall_slide_state)

	else: # The player is too close to a wall on the floor to dash
		player.velocity = Vector2.ZERO
		player.playback.travel("dash_into_wall")

		# wait until animation finishes or until an input is received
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