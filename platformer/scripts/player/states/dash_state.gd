class_name DashState
extends State

@export var idle_state: State
@export var move_state: State
@export var jump_state: State

@export var dash_speed    : float = 500.0
@export var dash_timer    : float = 1.0
@export var dash_duration : float = 0.15

var is_dashing: bool = false
var dir_facing: float # ensures the player can't turn around mid-dash

@onready var effect_sprite: AnimatedSprite2D = %EffectSprite


func enter() -> void:
    is_dashing = true
    dash_timer = dash_duration
    dir_facing = player.dir_facing

    player.velocity = Vector2.ZERO
    player.playback.travel("dash")


func exit() -> void:
    player.has_dashed = true
    player.dash_cooldown.start()


func physics_update(delta: float) -> void:
    player.velocity.x = dir_facing * dash_speed
    dash_timer -= delta

    if dash_timer <= 0:
        is_dashing = false

        if player.is_on_floor():
            if player.direction.x:
                state_machine.change_state(move_state)
            else:
                state_machine.change_state(idle_state)
        else:
            state_machine.change_state(jump_state)


func set_dust_fx() -> void:
    effect_sprite.global_position = player.global_position
    effect_sprite.flip_h = player.sprite.flip_h