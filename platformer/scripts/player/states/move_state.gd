class_name RunState 
extends State

@export var idle_state: State
@export var jump_state: State


func physics_update(delta: float) -> void:
    if player.direction.x:
        player.sprite.flip_h = player.direction.x < 0  
        player.velocity.x = move_toward(
            player.velocity.x, 
            player.direction.x * player.speed, 
            player.acceleration * delta
        )
    else:
        state_machine.change_state(idle_state)
    
func handle_input(_event: InputEvent):
    if Input.is_action_just_pressed("jump") and player.is_on_floor():
        state_machine.change_state(jump_state)