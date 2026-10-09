class_name LedgeClimbState
extends State

@export var move_state: State
@export var ledge_jump_state: State


func enter() -> void:
	player.playback.travel("ledge_climb")
	player.velocity = Vector2.ZERO
	player.global_position.y = player.ledge_climb_ray_cast.get_collision_point().y # aligns the player with the top of the tile
	player.can_double_jump = true


func physics_update(_delta: float) -> void:
	if not player.sprite.is_playing():
		player.playback.travel("move")
		var offset := player.get_ledge_climb_offset()
		offset.x *= player.facing_direction;
		await get_tree().physics_frame # prevents last sprite frame from displaying at previous position
		player.position += offset

		state_machine.change_state(move_state)

	elif Input.is_action_just_pressed("jump"):
		# Offset the player based on when they jumped during their climb
		var sprite := player.sprite
		var climb_progress := inverse_lerp(
			0,
			sprite.sprite_frames.get_frame_count("ledge_climb"),
			sprite.frame
		)
		var offset := player.get_ledge_climb_offset()
		offset.x *= player.facing_direction * climb_progress
		player.position += offset

		state_machine.change_state(ledge_jump_state)

