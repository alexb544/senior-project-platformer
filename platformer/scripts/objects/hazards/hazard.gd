class_name Hazard
extends Area2D
## Base class for hazards

signal player_contacted(hazard: Hazard)


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		if OS.is_debug_build():
			print(body, " made contact with ", name)

		player_contacted.emit(self)
