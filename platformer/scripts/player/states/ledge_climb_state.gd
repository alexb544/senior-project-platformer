class_name LedgeClimbState
extends State

@export var idle_state: State
@export var ledge_jump_state: State


func enter() -> void:
	player.playback.travel("ledge_climb")
	player.can_double_jump = true
	player.velocity = Vector2.ZERO
	player.global_position.y = player.ledge_climb_ray_cast.get_collision_point().y # aligns the player with the top of the tile


func physics_update(_delta: float) -> void:
	if not player.sprite.is_playing():
		player.playback.travel("move")
		var offset := player.get_ledge_climb_offset()
		offset.x *= player.dir_facing;
		await get_tree().physics_frame # prevents last sprite frame from displaying at previous position
		player.position += offset

		state_machine.change_state(idle_state)

	elif Input.is_action_just_pressed("jump"):
		# Offset the player based on when they jumped during their climb
		var climb_animation_progress := inverse_lerp(
			0,
			player.sprite.sprite_frames.get_frame_count("ledge_climb"),
			player.sprite.frame
		)
		var offset := player.get_ledge_climb_offset()
		offset.x *= player.dir_facing * climb_animation_progress
		player.position += offset

		state_machine.change_state(ledge_jump_state)

