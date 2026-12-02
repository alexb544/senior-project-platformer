@tool
extends Path2D

@export var platform_speed: float = 100.0

var direction: int = 1

@onready var path_follow_2d: PathFollow2D = $PathFollow2D


func _physics_process(delta: float) -> void:
	path_follow_2d.progress += direction * platform_speed * delta

	if path_follow_2d.progress_ratio >= 1.0 or path_follow_2d.progress_ratio <= 0.0:
		direction = -direction