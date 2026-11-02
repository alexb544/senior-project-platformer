class_name BaseLevel
extends Node2D
## Abstract class for levels

const player_scene: PackedScene = preload("uid://cdg82mh4ljjty")

var player: Player

@onready var player_spawn   : Marker2D = %PlayerSpawn
@onready var obstacles      : Node2D   = %Obstacles
@onready var level_triggers : Node2D   = %LevelTriggers


func spawn_player(parent: Node2D) -> void:
	player = player_scene.instantiate() as Player
	parent.add_child(player)
	player.global_position = get_default_player_spawn()


## Initial starting point for the player 
func get_default_player_spawn() -> Vector2:
	return player_spawn.global_position
