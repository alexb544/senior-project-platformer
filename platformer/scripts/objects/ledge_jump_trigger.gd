extends Area2D

@export var travel_speed := 4000.0
@export var landing_offset := Vector2.ZERO   # optional override
@onready var jump_target := $JumpTarget

func _ready():
	connect("body_entered", _on_body_entered)

func _on_body_entered(body):
	if body is Player:
		var target_pos: Vector2 = jump_target.global_position

		# If landing_offset is set, override the target
		if landing_offset != Vector2.ZERO:
			target_pos = global_position + landing_offset

		body.start_cutscene_travel(target_pos, travel_speed)
