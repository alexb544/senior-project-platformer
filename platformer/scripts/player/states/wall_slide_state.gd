class_name WallSlideState
extends State

@export var idle_state: State
@export var fall_state: State
@export var ledge_climb_state: State
@export var wall_jump_state: State

@export var wall_slide_gravity : float = 300.0
@export var wall_slide_velocity: float = 500.0


func enter() -> void:
    player.playback.travel("wall_slide")
    player.velocity.y = 0.0
    player.can_double_jump = true


func physics_update(delta: float) -> void:
    player.handle_movement()

    player.velocity.y = move_toward(
        player.velocity.y,
        wall_slide_velocity,
        wall_slide_gravity * delta
    )

    if player.is_on_floor():
        state_machine.change_state(idle_state)

    elif player.is_ledge() and player.is_space():
        state_machine.change_state(ledge_climb_state)
    
    elif not player.can_wall_slide():
        state_machine.change_state(fall_state)
    

func handle_input(event: InputEvent):
    if event.is_action_pressed("jump"):
        state_machine.change_state(wall_jump_state)