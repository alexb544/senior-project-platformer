extends Control

const RESOLUTIONS: Array[Vector2i] = [
	Vector2i(640, 360),
	Vector2i(1280, 720),
	Vector2i(1920, 1080)
]

@onready var resolution_option_button : OptionButton = %ResolutionOptionButton
@onready var fullscreen_check_box     : CheckBox     = %FullscreenCheckBox

@onready var sound_slider: HSlider = %SoundSlider
@onready var music_slider: HSlider = %MusicSlider

@onready var sound_value_label: Label = %SoundValueLabel
@onready var music_value_label: Label = %MusicValueLabel

@onready var sound_bus_idx: int = AudioServer.get_bus_index("Sound")
@onready var music_bus_idx: int = AudioServer.get_bus_index("Music")

@onready var delete_data_button: Button = %DeleteDataButton
@onready var popup_message: Control = %PopupMessage

@onready var save_button   : Button = %SaveButton
@onready var cancel_button : Button = %CancelButton


func _ready() -> void:
	var index := RESOLUTIONS.find(SettingsManager.resolution)
	resolution_option_button.select(index)
	resolution_option_button.disabled = SettingsManager.fullscreen

	fullscreen_check_box.set_pressed_no_signal(SettingsManager.fullscreen)

	sound_slider.value = (SettingsManager.sound_volume * 100.0)
	music_slider.value = (SettingsManager.music_volume * 100.0)

	sound_value_label.text = str(floori(SettingsManager.sound_volume * 100.0)) + "%"
	music_value_label.text = str(floori(SettingsManager.music_volume * 100.0)) + "%"


func _on_save_button_button_up() -> void:
	SettingsManager.save_settings()


func _on_cancel_button_button_up() -> void:
	self.queue_free()


func _on_resolution_selected(index: int) -> void:
	SettingsManager.set_resolution(RESOLUTIONS[index], false)


func _on_fullscreen_toggled(toggled_on: bool) -> void:
	SettingsManager.set_fullscreen(toggled_on, false)
	resolution_option_button.disabled = SettingsManager.fullscreen


func _on_sound_slider_value_changed(value: float) -> void:
	sound_value_label.text = str(floori(value)) + '%'


func _on_sound_slider_drag_ended(value_changed: bool) -> void:
	if value_changed:
		var new_value = sound_slider.value / 100.0
		SettingsManager.set_volume("Sound", new_value, false)


func _on_music_slider_value_changed(value: float) -> void:
	music_value_label.text = str(floori(value)) + '%'


func _on_music_slider_drag_ended(value_changed: bool) -> void:
	if value_changed:
		var new_value = music_slider.value / 100.0
		SettingsManager.set_volume("Music", new_value, false)


func _on_delete_data_button_button_up() -> void:
	if popup_message:
		if popup_message.visible == false:
			popup_message.show()
	else:
		if OS.is_debug_build():
			print("settings reset")
		SettingsManager.reset_settings()
		SaveManager.reset_progress()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		self.queue_free()
