class_name GameManager
extends Node

signal level_loaded # TODO: use to hide main menu/etc after loading 
signal pause_toggled

var current_level: BaseLevel = null
var current_ui: Control = null

# System Nodes
@onready var scene_loader: SceneLoader = %SceneLoader

# Game World Root Node
@onready var level_root  : Node2D = %LevelRoot
@onready var entity_root : Node2D = %EntityRoot

# UI Root Nodes
@onready var ui_root         : Control = %UIRoot
@onready var pause_root      : Control = %PauseRoot
@onready var transition_root : Control = %TransitionRoot


func _ready() -> void:
	Globals.game = self
	load_ui(Globals.MENUS.main, false)


func load_level(level_uid: String, play_transition: bool = true) -> void:
	_unload_level()
	var loaded_level = await scene_loader.load_scene(level_uid, level_root, play_transition)
	current_level = loaded_level
	_init_level()


func _unload_level() -> void:
	if is_instance_valid(current_level):
		current_level.queue_free()
		await get_tree().process_frame


func _init_level() -> void:
	current_level.spawn_player(entity_root)


func load_ui(scene_uid: String, play_transition: bool = true) -> void:
	if is_instance_valid(current_ui):
		current_ui.queue_free()
		await get_tree().process_frame

	scene_loader.load_scene(scene_uid, ui_root, play_transition)
	await scene_loader.load_finished
	current_ui = ui_root.get_child(0)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and current_level:
		get_tree().paused = !get_tree().paused
		pause_toggled.emit()
