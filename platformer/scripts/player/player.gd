class_name Player
extends CharacterBody2D

@export var speed         : float =   200.0
@export var acceleration  : float =  1400.0
@export var deceleration  : float =  2200.0

var gravity    : float = 1000.0
var dir_facing : float = 1.0
var direction  : Vector2 = Vector2.ZERO

var has_dashed      : bool = false
var was_on_floor    : bool = true
var can_double_jump : bool = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var state_machine: StateMachine = %StateMachine
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var playback: AnimationNodeStateMachinePlayback = animation_tree.get("parameters/playback")

@onready var dash_cooldown : Timer = %DashCooldownTimer
@onready var coyote_timer  : Timer = %CoyoteTimer


func _ready() -> void:
	animation_tree.active = true

	if state_machine.initial_state:
		state_machine.change_state(state_machine.initial_state)


func _physics_process(_delta: float) -> void:
	direction.x = Input.get_axis("left", "right")
	was_on_floor = is_on_floor()

	# prevents the player's sprite from turning mid-dash
	if direction.x != 0 and state_machine.current_state != DashState:
		dir_facing = direction.x
	
	# reset double jump
	if is_on_floor():
		can_double_jump = true

	move_and_slide()
	update_animations()

	# must check after move_and_slide() to see if player fell
	if was_on_floor and not is_on_floor() and velocity.y >= 0:
		coyote_timer.start()


func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta


func update_animations():
	animation_tree.set("parameters/move/blend_position", direction.x)

	if state_machine.current_state is JumpState:
		animation_tree.set("parameters/jump/blend_position", clamp(velocity.y / 600.0, -1.0, 1.0))

	elif state_machine.current_state is FallState:
		animation_tree.set("parameters/jump/blend_position", 1.0)


func update_dir_facing():
	if direction.x != 0:
		sprite.flip_h = direction.x < 0


func _on_dash_cooldown_timer_timeout() -> void:
	has_dashed = false
