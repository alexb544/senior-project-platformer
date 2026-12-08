class_name BaseLevel
extends Node2D
## Base class for levels

signal player_hit_hazard(hazard: Hazard)

const player_scene: PackedScene = preload("uid://cdg82mh4ljjty")

@export var level_id: int
@export var level_music: AudioStream

@export_group("Death")
@export var death_cover_time     : float = 0.25 ## Time to fade to black; timed so the screen is covered as the death burst ends.
@export var death_reveal_time    : float = 0.25 ## Time to fade back in once the camera is back at the spawn point.

var player: Player
var time_elapsed: float = 0.0
var timer_running: bool = false
var is_respawning: bool = false

@onready var camera         : LevelCamera = %LevelCamera
@onready var screen_fade    : ScreenFade  = %ScreenFade
@onready var player_spawn   : PlayerSpawn = %PlayerSpawn
@onready var level_triggers : Node2D      = %LevelTriggers
@onready var objects        : Node2D      = %Objects
@onready var hazards        : Node2D      = %Hazards
@onready var timer_label    : Label       = %TimerLabel

# Menus
@onready var pause_menu: PauseMenu = %PauseMenu
@onready var victory_screen: VictoryScreen = %VictoryScreen


func _ready() -> void:
	_connect_hazards()
	_spawn_player()
	Music.play(level_music)


func _process(delta: float) -> void:
	if timer_running:
		time_elapsed += delta
		timer_label.text = get_formatted_time()


func start_level() -> void:
	is_respawning = true
	await _spawn_sequence()
	is_respawning = false
	timer_running = true


func _spawn_player() -> void:
	player = player_scene.instantiate() as Player
	add_child(player)
	player.global_position = get_default_player_spawn()
	player.deactivate()
	_place_camera()


func _place_camera() -> void:
	if player:
		camera.global_position = player.global_position
		camera.reparent(player)
		camera.reset_smoothing()


func _connect_hazards() -> void:
	for child in hazards.get_children():
		if child is Hazard:
			child.player_contacted.connect(_on_player_hit_hazard)


func get_default_player_spawn() -> Vector2:
	return player_spawn.global_position


func get_formatted_time() -> String:
	var minutes := time_elapsed / 60
	var seconds := int(time_elapsed) % 60
	var msec    := int(fmod(time_elapsed, 1) * 100)
	return "%02d:%02d.%02d" % [minutes, seconds, msec]


func _on_finish_zone_entered(body: Player) -> void:
	if is_instance_of(body, Player):
		timer_running = false
		Save.complete_level(
			str(level_id),
			snappedf(time_elapsed, 0.01),
			get_formatted_time()
		)
		victory_screen.open(get_formatted_time())
		get_tree().paused = true

		if level_id + 1 == 0:
			victory_screen.continue_button.disabled = true
		else:
			victory_screen.next_level_id = level_id + 1


func _on_player_hit_hazard(hazard: Hazard) -> void:
	if is_respawning: return
	player_hit_hazard.emit(hazard)
	_death_sequence()


func _death_sequence() -> void:
	is_respawning = true

	# Vanish and burst into orbs immediately
	var burst := player.explode()
	camera.shake()

	# Start fading so the screen is covered as the burst ends
	var cover_delay := maxf(burst.lifetime - death_cover_time, 0.0)
	if cover_delay > 0.0:
		await get_tree().create_timer(cover_delay, false).timeout

	await screen_fade.cover(death_cover_time)

	# Screen is covered
	player.deactivate()
	player.global_position = get_default_player_spawn()
	camera.stop_shake()
	camera.reset_smoothing()
	await get_tree().process_frame
	await screen_fade.reveal(death_reveal_time)
	await _spawn_sequence()

	is_respawning = false


func _spawn_sequence() -> void:
	player.deactivate()
	player.global_position = get_default_player_spawn()
	await player_spawn.play_spawn()
	player.activate()
