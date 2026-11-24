extends Label

@export var state_machine: StateMachine


# func _ready() -> void:
# 	if OS.is_debug_build():
# 		show()
# 	else:
# 		hide()

func _process(_delta: float) -> void:
	text = "State: " + state_machine.current_state.name
