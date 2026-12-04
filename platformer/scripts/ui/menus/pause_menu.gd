class_name PauseMenu
extends Control

signal pause_toggled


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_DISABLED
	await get_tree().create_timer(0.7).timeout
	process_mode = Node.PROCESS_MODE_ALWAYS


func _on_continue_pressed() -> void:
	get_tree().paused = !get_tree().paused
	pause_toggled.emit()
	hide()


func _on_restart_pressed() -> void:
	hide()
	process_mode = Node.PROCESS_MODE_DISABLED
	await Globals.game.load_level(Globals.LEVELS.get(Globals.game.current_level.level_id))
	get_tree().paused = false


func _on_settings_pressed() -> void:
	var settings_packed := ResourceLoader.load(Globals.MENUS.settings, "PackedScene") as PackedScene
	var settings_scene := settings_packed.instantiate() as Control
	add_child(settings_scene)


func _on_main_menu_pressed() -> void:
	hide()
	process_mode = Node.PROCESS_MODE_DISABLED
	await Globals.game.load_ui(Globals.MENUS.main)
	Globals.game._unload_level()
	get_tree().paused = false


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().paused = !get_tree().paused
		pause_toggled.emit()
		if visible:
			hide()
		else:
			show()
