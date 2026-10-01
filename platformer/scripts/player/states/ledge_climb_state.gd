class_name LedgeClimbState
extends State

@export var idle_state: State
@export var double_jump: State


func enter() -> void:
	player.playback.travel("ledge_climb")
	player.can_double_jump = true

	player.velocity = Vector2.ZERO
	player.global_position.y = player.ledge_climb_ray_cast.get_collision_point().y


func physics_update(_delta: float) -> void:
	if not player.sprite.is_playing():
		player.playback.travel("move")
		await get_tree().physics_frame
		player.global_position = player.get_ledge_climb_offset()
		state_machine.change_state(idle_state)