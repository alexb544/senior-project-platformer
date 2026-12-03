extends Node2D

@export var time_interval: float = 4.0

@onready var animated_sprite: AnimatedSprite2D = %AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = %CollisionShape2D


func _ready() -> void:
	collision_shape.set_deferred("disabled", true)
	await set_laser()


func set_laser() -> void:
	while is_inside_tree():
		await get_tree().create_timer(time_interval).timeout

		if not is_inside_tree():
			return

		match animated_sprite.animation:
			"inactive":
				collision_shape.set_deferred("disabled", false)
				animated_sprite.play("activating")
				await animated_sprite.animation_finished
				animated_sprite.play("active")
			"active":
				animated_sprite.play("deactivating")
				await animated_sprite.animation_finished
				collision_shape.set_deferred("disabled", true)
				animated_sprite.play("inactive")
