@tool
extends Path2D

@export var platform_speed: float = 100.0
@export var editor_tooling: bool = false
@export var start_at_end: bool = false:
	set(value):
		start_at_end = value
		if not editor_tooling and Engine.is_editor_hint() and is_node_ready():
			path_follow_2d.progress_ratio = 1.0 if value else 0.0

var direction: int = 1

@onready var path_follow_2d: PathFollow2D = $PathFollow2D


func _ready() -> void:
	path_follow_2d.progress_ratio = 1.0 if start_at_end else 0.0


func _physics_process(delta: float) -> void:
	if editor_tooling and Engine.is_editor_hint():
		path_follow_2d.progress_ratio = 1.0 if start_at_end else 0.0
		return 
	
	path_follow_2d.progress += direction * platform_speed * delta

	if path_follow_2d.progress_ratio >= 1.0 or path_follow_2d.progress_ratio <= 0.0:
		direction = -direction