extends Area2D

@export var boost_strength := 800.0
@export var boost_duration := 0.8

func _ready():
	add_to_group("boost_pads")
	connect("body_entered", _on_body_entered)

func _on_body_entered(body):
	if body is Player:
		body.apply_boost(boost_strength, boost_duration)
