extends Node

const POOL_SIZE: int = 8

var _sfx_players: Array[AudioStreamPlayer] = []
var _next := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	for i in POOL_SIZE:
		var sfx_player := AudioStreamPlayer.new()
		sfx_player.bus = &"Sound"
		add_child(sfx_player)
		_sfx_players.append(sfx_player)


func play(stream: AudioStream, volume_db := 0.0, pitch := 1.0) -> void:
	if stream == null: return

	var sfx_player := _sfx_players[_next]
	_next = (_next + 1) % POOL_SIZE

	sfx_player.stream = stream
	sfx_player.volume_db = volume_db
	sfx_player.pitch_scale = pitch
	sfx_player.play()