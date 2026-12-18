extends Node2D
class_name StreetCivilian

const ART_STYLE_ID := "comic_chaos_cel_shaded_v2"

signal downed(civilian: Node2D)

var health := 3
var is_dead := false
var _rescued := false
var _clock := 0.0
var _tremor_seed := 1.7


func _ready() -> void:
	z_index = 25
	queue_redraw()


func _process(delta: float) -> void:
	_clock += delta
	queue_redraw()


func take_damage(amount: int = 1) -> void:
	if _rescued or is_dead or amount <= 0:
		return
	health = maxi(0, health - amount)
	if health <= 0:
		is_dead = true
		downed.emit(self)
		var tween := create_tween()
		tween.tween_property(self, "modulate:a", 0.0, 1.1)
		tween.tween_callback(queue_free)
	queue_redraw()


func mark_rescued() -> void:
	if is_dead or _rescued:
		return
	_rescued = true
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 1.8)
	tween.tween_callback(queue_free)
	queue_redraw()


func is_safe() -> bool:
	return not is_dead and not _rescued


func is_rescued() -> bool:
	return _rescued


func get_health() -> int:
	return health


func is_robbery_victim() -> bool:
	return true


func get_visual_style_id() -> String:
	return ART_STYLE_ID


func _draw() -> void:
	var shake := 0.0 if _rescued or is_dead else sin(_clock * 18.0 + _tremor_seed) * 1.25
	var breathing := sin(_clock * (2.2 if _rescued else 3.0)) * (0.55 if _rescued else 1.1)
	if _rescued:
		draw_circle(Vector2(0.0, -72.0), 62.0, Color(0.30, 0.95, 0.68, 0.075))
		draw_arc(Vector2(0.0, -72.0), 58.0 + sin(_clock * 3.0) * 3.0, 0.0, TAU, 30, Color(0.52, 1.0, 0.76, 0.52), 2.5)
	var ink := Color(0.012, 0.015, 0.026)
	var skin := Color(0.88, 0.59, 0.43)
	var skin_light := Color(0.98, 0.73, 0.55)
	var skin_shadow := Color(0.46, 0.25, 0.21)
	var jacket := Color(0.12, 0.31, 0.42)
	var jacket_light := Color(0.25, 0.48, 0.58)
	var jacket_shadow := Color(0.045, 0.12, 0.19)
	var shirt := Color(0.79, 0.75, 0.66)
	var pants := Color(0.11, 0.14, 0.21)
	var pants_light := Color(0.22, 0.27, 0.34)

	# Shared street-NPC proportions: head around -108, shoulders around -82,
	# and the shoes sit on the same baseline as the thugs.
	_draw_oval(Vector2(0.0, -2.0), 35.0, 5.5, Color(0.008, 0.012, 0.02, 0.54), ink, 0.0)
	draw_set_transform(Vector2(shake, breathing), -0.035, Vector2.ONE)

	# A defensive crouch with one knee dropped, rather than a disconnected
	# oversized seated silhouette.
	var hip := Vector2(0.0, -39.0)
	var back_knee := Vector2(-23.0, -24.0)
	var back_foot := Vector2(-43.0, -3.0)
	var front_knee := Vector2(25.0, -18.0)
	var front_foot := Vector2(43.0, -2.0)
	_draw_limb(Vector2(-7.0, -39.0), back_knee, pants, ink, 13.0)
	_draw_limb(back_knee, back_foot, pants_light, ink, 10.0)
	_draw_limb(Vector2(8.0, -39.0), front_knee, pants, ink, 13.0)
	_draw_limb(front_knee, front_foot, pants_light, ink, 10.0)
	_draw_shoe(back_foot, -1.0, ink)
	_draw_shoe(front_foot, 1.0, ink)
	draw_line(back_knee + Vector2(-3.0, -3.0), back_knee + Vector2(-9.0, 3.0), Color(0.37, 0.44, 0.52), 1.5)
	draw_line(front_knee + Vector2(2.0, -3.0), front_knee + Vector2(8.0, 2.0), Color(0.37, 0.44, 0.52), 1.5)

	# Jacket silhouette and two hard-edged cel-shaded planes.
	var torso := PackedVector2Array([
		Vector2(-19.0, -87.0), Vector2(-8.0, -94.0), Vector2(12.0, -91.0),
		Vector2(29.0, -78.0), Vector2(26.0, -54.0), Vector2(14.0, -39.0),
		Vector2(-13.0, -38.0), Vector2(-29.0, -52.0), Vector2(-32.0, -72.0)
	])
	draw_polygon(torso, PackedColorArray([jacket]))
	draw_polyline(PackedVector2Array([torso[0], torso[1], torso[2], torso[3], torso[4], torso[5], torso[6], torso[7], torso[8], torso[0]]), ink, 4.0)
	var shadow_panel := PackedVector2Array([
		Vector2(-18.0, -81.0), Vector2(-5.0, -87.0), Vector2(-3.0, -59.0),
		Vector2(-18.0, -48.0), Vector2(-27.0, -66.0)
	])
	draw_polygon(shadow_panel, PackedColorArray([jacket_shadow]))
	var light_panel := PackedVector2Array([
		Vector2(4.0, -86.0), Vector2(21.0, -77.0), Vector2(18.0, -55.0),
		Vector2(5.0, -45.0), Vector2(0.0, -61.0)
	])
	draw_polygon(light_panel, PackedColorArray([jacket_light]))
	draw_polyline(PackedVector2Array([light_panel[0], light_panel[1], light_panel[2], light_panel[3], light_panel[4], light_panel[0]]), Color(0.035, 0.09, 0.13), 1.8)
	draw_polygon(PackedVector2Array([
		Vector2(-6.0, -85.0), Vector2(7.0, -85.0),
		Vector2(5.0, -48.0), Vector2(-4.0, -47.0)
	]), PackedColorArray([shirt]))
	draw_line(Vector2(1.0, -82.0), Vector2(0.0, -47.0), ink, 1.8)
	draw_line(Vector2(-18.0, -69.0), Vector2(-9.0, -62.0), jacket_light, 1.8)
	draw_line(Vector2(11.0, -71.0), Vector2(21.0, -64.0), Color(0.38, 0.60, 0.68), 1.4)
	draw_line(Vector2(-14.0, -48.0), Vector2(-8.0, -42.0), jacket_light.darkened(0.12), 1.4)

	# The far arm shields his head; the near arm presses the ribs.
	var far_shoulder := Vector2(-23.0, -79.0)
	var far_elbow := Vector2(-40.0, -93.0 + shake * 0.25)
	var far_wrist := Vector2(-34.0, -111.0 + shake * 0.35)
	_draw_limb(far_shoulder, far_elbow, jacket_shadow, ink, 10.0)
	_draw_limb(far_elbow, far_wrist, jacket_light, ink, 8.0)
	_draw_palm(far_wrist, skin_light, skin_shadow, ink, -1.0)
	_draw_oval(far_elbow, 4.6, 4.6, jacket_light, ink, 1.2)

	var near_shoulder := Vector2(22.0, -78.0)
	var near_elbow := Vector2(34.0, -62.0)
	var near_wrist := Vector2(17.0, -55.0)
	_draw_limb(near_shoulder, near_elbow, jacket, ink, 11.0)
	_draw_limb(near_elbow, near_wrist, jacket_light, ink, 8.0)
	_draw_oval(near_wrist, 6.3, 5.0, skin, ink, 1.7)
	draw_line(near_wrist + Vector2(-4.0, -1.0), near_wrist + Vector2(3.0, 1.0), skin_shadow, 1.5)
	draw_line(near_wrist + Vector2(-3.0, 2.0), near_wrist + Vector2(2.0, 3.0), skin_shadow, 1.2)

	# Neck, jaw and ears share the head scale and outline thickness used by thugs.
	draw_polygon(PackedVector2Array([
		Vector2(-6.0, -105.0), Vector2(7.0, -105.0), Vector2(9.0, -89.0),
		Vector2(1.0, -83.0), Vector2(-8.0, -90.0)
	]), PackedColorArray([skin_shadow]))
	var head := Vector2(0.0, -110.0)
	_draw_oval(head, 14.5, 16.5, skin, ink, 2.9)
	draw_circle(head + Vector2(-14.0, 0.0), 3.0, skin)
	draw_circle(head + Vector2(14.0, 0.0), 3.0, skin_light)

	# Messy hair with angular locks and visible brow.
	var hair := PackedVector2Array([
		head + Vector2(-14.0, -3.0), head + Vector2(-16.0, -13.0),
		head + Vector2(-9.0, -19.0), head + Vector2(-3.0, -16.0),
		head + Vector2(3.0, -20.0), head + Vector2(10.0, -15.0),
		head + Vector2(15.0, -9.0), head + Vector2(13.0, -2.0),
		head + Vector2(6.0, -8.0), head + Vector2(0.0, -7.0),
		head + Vector2(-7.0, -8.0)
	])
	draw_polygon(hair, PackedColorArray([Color(0.075, 0.045, 0.04)]))
	var hair_outline := hair.duplicate()
	hair_outline.append(hair[0])
	draw_polyline(hair_outline, ink, 2.7)
	draw_line(head + Vector2(-8.0, -13.0), head + Vector2(-3.0, -16.0), Color(0.30, 0.18, 0.13), 1.5)
	draw_line(head + Vector2(1.0, -15.0), head + Vector2(7.0, -17.0), Color(0.30, 0.18, 0.13), 1.5)

	# Wide, worried eyes and an open, non-graphic mouth.
	if _rescued:
		draw_line(head + Vector2(-9.0, 0.0), head + Vector2(-3.0, 2.0), ink, 2.2)
		draw_line(head + Vector2(3.0, 2.0), head + Vector2(9.0, 0.0), ink, 2.2)
		draw_arc(head + Vector2(0.0, 5.0), 5.0, 0.18, PI - 0.18, 12, Color(0.28, 0.10, 0.09), 2.0)
	elif is_dead:
		draw_line(head + Vector2(-9.0, 0.0), head + Vector2(-3.0, 0.0), ink, 2.0)
		draw_line(head + Vector2(3.0, 0.0), head + Vector2(9.0, 0.0), ink, 2.0)
	else:
		draw_line(head + Vector2(-9.0, -3.0), head + Vector2(-3.0, -5.0), ink, 2.2)
		draw_line(head + Vector2(3.0, -5.0), head + Vector2(9.0, -3.0), ink, 2.2)
		_draw_oval(head + Vector2(-5.0, 0.0), 3.0, 2.5, Color.WHITE, ink, 0.8)
		_draw_oval(head + Vector2(5.0, 0.0), 3.0, 2.5, Color.WHITE, ink, 0.8)
		draw_circle(head + Vector2(-4.0, 0.5), 1.2, Color(0.045, 0.06, 0.08))
		draw_circle(head + Vector2(6.0, 0.5), 1.2, Color(0.045, 0.06, 0.08))
		draw_line(head + Vector2(-1.0, 2.0), head + Vector2(-2.0, 6.0), skin_shadow, 1.4)
		_draw_oval(head + Vector2(2.0, 9.0), 3.6, 2.8, Color(0.30, 0.075, 0.085), ink, 1.1)
		_draw_oval(head + Vector2(9.0, 4.0), 3.0, 2.0, Color(0.57, 0.22, 0.21), ink, 0.8)

	# Creases and edge-lighting keep the cel-shaded surfaces readable at game scale.
	draw_line(Vector2(-25.0, -70.0), Vector2(-21.0, -57.0), Color(0.34, 0.59, 0.65), 1.8)
	draw_line(Vector2(27.0, -70.0), Vector2(21.0, -57.0), Color(0.34, 0.59, 0.65), 1.8)
	draw_line(Vector2(-12.0, -35.0), Vector2(10.0, -38.0), jacket_shadow, 2.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_palm(center: Vector2, fill: Color, shadow: Color, ink: Color, direction: float) -> void:
	var palm := PackedVector2Array()
	if direction < 0.0:
		palm = PackedVector2Array([
			center + Vector2(-5.0, 6.0), center + Vector2(-7.0, 0.0),
			center + Vector2(-4.0, -6.0), center + Vector2(2.0, -7.0),
			center + Vector2(6.0, -2.0), center + Vector2(5.0, 4.0)
		])
	else:
		palm = PackedVector2Array([
			center + Vector2(-5.0, 4.0), center + Vector2(-6.0, -2.0),
			center + Vector2(-2.0, -7.0), center + Vector2(4.0, -6.0),
			center + Vector2(7.0, 0.0), center + Vector2(5.0, 6.0)
		])
	draw_polygon(palm, PackedColorArray([fill]))
	draw_polyline(PackedVector2Array([palm[0], palm[1], palm[2], palm[3], palm[4], palm[5], palm[0]]), ink, 1.9)
	for finger in range(4):
		var x := (-4.0 + float(finger) * 3.0) * direction
		var tip := center + Vector2(x, -12.0 - float(finger % 2) * 1.8)
		draw_line(center + Vector2(x, -3.0), tip, ink, 2.1)
		draw_line(center + Vector2(x - 0.5, -4.0), tip + Vector2(-0.5, 0.0), fill.lightened(0.22), 1.0)
	draw_line(center + Vector2(-4.0 * direction, 2.0), center + Vector2(3.0 * direction, 4.0), shadow, 1.3)


func _draw_shoe(foot: Vector2, direction: float, ink: Color) -> void:
	var shoe := PackedVector2Array()
	if direction < 0.0:
		shoe = PackedVector2Array([
			foot + Vector2(13.0, -1.0), foot + Vector2(11.0, 3.0),
			foot + Vector2(-12.0, 3.0), foot + Vector2(-14.0, -2.0),
			foot + Vector2(-7.0, -7.0), foot + Vector2(8.0, -7.0)
		])
	else:
		shoe = PackedVector2Array([
			foot + Vector2(-8.0, -7.0), foot + Vector2(7.0, -7.0),
			foot + Vector2(14.0, -2.0), foot + Vector2(12.0, 3.0),
			foot + Vector2(-11.0, 3.0), foot + Vector2(-13.0, -1.0)
		])
	draw_polygon(shoe, PackedColorArray([Color(0.035, 0.045, 0.065)]))
	draw_polyline(PackedVector2Array([shoe[0], shoe[1], shoe[2], shoe[3], shoe[4], shoe[5], shoe[0]]), ink, 2.2)
	var foot_direction := -1.0 if direction < 0.0 else 1.0
	draw_line(foot + Vector2(-6.0 * foot_direction, -2.0), foot + Vector2(7.0 * foot_direction, -2.0), Color(0.30, 0.36, 0.43), 1.5)


func _draw_limb(a: Vector2, b: Vector2, fill: Color, ink: Color, width: float) -> void:
	draw_line(a, b, ink, width + 4.0)
	draw_line(a, b, fill, width)
	draw_line(a + Vector2(-1.0, -1.5), b + Vector2(-1.0, -1.5), fill.lightened(0.18), maxf(1.0, width * 0.16))


func _draw_oval(center: Vector2, rx: float, ry: float, fill: Color, ink: Color, outline: float) -> void:
	var points := PackedVector2Array()
	for i in range(24):
		var angle := float(i) * TAU / 24.0
		points.append(center + Vector2(cos(angle) * rx, sin(angle) * ry))
	draw_polygon(points, PackedColorArray([fill]))
	points.append(points[0])
	if outline > 0.0:
		draw_polyline(points, ink, outline)
