class_name DashState
extends State

@export var move_state: State
@export var jump_state: State
@export var fall_state: State

@export var dash_speed    : float = 500.0
@export var dash_timer    : float = 1.0
@export var dash_duration : float = 0.15

var direction: float # ensures the player can't turn around mid-dash

@onready var effect_sprite: AnimatedSprite2D = %EffectSprite


func enter() -> void:
	dash_timer = dash_duration
	direction = player.facing_direction
	player.velocity = Vector2.ZERO  # TODO: velocity.y instead?
	player.playback.travel("dash")


func exit() -> void:
	player.has_dashed = true
	player.dash_cooldown.start()


func physics_update(delta: float) -> void:
	player.velocity.x = direction * dash_speed
	dash_timer -= delta

	if dash_timer <= 0:
		if player.is_on_floor():
			state_machine.change_state(move_state)
		else:
			state_machine.change_state(fall_state)


func set_dust_fx() -> void:
	effect_sprite.position = player.position
	effect_sprite.flip_h = player.sprite.flip_h