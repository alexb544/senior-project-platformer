class_name LevelDemo
extends Node2D

@export var player: Player

@onready var finish_zone: Area2D = %FinishZoneArea
@onready var finish_screen: CanvasLayer = %FinishScreen

var level_time: float = 0.0
var level_finished: bool = false
var respawn_position : Vector2


func _ready() -> void:
	respawn_position = player.global_position


func _process(delta: float) -> void:
	if not level_finished:
		level_time += delta


func finish_level() -> void:
	level_finished = true
	player.set_physics_process(false)
	player.set_process_input(false)
	finish_screen.show_finish_screen(level_time)


func restart_level():
	get_tree().reload_current_scene()


func _on_finish_zone_area_body_entered(body: Node2D) -> void:
	if body is Player:
		finish_level()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		restart_level()
