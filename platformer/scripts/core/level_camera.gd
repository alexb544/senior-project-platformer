class_name LevelCamera
extends Camera2D

var _base_offset     : Vector2 = Vector2.ZERO
var _shake_offset    : Vector2 = Vector2.ZERO
var _shake_strength  : float   = 15.0
var _shake_duration  : float   =  0.3
var _shake_time_left : float   =  0.3


func _ready() -> void:
	_base_offset = offset
	set_process(false)


func _process(delta: float) -> void:
	_shake_time_left -= delta

	if _shake_time_left <= 0.0:
		stop_shake()
		return

	var falloff := _shake_time_left / _shake_duration
	var amount  := _shake_strength * falloff
	var random  := Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * amount
	_apply_shake(random.round())


func shake() -> void:
	_shake_time_left = _shake_duration
	set_process(true)


func stop_shake() -> void:
	_shake_time_left = 0.0
	_apply_shake(Vector2.ZERO)
	set_process(false)


func _apply_shake(desired: Vector2) -> void:
	_shake_offset = _clamp_to_limits(desired)
	offset = _base_offset + _shake_offset


func _clamp_to_limits(desired: Vector2) -> Vector2:
	if not limit_enabled or desired == Vector2.ZERO:
		return desired

	var center := get_screen_center_position() - _shake_offset
	var half   := get_viewport_rect().size / (2.0 * zoom)
	var target := center + desired

	target.x = _clamp_axis(target.x, center.x, limit_left + half.x, limit_right - half.x)
	target.y = _clamp_axis(target.y, center.y, limit_top + half.y, limit_bottom - half.y)

	return target - center


static func _clamp_axis(value: float, current: float, lo: float, hi: float) -> float:
	return clampf(value, minf(lo, current), maxf(hi, current))
