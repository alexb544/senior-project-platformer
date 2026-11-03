class_name LevelSelect
extends Control

@onready var back_button  : Button = %BackButton
@onready var start_button : Button = %StartButton


func _ready() -> void:
    back_button.button_up.connect(_on_back_pressed)
    start_button.button_up.connect(_on_start_pressed)


func _on_back_pressed() -> void:
    await Globals.game.load_ui(Globals.MENUS.main)


func _on_start_pressed() -> void:
    pass