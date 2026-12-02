extends Control

@export var title_text : String = "Title" 
@export_multiline var body_text: String = "Message"

@onready var title_label  : RichTextLabel = %TitleLabel
@onready var body_label   : RichTextLabel = %BodyTextLabel
@onready var close_button : TextureButton = %CloseButton


func _ready() -> void:
	title_label.text = title_text
	body_label.text = body_text
	close_button.pressed.connect(_on_close_button_pressed)


func _on_close_button_pressed() -> void:
	if not is_queued_for_deletion():
		queue_free()
