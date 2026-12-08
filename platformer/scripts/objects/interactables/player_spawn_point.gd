class_name PlayerSpawn
extends Marker2D
## Spawn point that plays a teleport animation whenever the player spawns.

signal spawn_finished

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	animated_sprite.play(&"idle")


func play_spawn() -> void:
	animated_sprite.play(&"hologram_spawn")
	# animated_sprite.play(&"spawn")
	await animated_sprite.animation_finished
	animated_sprite.play(&"idle")
	spawn_finished.emit()
