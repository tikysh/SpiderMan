extends Node2D
class_name MysterioStudio

const INK := Color(0.006, 0.009, 0.020, 1.0)
const STEEL := Color(0.12, 0.17, 0.25, 1.0)
const STEEL_LIGHT := Color(0.24, 0.32, 0.43, 1.0)
const VIOLET := Color(0.37, 0.20, 0.51, 1.0)
const CYAN := Color(0.25, 0.83, 0.97, 1.0)
const AMBER := Color(1.0, 0.62, 0.19, 1.0)

var _clock := 0.0


func _ready() -> void:
	name = "MysterioAbandonedStudio"
	z_index = -6
	_build_floor()
	queue_redraw()


func _build_floor() -> void:
	var floor_body := StaticBody2D.new()
	floor_body.name = "OpenStageFloor"
	floor_body.position = Vector2(1400.0, 623.0)
	floor_body.collision_layer = 1
	floor_body.collision_mask = 0
	var floor_shape := CollisionShape2D.new()
	floor_shape.name = "StageFloorCollision"
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(2800.0, 72.0)
	floor_shape.shape = rectangle
	floor_body.add_child(floor_shape)
	add_child(floor_body)

	var stage_lip := StaticBody2D.new()
	stage_lip.name = "LowStageLip"
	stage_lip.position = Vector2(2100.0, 535.0)
	stage_lip.collision_layer = 1
	stage_lip.collision_mask = 0
	var lip_shape := CollisionShape2D.new()
	var lip_rect := RectangleShape2D.new()
	lip_rect.size = Vector2(760.0, 20.0)
	lip_shape.shape = lip_rect
	stage_lip.add_child(lip_shape)
	add_child(stage_lip)


func get_geometry_probe() -> Dictionary:
	return {
		"open_stage_width": 2800.0,
		"floor_collision_width": 2800.0,
		"has_open_play_space": true,
		"has_low_stage_lip": true
	}


func _process(delta: float) -> void:
	_clock += delta
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(-40.0, -120.0, 2880.0, 750.0), Color(0.025, 0.035, 0.066, 1.0), true)
	for i in range(9):
		var x := float(i) * 330.0
		var wall := Color(0.07, 0.095, 0.14).lerp(Color(0.12, 0.10, 0.19), float(i % 3) / 3.0)
		draw_rect(Rect2(x, 70.0, 265.0, 470.0), wall, true)
		draw_rect(Rect2(x + 16.0, 84.0, 232.0, 440.0), Color(0.035, 0.045, 0.075), false, 4.0)
		for row in range(7):
			var y := 112.0 + float(row) * 58.0
			draw_line(Vector2(x + 25.0, y), Vector2(x + 236.0, y), Color(0.24, 0.27, 0.38, 0.58), 2.0, true)
		draw_line(Vector2(x + 126.0, 95.0), Vector2(x + 126.0, 518.0), Color(0.15, 0.20, 0.30, 0.56), 2.0, true)

	# A high, open soundstage truss and catwalks.
	draw_rect(Rect2(-20.0, 15.0, 2860.0, 18.0), STEEL, true)
	draw_line(Vector2(-20.0, 33.0), Vector2(2840.0, 33.0), INK, 4.0, true)
	for x in range(0, 2800, 170):
		draw_line(Vector2(float(x), 34.0), Vector2(float(x) + 52.0, 94.0), STEEL_LIGHT, 5.0, true)
		draw_line(Vector2(float(x) + 52.0, 94.0), Vector2(float(x) + 104.0, 34.0), STEEL_LIGHT, 5.0, true)
		draw_line(Vector2(float(x) + 52.0, 94.0), Vector2(float(x) + 52.0, 35.0), INK, 2.2, true)

	# Suspended Fresnel lamps with a slow electrical flicker.
	for i in range(7):
		var x := 170.0 + float(i) * 390.0
		var flicker := 0.75 + 0.25 * sin(_clock * 2.0 + float(i) * 1.7)
		draw_line(Vector2(x, 36.0), Vector2(x, 137.0), STEEL_LIGHT, 3.0, true)
		draw_circle(Vector2(x, 150.0), 22.0, INK)
		draw_circle(Vector2(x, 150.0), 16.0, Color(0.16, 0.20, 0.29))
		draw_circle(Vector2(x, 150.0), 10.0, Color(CYAN.r, CYAN.g, CYAN.b, 0.45 * flicker))
		draw_polygon(PackedVector2Array([
			Vector2(x - 17.0, 158.0), Vector2(x + 17.0, 158.0),
			Vector2(x + 132.0, 375.0), Vector2(x - 132.0, 375.0)
		]), PackedColorArray([Color(0.18, 0.70, 0.96, 0.045 * flicker)]))

	# Stage curtain: torn burgundy fabric, still hanging from the old rig.
	var curtain := PackedVector2Array([
		Vector2(80.0, 90.0), Vector2(430.0, 90.0), Vector2(390.0, 415.0),
		Vector2(345.0, 445.0), Vector2(290.0, 421.0), Vector2(245.0, 468.0),
		Vector2(195.0, 437.0), Vector2(145.0, 455.0), Vector2(95.0, 420.0)
	])
	_poly(curtain, Color(0.22, 0.035, 0.09, 0.94), INK, 4.0)
	for i in range(5):
		var x := 120.0 + float(i) * 58.0
		draw_line(Vector2(x, 105.0), Vector2(x - 18.0, 405.0), Color(0.58, 0.11, 0.21, 0.65), 3.0, true)

	# A modular city skyline flat, folded lighting frames and marked deck.
	_poly(PackedVector2Array([
		Vector2(580.0, 424.0), Vector2(580.0, 286.0), Vector2(705.0, 286.0),
		Vector2(705.0, 246.0), Vector2(835.0, 246.0), Vector2(835.0, 424.0)
	]), Color(0.045, 0.08, 0.15), STEEL_LIGHT, 3.0)
	for i in range(10):
		var wx := 595.0 + float(i) * 22.0
		draw_rect(Rect2(wx, 308.0, 10.0, 12.0), Color(0.98, 0.64, 0.27, 0.62), true)
		draw_rect(Rect2(wx, 342.0, 10.0, 12.0), Color(0.32, 0.78, 0.93, 0.46), true)
	draw_rect(Rect2(860.0, 370.0, 330.0, 18.0), STEEL, true)
	draw_rect(Rect2(860.0, 388.0, 330.0, 10.0), INK, true)
	draw_line(Vector2(875.0, 371.0), Vector2(925.0, 330.0), STEEL_LIGHT, 5.0, true)
	draw_line(Vector2(1175.0, 371.0), Vector2(1125.0, 330.0), STEEL_LIGHT, 5.0, true)

	# Physical projectors remain bolted to the catwalk; they are not magic.
	for i in range(3):
		var x := 1450.0 + float(i) * 360.0
		draw_rect(Rect2(x - 36.0, 439.0, 72.0, 54.0), STEEL, true)
		draw_rect(Rect2(x - 36.0, 439.0, 72.0, 54.0), INK, false, 3.0)
		draw_circle(Vector2(x, 465.0), 13.0, Color(0.025, 0.06, 0.10))
		draw_circle(Vector2(x, 465.0), 8.0, CYAN if i != 1 else AMBER)
		draw_line(Vector2(x - 12.0, 492.0), Vector2(x + 10.0, 520.0), STEEL_LIGHT, 3.0, true)

	# Open deck markings and cable channels.
	draw_rect(Rect2(0.0, 548.0, 2800.0, 76.0), Color(0.11, 0.13, 0.18), true)
	draw_line(Vector2(0.0, 549.0), Vector2(2800.0, 549.0), STEEL_LIGHT, 3.0, true)
	for x in range(0, 2800, 140):
		draw_line(Vector2(float(x), 554.0), Vector2(float(x) + 48.0, 554.0), AMBER, 2.2, true)
	draw_line(Vector2(0.0, 608.0), Vector2(2800.0, 608.0), INK, 5.0, true)
	draw_rect(Rect2(1240.0, 566.0, 320.0, 8.0), Color(0.22, 0.74, 0.91, 0.45), true)


func _poly(points: PackedVector2Array, fill: Color, outline: Color, width: float) -> void:
	draw_colored_polygon(points, fill)
	var closed := PackedVector2Array(points)
	closed.append(points[0])
	draw_polyline(closed, outline, width, true)
