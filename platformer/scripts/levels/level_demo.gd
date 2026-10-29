class_name LevelDemo
extends BaseLevel

var level_time: float = 0.0
var level_finished: bool = false
var respawn_position : Vector2

@onready var spawn_point: Marker2D = %SpawnPoint


func _ready() -> void:
	respawn_position = spawn_point.global_position


func _process(delta: float) -> void:
	if not level_finished:
		level_time += delta


func get_default_player_spawn() -> Vector2:
	return respawn_position


