class_name DoubleJumpState
extends State

@export var move_state: State
@export var fall_state: State
@export var dash_state: State

@export var double_jump_velocity     : float = -450.0
@export var double_jump_deceleration : float = 1500.0


func enter() -> void:
    player.playback.travel("double_jump")
    player.velocity.y = double_jump_velocity
    player.can_double_jump = false


func physics_update(delta: float) -> void:
    player.velocity.y = move_toward(
        player.velocity.y,
        0,
        double_jump_deceleration * delta
    )
    player.handle_movement(delta)

    if Input.is_action_just_released("jump") or player.velocity.y >= 0:
        player.velocity.y = 0
        state_machine.change_state(fall_state)

    if player.is_on_floor():
        state_machine.change_state(move_state)


func handle_input(event: InputEvent) -> void:
    if event.is_action_pressed("dash") and !player.has_dashed:
        state_machine.change_state(dash_state)