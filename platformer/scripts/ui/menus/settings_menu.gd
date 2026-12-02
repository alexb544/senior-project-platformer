extends Control

const RESOLUTIONS: Array[Vector2i] = [
	Vector2i(640, 360),
	Vector2i(1280, 720),
	Vector2i(1920, 1080)    
]

@onready var resolution_option_button : OptionButton = %ResolutionOptionButton
@onready var fullscreen_check_box     : CheckBox     = %FullscreenCheckBox

@onready var save_button   : Button = %SaveButton
@onready var cancel_button : Button = %CancelButton


func _ready() -> void:
	var index := RESOLUTIONS.find(SettingsManager.resolution)
	resolution_option_button.select(index)
	resolution_option_button.disabled = SettingsManager.fullscreen
	fullscreen_check_box.set_pressed_no_signal(SettingsManager.fullscreen)
	

func _on_save_button_button_up() -> void:
	SettingsManager.save_settings()


func _on_cancel_button_button_up() -> void:
	self.queue_free()


func _on_resolution_selected(index: int) -> void:
	SettingsManager.set_resolution(RESOLUTIONS[index], false)


func _on_fullscreen_toggled(toggled_on: bool) -> void:
	SettingsManager.set_fullscreen(toggled_on, false)
	resolution_option_button.disabled = SettingsManager.fullscreen


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		self.queue_free()