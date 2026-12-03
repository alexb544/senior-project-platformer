class_name VictoryScreen
extends Control

var next_level_id: int = 0

@onready var time_label: Label = %TimeLabel
@onready var continue_button: Button = %ContinueButton


func _on_continue_button_pressed() -> void:
	var next_level_uid = Globals.LEVELS.get(next_level_id)
	if next_level_uid:
		await Globals.game.load_level(next_level_uid)
		get_tree().paused = false
	else:
		if OS.is_debug_build():
			print_debug("Level ID ", next_level_id, " not found. Returning to Main Menu")
		_on_main_menu_button_pressed()


func _on_main_menu_button_pressed() -> void:
	await Globals.game.load_ui(Globals.MENUS.main)
	Globals.game._unload_level()
	get_tree().paused = false
