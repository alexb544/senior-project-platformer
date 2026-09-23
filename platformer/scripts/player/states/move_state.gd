class_name RunState 
extends State

@export var idle_state: State
@export var jump_state: State
@export var dash_state: State


func physics_update(delta: float) -> void:
    player.apply_gravity(delta)
    player.update_dir_facing()

    if player.direction.x:
        player.velocity.x = move_toward(
            player.velocity.x, 
            player.direction.x * player.speed, 
            player.acceleration * delta
        )
    else:
        state_machine.change_state(idle_state)


func handle_input(event: InputEvent):
    if event.is_action_pressed("jump") and player.is_on_floor():
        state_machine.change_state(jump_state)
    
    elif event.is_action_pressed("dash") and !player.has_dashed:
        state_machine.change_state(dash_state)