extends Node

var _tween: Tween 
var _audio_player := AudioStreamPlayer.new()


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _audio_player.bus = &"Music"
    add_child(_audio_player)


func play(stream: AudioStream, fade_time: float = 0.0) -> void: 
    if stream == null:
        stop(fade_time)
        return

    if _audio_player.stream == stream and _audio_player.playing:
        return
    
    _reset_tween()
    
    if _audio_player.playing:
        _tween.tween_property(_audio_player, "volume_linear", 0.0, fade_time)
    _tween.tween_callback(_swap_to.bind(stream))
    _tween.tween_property(_audio_player, "volume_linear", 1.0, fade_time)


func stop(fade_time: float = 0.0) -> void:
    _reset_tween()
    _tween.tween_property(_audio_player, "volume_linear", 0.0, fade_time)
    _tween.tween_callback(_audio_player.stop)


func _swap_to(stream: AudioStream) -> void:
    _audio_player.volume_linear = 0.0
    _audio_player.stream = stream
    _audio_player.play()


func _reset_tween() -> void:
    if _tween:
        _tween.kill()
    _tween = create_tween()