class_name MainMenu
extends Control

@onready var start_button        : Button = %StartButton
@onready var level_select_button : Button = %LevelSelectButton
@onready var settings_button     : Button = %SettingsButton
@onready var exit_button         : Button = %ExitButton


func _ready() -> void:
	start_button.button_up.connect(_on_start_pressed)


func _on_start_pressed() -> void: 
	await Globals.game.load_level(Globals.LEVELS.get(1))
	if not is_queued_for_deletion():
		self.queue_free()


func _on_exit_released() -> void:
	get_tree().quit()
