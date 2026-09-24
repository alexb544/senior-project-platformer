## Abstract class for states used with a `StateMachine`.
## Each individual state should have `@export` variables defined and set in the Inspector panel
## for any state that can be switched to.
@abstract
class_name State
extends Node

var player: Player
var state_machine: StateMachine


## Called when `StateMachine` assigns a new state.
## Initializes the state before running frame logic.
func enter() -> void:
    pass


## Called when switching to another state.
## Used to perform cleanup before the next state enters.
func exit() -> void:
    pass


## Called every process frame.
## Used to handle frame logic.
func update(_delta: float) -> void:
    pass


## Called every physics frame.
## Used to handles movement logic.
func physics_update(_delta: float) -> void:
    pass


## Called whenever an `InputEvent` is recieved.
func handle_input(_event: InputEvent):
    pass