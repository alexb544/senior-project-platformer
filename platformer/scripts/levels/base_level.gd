class_name BaseLevel
extends Node2D
## Base class for levels

const player_scene: PackedScene = preload("uid://cdg82mh4ljjty")

var player: Player

@onready var camera         : Camera2D = $Camera2D
@onready var player_spawn   : Marker2D = %PlayerSpawn
@onready var level_triggers : Node2D   = %LevelTriggers
@onready var obstacles      : Node2D   = %Obstacles

# Menus
@onready var pause_menu: PauseMenu = %PauseMenu
@onready var victory_screen


func _ready() -> void:
	spawn_player()
	place_camera()


func spawn_player() -> void:
	player = player_scene.instantiate() as Player
	add_child(player)
	player.global_position = get_default_player_spawn()
	place_camera()


func place_camera() -> void:
	if player:
		camera.global_position = player.global_position
		camera.reparent(player)


## Initial spawn point for the player 
func get_default_player_spawn() -> Vector2:
	return player_spawn.global_position


