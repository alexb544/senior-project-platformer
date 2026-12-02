class_name VictoryScreen
extends Control

var next_level_id: int = 0

@onready var time_label: Label = %TimeLabel
@onready var continue_button: Button = %ContinueButton


func _on_continue_button_pressed() -> void:
	await Globals.game.load_level(Globals.LEVELS.get(next_level_id))
	get_tree().paused = false


func _on_main_menu_button_pressed() -> void:
	await Globals.game.load_ui(Globals.MENUS.main)
	Globals.game._unload_level()
	get_tree().paused = false
