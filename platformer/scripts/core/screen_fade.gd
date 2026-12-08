class_name ScreenFade
extends CanvasLayer

@export var color: Color = Color.BLACK

var _rect  : ColorRect
var _tween : Tween


func _ready() -> void:
	_rect = ColorRect.new()
	_rect.color = color
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.modulate.a = 0.0
	add_child(_rect)


func cover(duration: float = 0.25) -> void:
	await _fade_to(1.0, duration)


func reveal(duration: float = 0.25) -> void:
	await _fade_to(0.0, duration)


func _fade_to(alpha: float, duration: float) -> void:
	if _tween: _tween.kill()

	if duration <= 0.0:
		_rect.modulate.a = alpha
		return

	_tween = create_tween()
	_tween.tween_property(_rect, "modulate:a", alpha, duration)
	await _tween.finished
