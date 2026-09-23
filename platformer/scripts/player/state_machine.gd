class_name StateMachine
extends Node

@export var player: Player
@export var initial_state: State

var current_state: State


func _ready() -> void:
	for child in get_children():
		if child is State:
			child.state_machine = self
			child.player = player

	if initial_state:
		change_state(initial_state)


func _process(delta: float) -> void:
	if current_state:
		current_state.update(delta)


func _physics_process(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)


func _input(event: InputEvent) -> void:
	if current_state:
		current_state.handle_input(event)


func change_state(new_state: State) -> void:
	if current_state:
		current_state.exit()

	current_state = new_state

	if current_state:
		current_state.enter()