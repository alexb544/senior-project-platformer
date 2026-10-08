class_name LedgeJumpState
extends State

@export var idle_state: State
@export var fall_state: State
@export var jump_state: State
@export var double_jump_state: State

@export var ledge_jump_velocity     : float = -500.0
@export var ledge_jump_deceleration : float = 1500.0


func enter() -> void:
    player.playback.travel("double_jump")
    player.velocity.y = ledge_jump_velocity


func physics_update(delta: float) -> void:
    player.handle_movement()
    player.velocity.y = move_toward(
        player.velocity.y,
        0,
        ledge_jump_deceleration * delta
    )
    player.velocity.x = move_toward(
        player.velocity.x,
        player.direction.x * player.speed,
        player.acceleration * delta
    )

    if Input.is_action_just_released("jump") or player.velocity.y >= 0:
        player.velocity.y = 0
        state_machine.change_state(fall_state)