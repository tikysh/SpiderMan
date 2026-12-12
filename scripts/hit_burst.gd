extends Node2D

var burst_color: Color = Color(1.0, 0.92, 0.2)
var max_radius: float = 34.0
var _age: float = 0.0
var _lifetime: float = 0.18
var _rot: float = 0.0


func setup(pos: Vector2, col: Color = Color(1.0, 0.92, 0.2), radius: float = 34.0) -> void:
	global_position = pos
	burst_color = col
	max_radius = radius
	_rot = randf_range(0.0, TAU)
	z_index = 45


func _process(delta: float) -> void:
	_age += delta
	if _age >= _lifetime:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var t := _age / _lifetime
	var r := lerpf(max_radius * 0.4, max_radius, t)
	var alpha := 1.0 - t
	var pts := PackedVector2Array()
	var spikes := 7
	for i in range(spikes * 2):
		var ang := _rot + float(i) * PI / float(spikes)
		var rad := r if i % 2 == 0 else r * 0.42
		pts.append(Vector2(cos(ang) * rad, sin(ang) * rad))

	var fill := Color(burst_color.r, burst_color.g, burst_color.b, alpha)
	draw_polygon(pts, PackedColorArray([fill]))
	var ring := PackedVector2Array()
	for p in pts:
		ring.append(p)
	ring.append(pts[0])
	draw_polyline(ring, Color(0, 0, 0, alpha), 3.0)
	draw_circle(Vector2.ZERO, r * 0.28, Color(1, 1, 1, alpha))
