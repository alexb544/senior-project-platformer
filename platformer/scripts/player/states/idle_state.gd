class_name IdleState 
extends State

@export var move_state: State
@export var jump_state: State


func enter() -> void:
    player.velocity.x = 0.0

func physics_update(_delta: float) -> void:
    if player.direction.x != 0:
        state_machine.change_state(move_state)
    
    elif Input.is_action_just_pressed("jump") and player.is_on_floor():
        state_machine.change_state(jump_state)