class_name JumpState 
extends State

@export var idle_state: State
@export var move_state: State
@export var dash_state: State


func enter() -> void:
    if player.is_on_floor() or not player.coyote_timer.is_stopped():
        player.velocity.y = player.jump_velocity
        player.playback.travel("jump_rise")

    player.coyote_timer.stop()


func physics_update(delta: float) -> void:
    player.apply_gravity(delta)
    player.update_dir_facing()

    player.velocity.x = move_toward(
        player.velocity.x, 
        player.direction.x * player.speed, 
        player.acceleration * delta
    )

    player.velocity.y += player.gravity * delta

    if player.velocity.y > 0:
        player.playback.travel("jump_fall")

    if player.is_on_floor():
        player.playback.travel("land")

        if player.direction.x:
            state_machine.change_state(move_state)
        else:
            state_machine.change_state(idle_state)


func handle_input(event: InputEvent) -> void:
    if event.is_action_pressed("dash") and !player.has_dashed:
        state_machine.change_state(dash_state)