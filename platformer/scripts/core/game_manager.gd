class_name GameManager
extends Node

const MAIN_MENU_SCENE_UID : String = "uid://c8yi7pd41l7y4"
const PLAYER_SCENE_UID    : String = "uid://cdg82mh4ljjty"

var player: Player = null
var current_level: BaseLevel = null
var current_ui: Control = null

# Game World Root Node
@onready var level_root  : Node2D = %LevelRoot
@onready var entity_root : Node2D = %EntityRoot

# UI Root Nodes
@onready var ui_root         : Control = %UIRoot
@onready var pause_root      : Control = %PauseRoot
@onready var transition_root : Control = %TransitionRoot


func _ready() -> void:
	Globals.game = self
	load_ui(MAIN_MENU_SCENE_UID)


func _init_player() -> void:
	var player_scene: PackedScene = ResourceLoader.load(PLAYER_SCENE_UID) as PackedScene
	var player_instance: Node = player_scene.instantiate()
	player = player_instance as Player
	entity_root.add_child(player)


func load_level(level_scene: String) -> void:
	_load_level.call_deferred(level_scene)


func _load_level(level_scene_uid: String) -> void:
	if is_instance_valid(current_level):
		current_level.queue_free()
		current_level = null
		await get_tree().process_frame

	if player == null:
		_init_player()

	var new_level_packed: PackedScene = ResourceLoader.load(level_scene_uid, "PackedScene") as PackedScene
	var new_level: Node = new_level_packed.instantiate()
	current_level = new_level as BaseLevel
	level_root.add_child(current_level)
	_place_player_at_level_spawn()


func _place_player_at_level_spawn() -> void:
	player.global_position = current_level.get_default_player_spawn()


func load_ui(scene_uid: String) -> void:
	if is_instance_valid(current_ui):
		var outgoing_ui: Node = current_ui
		current_ui = null
		ui_root.remove_child(outgoing_ui)
		outgoing_ui.queue_free()

	var new_ui: PackedScene = ResourceLoader.load(scene_uid, "PackedScene") as PackedScene
	current_ui = new_ui.instantiate()
	ui_root.add_child(current_ui)


func start_screen_transition() -> void:
	pass
