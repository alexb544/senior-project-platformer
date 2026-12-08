class_name TutorialTV
extends Node2D
## A TV the player can read by pressing "interact" while standing near it.

signal opened
signal closed

@export_multiline var message: String = "Press E near signs to read them." ## Message text
@export var characters_per_second : float = 45.0 ## Typewriter speed
@export var close_distance        : float = 48.0 ## Distance before an open message closes
@export var default_pause         : float =  1.0  ## Seconds that [pause] waits

const _PAUSE_PATTERN := "\\[pause(?:=(\\d*\\.?\\d+))?\\]"

@onready var _sprite: AnimatedSprite2D = %TvAnimatedSprite
@onready var _area: Area2D = %InteractArea
@onready var _prompt: Label = %Prompt
@onready var _layer: CanvasLayer = %MessageLayer
@onready var _root: Control = %Root
@onready var _text: Label = %Text
@onready var _hint: Label = %Hint

var _player: Player = null
var _is_open := false
var _tween: Tween
var _type_tween: Tween
var _pause_regex := RegEx.create_from_string(_PAUSE_PATTERN)


func _ready() -> void:
	_area.body_entered.connect(_on_body_entered)
	_area.body_exited.connect(_on_body_exited)
	opened.connect(_on_opened)
	closed.connect(_on_closed)

	_layer.visible = false
	_prompt.visible = false

	set_process(false)
	_start_idle_animations()


func _unhandled_input(event: InputEvent) -> void:
	if _player == null or not event.is_action_pressed("interact"):
		return

	get_viewport().set_input_as_handled() # Stop other signs from reacting to the press.
	if _is_open:
		if _is_typing():
			_finish_typing() # First press reveals the rest of the text.
		else:
			close()
	else:
		open()


func _process(_delta: float) -> void:
	if not is_instance_valid(_player) \
		or global_position.distance_to(_player.global_position) > close_distance:
			close()


func open() -> void:
	if _is_open:
		return

	_is_open = true
	var parsed := _parse_message(message)
	_text.text = parsed.text
	_text.visible_characters = 0
	_root.modulate.a = 0.0
	_root.position.y = 6.0
	_layer.visible = true
	_update_prompt()

	if _tween: _tween.kill()
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(_root, "modulate:a", 1.0, 0.12)
	_tween.tween_property(_root, "position:y", 0.0, 0.18) \
		  .set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_start_typing(parsed.text, parsed.pauses)

	set_process(true)
	opened.emit()


func close() -> void:
	if not _is_open:
		return

	_is_open = false
	set_process(false)

	if _type_tween: _type_tween.kill()
	if _tween: _tween.kill()
	_tween = create_tween()
	_tween.tween_property(_root, "modulate:a", 0.0, 0.1)
	_tween.tween_callback(_layer.hide)

	# Check if player stepped out of range while reading
	if not is_instance_valid(_player) or not _area.overlaps_body(_player):
		_player = null

	_update_prompt()
	closed.emit()


func _parse_message(raw: String) -> Dictionary:
	var clean := ""
	var pauses: Array[Dictionary] = []
	var last := 0

	for m in _pause_regex.search_all(raw):
		clean += raw.substr(last, m.get_start() - last)
		var seconds := default_pause
		if m.get_string(1) != "":
			seconds = m.get_string(1).to_float()
		pauses.append({"at": clean.length(), "seconds": seconds})
		last = m.get_end()

	clean += raw.substr(last)
	return {"text": clean, "pauses": pauses}


func _start_typing(text: String, pauses: Array[Dictionary]) -> void:
	if _type_tween: _type_tween.kill()
	_type_tween = create_tween()
	_type_tween.tween_interval(0.08) # lets the box pop in first

	var shown := 0

	for pause in pauses:
		_tween_characters(shown, pause.at)
		shown = maxi(shown, pause.at)
		_type_tween.tween_interval(pause.seconds)

	_tween_characters(shown, text.length())
	_type_tween.tween_callback(_text.set.bind("visible_characters", -1))


func _is_typing() -> bool:
	return _type_tween != null and _type_tween.is_running()


func _finish_typing() -> void:
	if _type_tween: _type_tween.kill()
	_text.visible_characters = -1


func _tween_characters(from: int, to: int) -> void:
	if to <= from:
		return

	var duration := 0.0
	if characters_per_second > 0.0:
		duration = (to - from) / characters_per_second

	_type_tween.tween_property(_text, "visible_characters", to, duration).from(from)


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player = body as Player
		_update_prompt()


func _on_body_exited(body: Node2D) -> void:
	if body == _player and not _is_open:
		_player = null
		_update_prompt()


func _update_prompt() -> void:
	_prompt.visible = _player != null and not _is_open


func _start_idle_animations() -> void:
	# 'E' prompt hovers above the sign
	var base_y := _prompt.position.y
	var hover := create_tween().set_loops()
	hover.tween_property(_prompt, "position:y", base_y - 2.0, 0.45) \
		 .set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	hover.tween_property(_prompt, "position:y", base_y, 0.45) \
		 .set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# '[E]' hint blinks in the message box's corner
	var blink := create_tween().set_loops()
	blink.tween_property(_hint, "modulate:a", 0.35, 0.6)
	blink.tween_property(_hint, "modulate:a", 1.0, 0.6)


func _on_opened() -> void:
	_sprite.play("on")


func _on_closed() -> void:
	_sprite.play("off")
