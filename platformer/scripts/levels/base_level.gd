class_name BaseLevel
extends Node2D
## Base class for levels

const player_scene: PackedScene = preload("uid://cdg82mh4ljjty")

@export var level_id: int
@export var next_level_id: int

var player: Player

var time_elapsed: float = 0.0
var timer_running: bool = true

@onready var camera         : Camera2D = $Camera2D
@onready var player_spawn   : Marker2D = %PlayerSpawn
@onready var level_triggers : Node2D   = %LevelTriggers
@onready var obstacles      : Node2D   = %Obstacles
@onready var timer_label    : Label    = %TimerLabel

# Menus
@onready var pause_menu: PauseMenu = %PauseMenu
@onready var victory_screen: VictoryScreen = %VictoryScreen


func _ready() -> void:
	spawn_player()
	place_camera()


func _process(delta: float) -> void:
	if timer_running:
		time_elapsed += delta
		timer_label.text = get_formatted_time()


func spawn_player() -> void:
	player = player_scene.instantiate() as Player
	add_child(player)
	player.global_position = get_default_player_spawn()
	place_camera()


func place_camera() -> void:
	if player:
		camera.global_position = player.global_position
		camera.reparent(player)


func get_default_player_spawn() -> Vector2:
	return player_spawn.global_position


func get_formatted_time() -> String:
	var minutes := time_elapsed / 60
	var seconds := int(time_elapsed) % 60
	var msec    := int(fmod(time_elapsed, 1) * 1000)
	return "%02d:%02d.%02d" % [minutes, seconds, msec]


func _on_finish_zone_entered(body: Player) -> void:
	if is_instance_of(body, Player):
		timer_running = false
		SaveManager.complete_level(str(level_id), snappedf(time_elapsed, 0.01), get_formatted_time())

		victory_screen.show()
		victory_screen.time_label.text = get_formatted_time()

		get_tree().paused = true

		if next_level_id == 0:
			victory_screen.continue_button.disabled = true
		else:
			victory_screen.next_level_id = next_level_id
