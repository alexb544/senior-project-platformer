extends Area2D

@onready var finish_screen = $"../FinishScreen"

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body is Player:
		print("PLAYER DETECTED")
		print("FINISH SCREEN:", finish_screen)

		finish_screen.show_finish_screen(0.0)
