class_name GameManager
extends Node

signal pause_toggled

var current_level: BaseLevel = null
var current_ui: Control = null

# System Nodes
@onready var scene_loader : SceneLoader = %SceneLoader
@onready var level_root   : Node2D      = %LevelRoot
@onready var entity_root  : Node2D      = %EntityRoot
@onready var ui_root      : Control     = %UIRoot


func _ready() -> void:
	Globals.game = self
	load_ui(Globals.MENUS.main, false)


func load_level(level_uid: String, play_transition: bool = true) -> void:
	_unload_level()
	var loaded_level = await scene_loader.load_scene(level_uid, level_root, play_transition)
	current_level = loaded_level
	_init_level()


func load_ui(scene_uid: String, play_transition: bool = true) -> void:
	await scene_loader.load_scene(scene_uid, ui_root, play_transition)


func _unload_ui() -> void: 
	if is_instance_valid(current_ui):
		current_level.queue_free()
		await get_tree().process_frame


func _unload_level() -> void:
	if is_instance_valid(current_level):
		current_level.queue_free()
		await get_tree().process_frame


func _init_level() -> void:
	current_level.spawn_player(entity_root)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and current_level:
		get_tree().paused = !get_tree().paused
		pause_toggled.emit()
