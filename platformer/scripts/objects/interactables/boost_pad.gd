extends Area2D

@export var boost_force : Vector2 = Vector2(0.0, -400.0)
@export var boost_duration : float = 800.0 ## Friction applied to velocity.x

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready():
	connect("body_entered", _on_body_entered)


func _on_body_entered(body):
	if body is Player and body.has_method("apply_impulse"):
		if OS.is_debug_build():
			print(body, " made contact with ", name)

		body.can_dash = true
		body.can_double_jump = true
		body.apply_impulse(boost_force, boost_duration)
		animated_sprite.play("launch")
