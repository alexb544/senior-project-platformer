extends Label

@export var float_amp   : float = 2.0
@export var float_speed : float = 6.0

var _start_y: float


func _ready() -> void:
	await get_tree().process_frame
	_start_y = position.y
	var tween := create_tween().set_loops()
	tween.tween_method(_update_float, 0.0, TAU, TAU / float_speed)


func _update_float(angle: float) -> void:
	position.y = _start_y + sin(angle) * float_amp
