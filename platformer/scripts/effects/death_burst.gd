class_name DeathBurst
extends Node2D
## Orbs that burst outward from a point, then free themselves.

@export var orbs_per_ring  : int = 8 							## Number of orbs in each ring
@export var ring_speeds    : PackedFloat32Array = [75.0, 35.0]  ## Speed of each ring; one ring per entry.
@export var orb_radius     : float = 4.5
@export var lifetime       : float = 0.70   					## How long the burst lasts before freeing itself.
@export var blink_interval : float = 0.05  						## Seconds between flicker steps
@export var tint_from_player : bool = false 					## Take the orb colours from the player's current sprite frame instead of [colors].
@export var colors : PackedColorArray = [Color("4fd8ff"), Color("4fd8ff")] ## Orb colours: [0] outer body, [1] alternate flicker colour. Used as a fallback when tinting.

var _time       : float = 0.0
var _directions : PackedVector2Array
var _rings      : PackedInt32Array


func _ready() -> void:
	z_index = 50 # Draw above tiles and objects
	for ring in ring_speeds.size():
		var stagger := (PI / orbs_per_ring) * (ring % 2)
		
		for i in orbs_per_ring:
			_directions.append(Vector2.RIGHT.rotated(TAU * i / orbs_per_ring + stagger))
			_rings.append(ring)


func _process(delta: float) -> void:
	_time += delta
	if _time >= lifetime:
		queue_free()
		return
	queue_redraw()


## Replaces [colors] with [palette].
func set_palette(palette: PackedColorArray) -> void:
	if not palette.is_empty():
		colors = palette


func _draw() -> void:
	if colors.is_empty():
		return

	var blink  := int(_time / blink_interval) % 2
	var radius := maxf(orb_radius - blink, 1.0)

	for i in _directions.size():
		var ring  := _rings[i]
		var pos   := (_directions[i] * ring_speeds[ring] * _time).round() # whole pixels
		var color := colors[(ring + blink) % colors.size()]

		draw_circle(pos, radius, color, true, -1.0, false)
		draw_rect(Rect2(pos - Vector2.ONE, Vector2(2, 2)), Color.WHITE) # bright core
