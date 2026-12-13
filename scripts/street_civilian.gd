extends Node2D
class_name StreetCivilian

var _clock := 0.0
var _tremor_seed := 1.7

func _ready() -> void:
	z_index = 25
	queue_redraw()


func _process(delta: float) -> void:
	_clock += delta
	queue_redraw()


func is_robbery_victim() -> bool:
	return true


func _draw() -> void:
	var tremor := sin(_clock * 19.0 + _tremor_seed) * 1.45
	var breath := sin(_clock * 3.2) * 0.9
	var ink := Color(0.008, 0.012, 0.022)
	var skin := Color(0.69, 0.47, 0.37)
	var skin_light := Color(0.86, 0.65, 0.52)
	var skin_shadow := Color(0.40, 0.25, 0.22)
	var jacket := Color(0.10, 0.24, 0.31)
	var jacket_light := Color(0.19, 0.39, 0.45)
	var jacket_shadow := Color(0.035, 0.085, 0.13)
	var pants := Color(0.075, 0.095, 0.14)

	_draw_oval(Vector2(0, -2), 47, 7, Color(0.008, 0.012, 0.02, 0.54), Color(0.008, 0.012, 0.02, 0.0), 0.0)
	draw_set_transform(Vector2(tremor, breath), 0.0, Vector2.ONE)

	# Bent legs and heavy shoes: the pose reads as a person crouching away from danger.
	_draw_limb(Vector2(-7, -39), Vector2(-27, -22), pants, ink, 15.0)
	_draw_limb(Vector2(-27, -22), Vector2(-47, -8), pants.lightened(0.08), ink, 12.0)
	_draw_limb(Vector2(8, -39), Vector2(26, -21), pants, ink, 15.0)
	_draw_limb(Vector2(26, -21), Vector2(43, -7), pants.lightened(0.08), ink, 12.0)
	_draw_shoe(Vector2(-49, -5), -1.0, ink)
	_draw_shoe(Vector2(42, -4), 1.0, ink)
	draw_line(Vector2(-31, -22), Vector2(-37, -16), Color(0.28, 0.35, 0.42), 1.6)
	draw_line(Vector2(24, -23), Vector2(33, -16), Color(0.28, 0.35, 0.42), 1.6)

	# Jacket torso is shaped around a hunched shoulder line, not a box.
	var torso := PackedVector2Array([
		Vector2(-23, -83), Vector2(-8, -91), Vector2(11, -89),
		Vector2(31, -75), Vector2(28, -53), Vector2(14, -35),
		Vector2(-13, -34), Vector2(-31, -49), Vector2(-34, -69)
	])
	draw_polygon(torso, PackedColorArray([jacket]))
	draw_polyline(PackedVector2Array([torso[0], torso[1], torso[2], torso[3], torso[4], torso[5], torso[6], torso[7], torso[8], torso[0]]), ink, 4.0)
	var chest_panel := PackedVector2Array([
		Vector2(-16, -80), Vector2(-2, -84), Vector2(16, -78),
		Vector2(20, -57), Vector2(0, -44), Vector2(-20, -57)
	])
	draw_polygon(chest_panel, PackedColorArray([jacket_shadow]))
	draw_polyline(PackedVector2Array([chest_panel[0], chest_panel[1], chest_panel[2], chest_panel[3], chest_panel[4], chest_panel[5], chest_panel[0]]), Color(0.025, 0.055, 0.085), 2.0)
	draw_line(Vector2(0, -82), Vector2(1, -43), jacket_light, 2.0)
	draw_line(Vector2(-17, -68), Vector2(-5, -63), Color(0.31, 0.48, 0.51), 1.5)
	draw_line(Vector2(7, -72), Vector2(20, -66), Color(0.31, 0.48, 0.51), 1.5)
	draw_line(Vector2(-8, -48), Vector2(-2, -42), Color(0.30, 0.43, 0.49), 1.3)

	# Both arms are raised defensively; elbows, wrists and fingers remain distinct.
	var shoulder_l := Vector2(-23, -79)
	var elbow_l := Vector2(-42, -96 + tremor * 0.35)
	var wrist_l := Vector2(-35, -116 + tremor * 0.45)
	var shoulder_r := Vector2(24, -78)
	var elbow_r := Vector2(43, -94 - tremor * 0.25)
	var wrist_r := Vector2(33, -111 - tremor * 0.35)
	_draw_limb(shoulder_l, elbow_l, jacket_shadow, ink, 12.0)
	_draw_limb(elbow_l, wrist_l, jacket_light, ink, 9.0)
	_draw_limb(shoulder_r, elbow_r, jacket, ink, 12.0)
	_draw_limb(elbow_r, wrist_r, jacket_light, ink, 9.0)
	_draw_palm(wrist_l + Vector2(-1, -1), skin, skin_shadow, ink, -1.0)
	_draw_palm(wrist_r + Vector2(1, -1), skin_light, skin_shadow, ink, 1.0)
	_draw_oval(Vector2(-42, -97), 5.2, 5.2, jacket_light, ink, 1.6)
	_draw_oval(Vector2(43, -95), 5.2, 5.2, jacket_light, ink, 1.6)

	# Neck, ears and jaw establish a readable head silhouette.
	draw_polygon(PackedVector2Array([
		Vector2(-7, -103), Vector2(8, -103), Vector2(10, -88),
		Vector2(2, -80), Vector2(-8, -87)
	]), PackedColorArray([skin_shadow]))
	_draw_oval(Vector2(0, -119), 14.0, 17.0, skin, ink, 2.6)
	_draw_oval(Vector2(-13, -118), 3.0, 4.5, skin_shadow, ink, 1.2)
	_draw_oval(Vector2(13, -118), 3.0, 4.5, skin_light, ink, 1.2)

	# Short, textured hair and an anxious expression.
	var hair := PackedVector2Array([
		Vector2(-14, -120), Vector2(-16, -131), Vector2(-10, -138),
		Vector2(-4, -136), Vector2(1, -140), Vector2(7, -135),
		Vector2(14, -132), Vector2(15, -120), Vector2(8, -126),
		Vector2(1, -124), Vector2(-6, -126)
	])
	draw_polygon(hair, PackedColorArray([Color(0.13, 0.075, 0.045)]))
	draw_polyline(PackedVector2Array([hair[0], hair[1], hair[2], hair[3], hair[4], hair[5], hair[6], hair[7]]), ink, 2.2)
	for strand in range(4):
		var sx := -9.0 + float(strand) * 5.0
		draw_line(Vector2(sx, -133), Vector2(sx + 2.0, -137 + float(strand % 2) * 2.0), Color(0.34, 0.21, 0.12), 1.3)
	draw_line(Vector2(-8, -119), Vector2(-2, -121), ink, 2.0)
	draw_line(Vector2(3, -121), Vector2(9, -119), ink, 2.0)
	draw_line(Vector2(-7, -116), Vector2(-3, -116), Color(0.025, 0.03, 0.045), 1.4)
	draw_line(Vector2(3, -116), Vector2(7, -116), Color(0.025, 0.03, 0.045), 1.4)
	draw_line(Vector2(0, -114), Vector2(-1, -109), skin_shadow, 1.2)
	draw_line(Vector2(-4, -106), Vector2(4, -106), Color(0.29, 0.10, 0.10), 1.7)
	draw_line(Vector2(-7, -128), Vector2(-2, -130), Color(0.22, 0.13, 0.10), 1.6)
	draw_line(Vector2(3, -130), Vector2(8, -128), Color(0.22, 0.13, 0.10), 1.6)
	draw_line(Vector2(-2, -103), Vector2(3, -102), skin_light, 1.0)

	# Fine stitching, folds and fabric highlights sell the comic-book finish.
	for fold in range(4):
		var y := -75.0 + float(fold) * 8.0
		draw_line(Vector2(-24.0 + float(fold) * 1.5, y), Vector2(-13.0, y + 4.0), jacket_light.darkened(0.15), 1.0)
		draw_line(Vector2(13.0, y + 2.0), Vector2(25.0 - float(fold), y + 6.0), jacket_light.darkened(0.15), 1.0)
	draw_line(Vector2(-29, -70), Vector2(-25, -57), Color(0.30, 0.51, 0.57), 1.6)
	draw_line(Vector2(28, -68), Vector2(23, -55), Color(0.30, 0.51, 0.57), 1.6)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_palm(center: Vector2, fill: Color, shadow: Color, ink: Color, direction: float) -> void:
	var palm := PackedVector2Array()
	if direction < 0.0:
		# Mirrored vertices are reversed too, keeping a stable winding for Godot's triangulator.
		palm = PackedVector2Array([
			center + Vector2(-5.0, 6.0),
			center + Vector2(-7.0, 0.0),
			center + Vector2(-4.0, -6.0),
			center + Vector2(2.0, -7.0),
			center + Vector2(6.0, -2.0),
			center + Vector2(5.0, 4.0)
		])
	else:
		palm = PackedVector2Array([
			center + Vector2(-5.0, 4.0),
			center + Vector2(-6.0, -2.0),
			center + Vector2(-2.0, -7.0),
			center + Vector2(4.0, -6.0),
			center + Vector2(7.0, 0.0),
			center + Vector2(5.0, 6.0)
		])
	draw_polygon(palm, PackedColorArray([fill]))
	draw_polyline(PackedVector2Array([palm[0], palm[1], palm[2], palm[3], palm[4], palm[5], palm[0]]), ink, 1.7)
	for finger in range(4):
		var x := (-4.0 + float(finger) * 3.0) * direction
		var tip := center + Vector2(x, -12.0 - float(finger % 2) * 1.8)
		draw_line(center + Vector2(x, -3.0), tip, ink, 2.0)
		draw_line(center + Vector2(x - 0.5, -4.0), tip + Vector2(-0.5, 0.0), fill.lightened(0.22), 1.0)
	draw_line(center + Vector2(-4.0 * direction, 2.0), center + Vector2(3.0 * direction, 4.0), shadow, 1.3)


func _draw_shoe(foot: Vector2, direction: float, ink: Color) -> void:
	var shape := PackedVector2Array()
	if direction < 0.0:
		# Reverse the mirrored path so the shoe stays a simple convex polygon.
		shape = PackedVector2Array([
			foot + Vector2(13.0, -1.0), foot + Vector2(11.0, 3.0),
			foot + Vector2(-12.0, 3.0), foot + Vector2(-14.0, -2.0),
			foot + Vector2(-7.0, -7.0), foot + Vector2(8.0, -7.0)
		])
	else:
		shape = PackedVector2Array([
			foot + Vector2(-8.0, -7.0), foot + Vector2(7.0, -7.0),
			foot + Vector2(14.0, -2.0), foot + Vector2(12.0, 3.0),
			foot + Vector2(-11.0, 3.0), foot + Vector2(-13.0, -1.0)
		])
	draw_polygon(shape, PackedColorArray([Color(0.035, 0.045, 0.065)]))
	draw_polyline(PackedVector2Array([shape[0], shape[1], shape[2], shape[3], shape[4], shape[5], shape[0]]), ink, 2.0)
	draw_line(foot + Vector2(-6.0, -2.0), foot + Vector2(7.0 * direction, -2.0), Color(0.28, 0.34, 0.40), 1.4)


func _draw_limb(a: Vector2, b: Vector2, fill: Color, ink: Color, width: float) -> void:
	draw_line(a, b, ink, width + 4.0)
	draw_line(a, b, fill, width)
	draw_line(a + Vector2(-1.0, -1.5), b + Vector2(-1.0, -1.5), fill.lightened(0.18), maxf(1.0, width * 0.13))


func _draw_oval(center: Vector2, rx: float, ry: float, fill: Color, ink: Color, outline: float) -> void:
	var points := PackedVector2Array()
	for i in range(28):
		var angle := float(i) * TAU / 28.0
		points.append(center + Vector2(cos(angle) * rx, sin(angle) * ry))
	draw_polygon(points, PackedColorArray([fill]))
	points.append(points[0])
	if outline > 0.0:
		draw_polyline(points, ink, outline)
