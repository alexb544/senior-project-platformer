class_name FinishScreen
extends CanvasLayer

@onready var time_label = %TimeLabel
@onready var restart_button = %RestartButton
@onready var next_button = %NextLevelButton


func _ready():
	visible = false
	restart_button.pressed.connect(_on_restart_pressed)
	# next_button.pressed.connect(_on_next_pressed)


func show_finish_screen(final_time: float):
	time_label.text = "Time: " + str(snapped(final_time, 0.01))
	visible = true
	get_tree().call_group("Player", "disable_movement")


func hide_finish_screen():
	visible = false


func _on_restart_pressed():
	get_tree().reload_current_scene()


# func _on_next_pressed():
# 	get_tree().call_group("Player", "enable_movement")
# 	get_tree().call_group("LevelManager", "load_next_level")
