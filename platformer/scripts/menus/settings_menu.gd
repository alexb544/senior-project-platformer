extends Control

const resolutions: Array[Vector2i] = [
	Vector2i(640, 360),
	Vector2i(1280, 720),
	Vector2i(1920, 1080)    
]

var screen_resolution: Vector2i = Vector2i(640, 360)
var is_fullscreen: bool = false

@onready var resolution_option_button : OptionButton = %ResolutionOptionButton
@onready var fullscreen_check_box     : CheckBox     = %FullscreenCheckBox

@onready var save_button   : Button = %SaveButton
@onready var cancel_button : Button = %CancelButton


func _on_save_button_button_up() -> void:
	if is_fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		get_window().size = screen_resolution
		var screen_center = DisplayServer.screen_get_position() + (DisplayServer.screen_get_size() / 2)
		get_window().position = screen_center - (Vector2i(screen_resolution) / 2)


func _on_cancel_button_button_up() -> void:
	self.queue_free()


func _on_resolution_selected(index: int) -> void:
	screen_resolution = resolutions[index]


func _on_fullscreen_toggled(toggled_on: bool) -> void:
	is_fullscreen = toggled_on