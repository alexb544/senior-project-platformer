class_name PauseMenu
extends Control


func _ready() -> void:
	Globals.game.pause_toggled.connect(_on_pause_toggled)
	visible = false


func _on_main_menu_pressed() -> void:
	pass


func _on_restart_pressed() -> void:
	print("restart pressed")


func _on_pause_toggled() -> void:
	if visible:
		hide()
	else:
		show()