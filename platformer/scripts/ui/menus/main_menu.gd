class_name MainMenu
extends Control

@export var menu_music: AudioStream

@onready var ui_root: Control = %UIRoot

@onready var start_button        : Button = %StartButton
@onready var level_select_button : Button = %LevelSelectButton
@onready var settings_button     : Button = %SettingsButton
@onready var exit_button         : Button = %ExitButton


func _ready() -> void:
	start_button.button_down.connect(_on_start_pressed)
	level_select_button.button_down.connect(_on_level_select_pressed)
	settings_button.button_down.connect(_on_settings_pressed)
	exit_button.button_down.connect(_on_exit_pressed)
	Music._audio_player.volume_linear = 0.0
	Music.play(menu_music, 1.5)


func _on_start_pressed() -> void:
	await Globals.game.load_level(Globals.LEVELS.get(0))
	if not is_queued_for_deletion():
		self.queue_free()


func _on_level_select_pressed() -> void:
	await Globals.game.load_ui(Globals.MENUS.level_select)


func _on_settings_pressed() -> void:
	var settings_packed := ResourceLoader.load(Globals.MENUS.settings, "PackedScene") as PackedScene
	var settings_scene := settings_packed.instantiate() as Control
	add_child(settings_scene)


func _on_exit_pressed() -> void:
	get_tree().quit()