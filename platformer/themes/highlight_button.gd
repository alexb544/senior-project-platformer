extends Button

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	_fit_sprite_to_button()
	resized.connect(_fit_sprite_to_button)

	mouse_entered.connect(_update_animation)
	mouse_exited.connect(_update_animation)
	button_down.connect(_update_animation)
	button_up.connect(_update_animation)


func _update_animation() -> void:
	var target_animation := "normal"

	if button_pressed or is_pressed():
		target_animation = "pressed"
	elif is_hovered():
		target_animation = "hover"
	else:
		target_animation = "normal"

	if sprite.animation != target_animation:
		sprite.play(target_animation)


func _fit_sprite_to_button() -> void:
	sprite.position = Vector2(0.0, size.y / 2)
	var texture := sprite.sprite_frames.get_frame_texture("hover", 0)
	if texture:
		var texture_size := texture.get_size()
		if texture_size.x > 0 and texture_size.y > 0:
			sprite.scale.x = (size.x / texture_size.x) * 2.0
