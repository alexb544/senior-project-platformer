class_name GameManager
extends Node

var current_level: BaseLevel = null
var current_ui: Control = null

# System Nodes
@onready var scene_loader : SceneLoader = %SceneLoader
@onready var level_root   : Node2D      = %LevelRoot
@onready var ui_root      : Control     = %UIRoot


func _ready() -> void:
	Globals.game = self
	scene_loader.transition_finished.connect(_on_transition_finished)
	load_ui(Globals.MENUS.main, false)


func load_level(level_uid: String, play_transition: bool = true) -> void:
	var loaded_level = await scene_loader.load_scene(level_uid, level_root, play_transition)
	_unload_level()
	current_level = loaded_level


func load_ui(scene_uid: String, play_transition: bool = true) -> void:
	var loaded_ui = await scene_loader.load_scene(scene_uid, ui_root, play_transition)
	_unload_ui()
	current_ui = loaded_ui


## Waits until the level is visible before the player spawns.
func _on_transition_finished(scene: Node) -> void:
	if scene is BaseLevel and scene == current_level:
		current_level.start_level()


func _unload_level() -> void:
	if is_instance_valid(current_level):
		current_level.queue_free()
		await get_tree().process_frame


func _unload_ui() -> void:
	if is_instance_valid(current_ui):
		current_ui.queue_free()
		await get_tree().process_frame
