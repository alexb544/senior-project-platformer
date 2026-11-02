class_name BaseLevel
extends Node2D
## Base class for levels

const player_scene: PackedScene = preload("uid://cdg82mh4ljjty")

var player: Player
var pause_menu: PauseMenu

@onready var camera         : Camera2D = $Camera2D
@onready var player_spawn   : Marker2D = %PlayerSpawn
@onready var level_triggers : Node2D   = %LevelTriggers
@onready var obstacles      : Node2D   = %Obstacles

# Menu Nodes
@onready var victory_screen_layer : CanvasLayer = %VictoryScreenLayer 
@onready var pause_menu_layer     : CanvasLayer = %PauseMenuLayer


func _ready() -> void:
	_init_pause_menu()


func spawn_player(parent: Node2D) -> void:
	player = player_scene.instantiate() as Player
	parent.add_child(player)
	player.global_position = get_default_player_spawn()
	place_camera()


func place_camera() -> void:
	if player:
		camera.global_position = player.global_position
		camera.reparent(player)


func _init_pause_menu() -> void:
	var pause_menu_packed := load(Globals.MENUS.pause) as PackedScene
	pause_menu = pause_menu_packed.instantiate() as PauseMenu
	pause_menu_layer.add_child(pause_menu)


## Initial spawn point for the player 
func get_default_player_spawn() -> Vector2:
	return player_spawn.global_position
