extends CheckBox

@export_group("Checked Textures")
@export var checked         : Texture2D
@export var checked_hover   : Texture2D
@export var checked_pressed : Texture2D

@export_group("Unchecked Textures")
@export var unchecked         : Texture2D
@export var unchecked_hover   : Texture2D
@export var unchecked_pressed : Texture2D


func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	button_down.connect(_on_button_down)


func _on_mouse_entered() -> void:
	if button_pressed:
		add_theme_icon_override("checked", checked_pressed)
	else:
		add_theme_icon_override("unchecked", unchecked_pressed)


func _on_mouse_exited() -> void:
	if button_pressed:
		add_theme_icon_override("checked", checked)
	else:
		add_theme_icon_override("unchecked", unchecked)


func _on_button_down() -> void:
	if button_pressed:
		add_theme_icon_override("checked", checked_hover)
	else:
		add_theme_icon_override("unchecked", unchecked_hover)
