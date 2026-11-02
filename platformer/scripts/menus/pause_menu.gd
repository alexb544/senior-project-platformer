class_name PauseMenu
extends Control

signal unpaused


func _ready() -> void:
	hide()
	Globals.game.pause_toggled.connect(_on_pause_toggled)
	unpaused.connect(_on_button_pressed)


func _on_main_menu_pressed() -> void:
	visible = false
	Globals.game.load_ui(Globals.MENUS.main)
	await get_tree().create_timer(.8).timeout
	unpaused.emit()


func _on_restart_pressed() -> void:
	Globals.game._init_level()
	unpaused.emit()


func _on_pause_toggled() -> void:
	visible = !visible


func _on_button_pressed() -> void:
	visible = false
	get_tree().paused = false