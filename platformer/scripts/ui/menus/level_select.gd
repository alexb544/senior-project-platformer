class_name LevelSelect
extends Control

const default_preview_texture: Texture2D = preload("uid://wcofdhjj5emk")

var active_level_button: LevelSelectButton = null 	## The active `LevelSelectButton`.
var level_num: int 									## The current level number selected.

@onready var button_grid: GridContainer = %LevelButtonGrid

# Level Information
@onready var level_image      : TextureRect   = %LevelPreviewImage
@onready var level_name_label : Label         = %LevelNameLabel
@onready var level_num_label  : Label         = %LevelNumberLabel
@onready var time_label       : Label         = %TimeLabel
@onready var stars_hbox       : HBoxContainer = %StarsHBox

@onready var tv_static: ColorRect = %TVStaticTransition
@onready var tv_static_sfx: AudioStreamPlayer = %TvStaticSFX

@onready var start_button : Button = %StartButton
@onready var back_button  : Button = %BackButton


func _ready() -> void:
	Save.load_game()
	connect_levels_to_button_grid()
	back_button.button_up.connect(_on_back_pressed)
	start_button.button_up.connect(_on_start_pressed)
	start_button.disabled = true


func connect_levels_to_button_grid() -> void:
	for child in button_grid.get_children():
		if child is LevelSelectButton:
			child.pressed.connect(_on_level_button_pressed.bind(child))


func _on_level_button_pressed(button: LevelSelectButton) -> void:
	if active_level_button == button:
		return

	# Allow transition to play before another button can be selected
	tv_static.show()
	tv_static_sfx.play()
	button_grid.process_mode = Node.PROCESS_MODE_DISABLED
	await get_tree().create_timer(0.5).timeout
	tv_static.hide()
	tv_static_sfx.stop()
	button_grid.process_mode = Node.PROCESS_MODE_INHERIT

	active_level_button = button
	level_num = button.level_number

	var level_data = Globals.LEVEL_DATA.get(level_num)
	if level_data and typeof(level_data) == TYPE_DICTIONARY:
		# Set name and level number for the level
		var level_name = level_data.get("name")
		if level_name:
			level_name_label.text = level_name
			level_num_label.text  = "Stage  " + str(level_num)
		else:
			level_name_label.text = "Locked!" # double spaced because of font used
			level_num_label.text  = "Beat stage " + str(level_num - 1) + " to unlock"

		# Display a preview image of the level
		var level_texture = level_data.get("image")
		if level_texture:
			var new_texture := load(level_texture) as Texture2D
			if new_texture:
				level_image.texture = new_texture
		else:
			level_image.texture = default_preview_texture

		# Display the star count earned for the level
		var star_count = level_data.get("stars")
		set_level_star_count(star_count)

	# Display the player's best saved time
	var best_time = Save.get_best_time_as_string(str(level_num))
	if best_time and best_time != "00:00.00":
		time_label.text = best_time
		start_button.disabled = false
	else:
		time_label.text = "--:--.--"
		start_button.disabled = true
		level_name_label.text = "Locked!" # double spaced because of font used
		level_num_label.text  = "Beat stage " + str(level_num - 1) + " to unlock"
		level_image.texture = default_preview_texture


func _on_back_pressed() -> void:
	await Globals.game.load_ui(Globals.MENUS.main)


func _on_start_pressed() -> void:
	var level_uid = Globals.LEVELS.get(level_num)

	if level_uid:
		await Globals.game.load_level(Globals.LEVELS.get(level_num))
		if not is_queued_for_deletion():
			self.queue_free()
	else:
		if OS.is_debug_build():
			print_debug("Level ID ", level_num, " not found.")
		active_level_button.disabled = true


func set_level_star_count(star_count: int) -> void:
	for child: Control in stars_hbox.get_children():
		if child is Control:
			var star_sprite = child.get_child(0) as AnimatedSprite2D
			if star_sprite and star_sprite is AnimatedSprite2D:
				star_sprite.play("empty") # reset old animations if still playing
				if star_count > 0:
					star_count -= 1
					star_sprite.play("activate")
				else:
					star_sprite.play("empty")


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		await Globals.game.load_ui(Globals.MENUS.main)
