class_name LevelSelect
extends Control

var selected_level: int
var toggled_level_button: LevelSelectButton = null

@onready var button_grid  : GridContainer = %LevelButtonGrid
@onready var time_label   : Label  = %Time
@onready var back_button  : Button = %BackButton
@onready var start_button : Button = %StartButton


func _ready() -> void:
	connect_levels_to_button_grid()
	back_button.button_up.connect(_on_back_pressed)
	start_button.button_up.connect(_on_start_pressed)

	start_button.disabled = true


func connect_levels_to_button_grid() -> void:
	for button: LevelSelectButton in button_grid.get_children():
		button.pressed.connect(_on_level_button_pressed.bind(button))


func _on_level_button_pressed(button: LevelSelectButton) -> void:
	toggled_level_button = button
	selected_level = button.level_number
	time_label.text = SaveManager.get_best_time_as_string(str(selected_level))
	start_button.disabled = false

func _on_back_pressed() -> void:
	await Globals.game.load_ui(Globals.MENUS.main)


func _on_start_pressed() -> void:
	await Globals.game.load_level(Globals.LEVELS.get(selected_level))
	if not is_queued_for_deletion():
		self.queue_free()