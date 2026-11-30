
class_name VictoryScreen
extends Control

var next_level_id: int = 0

@onready var time_label: Label = %TimeLabel
@onready var continue_button: Button = %ContinueButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	hide()


func show_victory_screen(time: float = 0.0) -> void:
	# Display the completion time.
	var total_seconds: int = int(time)
	var hours: int = int(total_seconds / 3600.0)
	var minutes: int = int((total_seconds % 3600) / 60.0)
	var seconds: int = total_seconds % 60

	time_label.text = "%02d:%02d:%02d" % [
		hours,
		minutes,
		seconds
	]

	# Show the victory screen and pause the game.
	show()
	get_tree().paused = true


func _on_continue_button_pressed() -> void:
	get_tree().paused = false
	await Globals.game.load_level(Globals.LEVELS.get(next_level_id))


func _on_main_menu_button_pressed() -> void:
	get_tree().paused = false
	await Globals.game.load_ui(Globals.MENUS.main)
	Globals.game._unload_level()
