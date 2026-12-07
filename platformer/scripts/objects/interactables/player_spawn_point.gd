class_name PlayerSpawn
extends Marker2D

signal player_spawning


@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _process(_delta: float) -> void:
	if animated_sprite.animation == "player_idle":
		if Input.is_anything_pressed():
			animated_sprite.play_backwards("spawn_player")
			await animated_sprite.animation_finished
			play_default_animation()


func play_spawn_animation() -> void:
	if animated_sprite.animation != "spawn_player":
		animated_sprite.play("spawn_player")
		await animated_sprite.animation_finished
		animated_sprite.play("player_idle")


func play_player_idle_animation() -> void:
	if animated_sprite.animation != "player_idle":
		animated_sprite.play("player_idle")


func play_default_animation() -> void:
	if animated_sprite.animation != "default":
		animated_sprite.play("default")
