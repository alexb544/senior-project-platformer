extends Node

const SAVE_PATH := "user://settings.cfg"
const DEFAULT_RESOLUTION := Vector2i(640, 360)

# Display Settings
var resolution: Vector2i = DEFAULT_RESOLUTION
var fullscreen: bool = false

# Audio Settings
var master_volume: float = 1.0
var music_volume : float = 1.0
var sound_volume : float = 1.0


func _ready() -> void:
	load_settings()
	apply_settings()


func save_settings() -> void:
	var config := ConfigFile.new()

	config.set_value("display", "resolution", resolution)
	config.set_value("display", "fullscreen", fullscreen)

	config.set_value("audio", "master", master_volume)
	config.set_value("audio", "music",  music_volume)
	config.set_value("audio", "sound",  sound_volume)

	var error := config.save(SAVE_PATH)
	if error != OK: push_error("Failed to save settings: %s" % error)


func load_settings() -> void:
	var config := ConfigFile.new()
	var error := config.load(SAVE_PATH)

	if error != OK:
		if error != ERR_FILE_NOT_FOUND:
			push_warning("Failed to load settings: %s" % error)
		return

	resolution = config.get_value("display", "resolution", DEFAULT_RESOLUTION)
	fullscreen = config.get_value("display", "fullscreen", false)

	master_volume = config.get_value("audio", "master", 1.0)
	music_volume  = config.get_value("audio", "music",  1.0)
	sound_volume  = config.get_value("audio", "sound",  1.0)


func apply_settings() -> void:
	set_resolution(resolution, false)
	set_fullscreen(fullscreen, false)

	set_volume("Master", master_volume, false)
	set_volume("Music",  music_volume,  false)
	set_volume("Sound",  sound_volume,  false)


func set_resolution(new_resolution: Vector2i, save: bool = true) -> void:
	resolution = new_resolution
	if not fullscreen:
		DisplayServer.window_set_size(resolution)
		var screen_center := DisplayServer.screen_get_position() + Vector2i(DisplayServer.screen_get_size() / 2.0)
		get_window().position = screen_center - Vector2i(resolution / 2.0)

	if save: save_settings()


func set_fullscreen(enabled: bool, save: bool = true) -> void:
	fullscreen = enabled
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(resolution)

	if save: save_settings()


func set_volume(bus_name: String, volume: float, save: bool = true) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)

	if bus_index == -1:
		push_warning("Audio bus not found: " + bus_name)
		return

	volume = clampf(volume, 0.0, 1.0)
	AudioServer.set_bus_mute(bus_index, volume == 0.0)
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(maxf(volume, 0.0001)))

	match bus_name:
		"Master": master_volume = volume
		"Music" : music_volume  = volume
		"Sound" : sound_volume  = volume

	if save: save_settings()


func reset_settings() -> void:
	var config := ConfigFile.new()

	config.set_value("display", "resolution", DEFAULT_RESOLUTION)
	config.set_value("display", "fullscreen", false)

	config.set_value("audio", "master", 1.0)
	config.set_value("audio", "music",  1.0)
	config.set_value("audio", "sound",  1.0)

	var error := config.save(SAVE_PATH)
	if error != OK: push_error("Failed to save settings: %s" % error)

	apply_settings()