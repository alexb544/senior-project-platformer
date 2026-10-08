@abstract
class_name State
extends Node
## Abstract class for states used with [StateMachine].[br]
    ## States inheriting [State] must define an [@export] variable for each unique state change.
    ## [codeblock]
    ##   class_name IdleState 
    ##   extends State
    ##   @export var move_state: State = %Move
    ##   @export var jump_state: State = %Jump
    ## [/codeblock]

var player: Player
var state_machine: StateMachine


## Called when `StateMachine` assigns a new state.[br]
    ## Sets up anything needed by the state that only needs to be ran once before the main logic starts.
func enter() -> void:
    pass


## Called when switching to another state.[br]
    ## Performs any cleanup needed before the next state enters.
func exit() -> void:
    pass


## Called on every rendered frame. Use when handling non-physics based logic (e.g. visuals, timers, non-critcal logic).[br] 
    ## Has a variable execution rate based on the game's current FPS; [delta] time varies every frame.[br]
    ## For more details, see: [method _process].
func update(_delta: float) -> void:
    pass


## Called a fixed number of times. Use when handling physics based logic (e.g. gravity, movement, collisions).[br]
    ## Has a fixed execution rate (default 60 ticks/sec). [delta] time remains constant every frame.[br]
    ## For more details, see: [method _physics_process].
func physics_update(_delta: float) -> void:
    pass


## Called whenever an [InputEvent] is recieved.
func handle_input(_event: InputEvent):
    pass