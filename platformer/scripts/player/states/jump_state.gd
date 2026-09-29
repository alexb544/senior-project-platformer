class_name JumpState
extends State

@export var idle_state: State
@export var move_state: State
@export var fall_state: State
@export var dash_state: State
@export var double_jump_state: State

@export var jump_velocity     : float = -500.0
@export var jump_deceleration : float = 1500.0


func enter() -> void:
    if player.is_on_floor() or not player.coyote_timer.is_stopped():
        player.velocity.y = jump_velocity
        player.playback.travel("jump")

    player.coyote_timer.stop()


func physics_update(delta: float) -> void:
    player.update_dir_facing()

    player.velocity.y = move_toward(
        player.velocity.y,
        0,
        jump_deceleration * delta
    )

    player.velocity.x = move_toward(
        player.velocity.x,
        player.direction.x * player.speed,
        player.acceleration * delta
    )

    if Input.is_action_just_released("jump") or player.velocity.y >= 0:
        player.velocity.y = 0
        state_machine.change_state(fall_state)

    if player.is_on_floor():
        if player.direction.x:
            state_machine.change_state(move_state)
        else:
            state_machine.change_state(idle_state)


func handle_input(event: InputEvent) -> void:
    if event.is_action_pressed("dash") and not player.has_dashed:
        state_machine.change_state(dash_state)
    
    elif event.is_action_pressed("jump") and player.can_double_jump:
        state_machine.change_state(double_jump_state)