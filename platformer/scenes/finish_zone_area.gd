
extends Area2D

@export var next_level_id: int = 0

@onready var victory_screen: VictoryScreen = $"../VictoryScreen"

var level_completed: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if body is Player and not level_completed:
		level_completed = true

		print("PLAYER DETECTED")
		print("VICTORY SCREEN:", victory_screen)

		victory_screen.next_level_id = next_level_id
		victory_screen.show_victory_screen(0.0)
