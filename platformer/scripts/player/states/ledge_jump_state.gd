class_name LedgeJumpState
extends State

@export var fall_state: State
@export var double_jump_state: State
@export var dash_state: State

@export var ledge_jump_velocity     : float = -350.0
@export var ledge_jump_deceleration : float = 1500.0


func enter() -> void:
    player.playback.travel("double_jump")
    player.velocity.y = ledge_jump_velocity


func physics_update(delta: float) -> void:
    player.handle_jump(delta, ledge_jump_deceleration, 0, true)

    if Input.is_action_just_released("jump") or player.velocity.y >= 0:
        player.velocity.y = 0
        state_machine.change_state(fall_state)

    elif Input.is_action_just_pressed("jump"):
        state_machine.change_state(double_jump_state)

    elif Input.is_action_just_pressed("dash") and player.can_dash:
        state_machine.change_state(dash_state)