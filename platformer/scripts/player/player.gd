class_name Player
extends CharacterBody2D

@export var speed         : float =  250.0
@export var acceleration  : float =  900.0
@export var jump_velocity : float = -500.0

var gravity: float = 1000.0 
var direction: Vector2 = Vector2.ZERO

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var state_machine: StateMachine = %StateMachine
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var playback: AnimationNodeStateMachinePlayback = animation_tree.get("parameters/playback")


func _ready() -> void:
	animation_tree.active = true

func _physics_process(delta: float) -> void:
	direction.x = Input.get_axis("left", "right")
	apply_gravity(delta)
	move_and_slide()

	update_animations()
	update_dir_facing()

func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

func update_animations():
	animation_tree.set("parameters/move/blend_position", direction.x)

func update_dir_facing():
	if direction.x != 0:
		sprite.flip_h = direction.x < 0