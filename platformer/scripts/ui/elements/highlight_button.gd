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
	var texture := sprite.sprite_frames.get_frame_texture("hover", 0)

	if texture:
		var texture_size := texture.get_size()
		var parent_container := get_parent_control()
		
		if parent_container and alignment == 1:
			sprite.position = size / 2.0
			sprite.scale.x = parent_container.size.x / texture_size.x
			sprite.scale.y = floorf((size.y / texture_size.y) * 2.0) - 0.5
		else:
			sprite.position = Vector2(0.0, size.y / 2.0)
			sprite.scale.x = floorf((size.x / texture_size.x) * 2.0)
			sprite.scale.y = (size.y / texture_size.y) * 2.0
