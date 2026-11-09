extends AnimatableBody2D

@export var offset := Vector2(300, 0)
@export var duration := 3.0
@export var start_progress := 0.0

var start_position: Vector2

func _ready():
	start_position = position

func _physics_process(_delta):
	var cycle = duration * 2.0
	var t = fmod(
		Time.get_ticks_msec() / 1000.0 + start_progress,
		cycle
	)

	var progress: float

	if t < duration:
		progress = t / duration
	else:
		progress = 1.0 - ((t - duration) / duration)

	position = start_position.lerp(
		start_position + offset,
		progress
	)
