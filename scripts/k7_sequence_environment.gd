extends Node2D

const ROOM_SIZE := Vector2(1280.0, 720.0)
const INK := Color(0.002, 0.006, 0.012)
const STEEL := Color(0.075, 0.105, 0.13)
const STEEL_EDGE := Color(0.28, 0.37, 0.41)
const CYAN := Color(0.23, 0.82, 0.94)
const ALARM := Color(1.0, 0.18, 0.11)

var mode := "arena"
var _clock := 0.0


func _ready() -> void:
	# World-space setpiece with a collision floor and hard arena boundaries.
	z_index = 8
	_build_world_collision()
	queue_redraw()


func set_mode(next_mode: String) -> void:
	if next_mode not in ["chase", "arena", "nightmare"]:
		next_mode = "arena"
	mode = next_mode
	queue_redraw()


func _build_world_collision() -> void:
	_add_static_box("K7Floor", Vector2(640.0, 608.0), Vector2(1280.0, 84.0))
	_add_static_box("K7LeftBoundary", Vector2(12.0, 360.0), Vector2(24.0, 720.0))
	_add_static_box("K7RightBoundary", Vector2(1268.0, 360.0), Vector2(24.0, 720.0))


func _add_static_box(node_name: String, center: Vector2, dimensions: Vector2) -> void:
	var body := StaticBody2D.new()
	body.name = node_name
	body.position = center
	body.collision_layer = 1
	body.collision_mask = 0
	var collision := CollisionShape2D.new()
	collision.name = "CollisionShape2D"
	var rectangle := RectangleShape2D.new()
	rectangle.size = dimensions
	collision.shape = rectangle
	body.add_child(collision)
	add_child(body)


func _process(delta: float) -> void:
	_clock += delta
	queue_redraw()


func _draw() -> void:
	if mode == "chase":
		_draw_chase_corridor()
	else:
		_draw_resonance_arena(mode == "nightmare")


func _draw_chase_corridor() -> void:
	var pulse := 0.5 + 0.5 * sin(_clock * 5.2)
	draw_rect(Rect2(Vector2.ZERO, ROOM_SIZE), Color(0.006, 0.014, 0.023))
	draw_polygon(PackedVector2Array([
		Vector2(0, 0), Vector2(1280, 0), Vector2(1120, 196), Vector2(160, 196)
	]), PackedColorArray([Color(0.018, 0.038, 0.052)]))
	draw_polygon(PackedVector2Array([
		Vector2(0, 0), Vector2(160, 196), Vector2(160, 566), Vector2(0, 720)
	]), PackedColorArray([Color(0.028, 0.052, 0.067)]))
	draw_polygon(PackedVector2Array([
		Vector2(1280, 0), Vector2(1120, 196), Vector2(1120, 566), Vector2(1280, 720)
	]), PackedColorArray([Color(0.025, 0.047, 0.062)]))
	for bay in range(7):
		var x := 178.0 + float(bay) * 154.0
		draw_line(Vector2(x, 190.0), Vector2(x, 560.0), Color(0.12, 0.19, 0.23), 12.0)
		draw_line(Vector2(x + 7.0, 202.0), Vector2(x + 7.0, 548.0), Color(0.31, 0.40, 0.43, 0.58), 2.4)
		draw_line(Vector2(x - 20.0, 214.0), Vector2(x + 20.0, 250.0), Color(0.19, 0.28, 0.32), 3.0)
		draw_line(Vector2(x + 20.0, 250.0), Vector2(x - 20.0, 287.0), Color(0.19, 0.28, 0.32), 3.0)
		if bay % 2 == 0:
			draw_rect(Rect2(x + 17.0, 312.0, 42.0, 84.0), Color(0.025, 0.047, 0.06))
			draw_rect(Rect2(x + 21.0, 318.0, 34.0, 72.0), Color(0.10, 0.17, 0.20))
			draw_line(Vector2(x + 24.0, 326.0), Vector2(x + 52.0, 326.0), STEEL_EDGE, 2.0)
	for pipe in range(5):
		var py := 74.0 + float(pipe) * 24.0
		draw_line(Vector2(0.0, py), Vector2(1280.0, py + 4.0), INK, 16.0)
		draw_line(Vector2(0.0, py - 2.0), Vector2(1280.0, py + 2.0), STEEL_EDGE, 3.0)
	for cable in range(8):
		var cx := 48.0 + float(cable) * 166.0
		var sag := 24.0 + float(cable % 3) * 12.0
		var points := PackedVector2Array([
			Vector2(cx, 92.0), Vector2(cx + 18.0, 136.0 + sag),
			Vector2(cx + 66.0, 144.0 + sag), Vector2(cx + 88.0, 102.0)
		])
		draw_polyline(points, INK, 8.0)
		draw_polyline(points, STEEL_EDGE, 2.0)
	for door_x in [390.0, 690.0, 990.0]:
		draw_rect(Rect2(door_x - 76.0, 178.0, 152.0, 14.0), Color(0.035, 0.02, 0.022))
		draw_rect(Rect2(door_x - 70.0, 181.0, 140.0, 6.0), Color(ALARM.r, ALARM.g, ALARM.b, 0.35 + pulse * 0.55))
		draw_line(Vector2(door_x - 78.0, 174.0), Vector2(door_x + 78.0, 174.0), STEEL_EDGE, 4.0)
	draw_polygon(PackedVector2Array([
		Vector2(160, 500), Vector2(1120, 500), Vector2(1280, 720), Vector2(0, 720)
	]), PackedColorArray([Color(0.035, 0.052, 0.061)]))
	draw_line(Vector2(0.0, 566.0), Vector2(1280.0, 566.0), Color(0.48, 0.58, 0.61), 5.0)
	draw_line(Vector2(160.0, 500.0), Vector2(0.0, 720.0), Color(0.17, 0.26, 0.30), 4.0)
	draw_line(Vector2(1120.0, 500.0), Vector2(1280.0, 720.0), Color(0.17, 0.26, 0.30), 4.0)
	for x in range(0, 1280, 80):
		draw_line(Vector2(float(x), 588.0), Vector2(float(x + 26), 720.0), Color(0.16, 0.23, 0.26, 0.62), 2.0)
	for y in [612.0, 666.0, 706.0]:
		draw_line(Vector2(0.0, y), Vector2(1280.0, y), Color(0.12, 0.19, 0.22, 0.62), 2.0)
	for i in range(22):
		var x := 24.0 + float(i) * 58.0
		draw_line(Vector2(x, 568.0), Vector2(x + 26.0, 568.0), Color(0.9, 0.63, 0.16, 0.76), 4.0)
	for lamp in range(6):
		var lx := 140.0 + float(lamp) * 202.0
		draw_rect(Rect2(lx - 24.0, 238.0, 48.0, 8.0), Color(0.015, 0.024, 0.03))
		draw_rect(Rect2(lx - 18.0, 240.0, 36.0, 4.0), Color(0.64, 0.86, 0.91, 0.44 + pulse * 0.2))
	for dust in range(28):
		var dx := fposmod(float(dust) * 149.0 + _clock * (2.0 + float(dust % 3)), 1240.0) + 20.0
		var dy := 225.0 + fposmod(float(dust) * 61.0, 305.0)
		draw_circle(Vector2(dx, dy), 1.0 + float(dust % 2), Color(0.69, 0.79, 0.82, 0.18))


func _draw_resonance_arena(nightmare: bool) -> void:
	var pulse := 0.5 + 0.5 * sin(_clock * 3.1)
	draw_rect(Rect2(Vector2.ZERO, ROOM_SIZE), Color(0.004, 0.011, 0.021))
	draw_polygon(PackedVector2Array([
		Vector2(0, 0), Vector2(1280, 0), Vector2(1088, 204), Vector2(192, 204)
	]), PackedColorArray([Color(0.016, 0.033, 0.049)]))
	draw_polygon(PackedVector2Array([
		Vector2(0, 0), Vector2(192, 204), Vector2(192, 566), Vector2(0, 720)
	]), PackedColorArray([Color(0.027, 0.049, 0.064)]))
	draw_polygon(PackedVector2Array([
		Vector2(1280, 0), Vector2(1088, 204), Vector2(1088, 566), Vector2(1280, 720)
	]), PackedColorArray([Color(0.024, 0.043, 0.059)]))
	for side in [-1.0, 1.0]:
		var x := 112.0 if side < 0.0 else 1168.0
		draw_polygon(PackedVector2Array([
			Vector2(x - 52.0, 174.0), Vector2(x + 52.0, 174.0),
			Vector2(x + 82.0, 556.0), Vector2(x - 82.0, 556.0)
		]), PackedColorArray([Color(0.035, 0.06, 0.076)]))
		for rib in range(7):
			var rx := x - 42.0 + float(rib) * 14.0
			draw_line(Vector2(rx, 202.0), Vector2(rx + side * 4.0, 540.0), STEEL_EDGE, 3.0)
		draw_circle(Vector2(x, 220.0), 18.0, Color(ALARM.r, ALARM.g, ALARM.b, 0.12 + pulse * 0.10))
		draw_circle(Vector2(x, 220.0), 6.0, Color(ALARM.r, ALARM.g, ALARM.b, 0.68))
	draw_rect(Rect2(170.0, 116.0, 940.0, 18.0), Color(0.025, 0.043, 0.056))
	draw_line(Vector2(170.0, 116.0), Vector2(1110.0, 116.0), STEEL_EDGE, 5.0)
	for x in range(210, 1111, 150):
		draw_line(Vector2(float(x), 116.0), Vector2(float(x + 28), 202.0), Color(0.22, 0.31, 0.36), 4.0)
	for i in range(6):
		var x := 216.0 + float(i) * 170.0
		draw_rect(Rect2(x, 146.0, 12.0, 154.0), Color(0.025, 0.05, 0.068))
		draw_rect(Rect2(x + 3.0, 152.0, 6.0, 130.0), Color(CYAN.r, CYAN.g, CYAN.b, 0.18 + pulse * 0.18))
		draw_circle(Vector2(x + 6.0, 160.0), 8.0, Color(CYAN.r, CYAN.g, CYAN.b, 0.44 + pulse * 0.24))
	for ring in range(5):
		var radius := 104.0 + float(ring) * 39.0
		draw_arc(Vector2(640.0, 300.0), radius, 0.12, PI - 0.12, 72, Color(0.28, 0.48, 0.55, 0.53 - float(ring) * 0.075), 7.0 - float(ring) * 0.8)
		draw_arc(Vector2(640.0, 300.0), radius, PI + 0.12, TAU - 0.12, 72, Color(0.28, 0.48, 0.55, 0.53 - float(ring) * 0.075), 7.0 - float(ring) * 0.8)
	draw_rect(Rect2(628.0, 250.0, 24.0, 100.0), Color(0.13, 0.23, 0.28))
	draw_line(Vector2(640.0, 238.0), Vector2(640.0, 360.0), Color(CYAN.r, CYAN.g, CYAN.b, 0.75), 3.0)
	for side in [-1.0, 1.0]:
		var x := 250.0 if side < 0.0 else 1030.0
		draw_rect(Rect2(x - 64.0, 378.0, 128.0, 150.0), Color(0.025, 0.042, 0.055))
		draw_rect(Rect2(x - 64.0, 378.0, 128.0, 150.0), STEEL_EDGE, false, 4.0)
		for row in range(4):
			for col in range(4):
				draw_rect(Rect2(x - 48.0 + float(col) * 25.0, 394.0 + float(row) * 28.0, 14.0, 9.0), Color(CYAN.r, CYAN.g, CYAN.b, 0.22 + pulse * 0.16))
		for pipe in range(3):
			draw_line(Vector2(x - 46.0 + float(pipe) * 44.0, 528.0), Vector2(x - 62.0 + float(pipe) * 44.0, 566.0), Color(0.27, 0.37, 0.41), 5.0)
	draw_polygon(PackedVector2Array([
		Vector2(192, 566), Vector2(1088, 566), Vector2(1280, 720), Vector2(0, 720)
	]), PackedColorArray([Color(0.025, 0.041, 0.052)]))
	draw_line(Vector2(0.0, 566.0), Vector2(1280.0, 566.0), Color(0.48, 0.58, 0.62), 5.0)
	for x in range(214, 1089, 74):
		draw_line(Vector2(float(x), 570.0), Vector2(float(x - 24), 720.0), Color(0.15, 0.24, 0.28, 0.68), 2.0)
	for y in [602.0, 652.0, 700.0]:
		draw_line(Vector2(0.0, y), Vector2(1280.0, y), Color(0.10, 0.17, 0.20, 0.68), 2.0)
	for x in [46.0, 1234.0]:
		draw_rect(Rect2(x - 16.0, 535.0, 32.0, 31.0), Color(0.91, 0.61, 0.14))
		for stripe in range(3):
			draw_line(Vector2(x - 14.0 + float(stripe) * 12.0, 537.0), Vector2(x - 4.0 + float(stripe) * 12.0, 565.0), INK, 4.0)
	for side in [-1.0, 1.0]:
		var x := 120.0 if side < 0.0 else 1160.0
		draw_polygon(PackedVector2Array([
			Vector2(x - 54.0, 550.0), Vector2(x - 34.0, 514.0),
			Vector2(x + 44.0, 514.0), Vector2(x + 64.0, 550.0)
		]), PackedColorArray([Color(0.02, 0.033, 0.044)]))
		draw_line(Vector2(x - 34.0, 519.0), Vector2(x + 44.0, 519.0), STEEL_EDGE, 3.0)
	for light in range(4):
		var lx := 190.0 + float(light) * 300.0
		var beam := 0.12 + 0.04 * sin(_clock * 2.2 + float(light))
		draw_polygon(PackedVector2Array([
			Vector2(lx - 10.0, 132.0), Vector2(lx + 10.0, 132.0),
			Vector2(lx + 88.0, 566.0), Vector2(lx - 88.0, 566.0)
		]), PackedColorArray([Color(0.30, 0.76, 0.88, beam)]))
	for dust in range(24):
		var dx := fposmod(float(dust) * 173.0 + _clock * (3.0 + float(dust % 4)), 1260.0) + 10.0
		var dy := 196.0 + fposmod(float(dust) * 67.0, 360.0)
		draw_circle(Vector2(dx, dy), 1.0 + float(dust % 2), Color(0.76, 0.87, 0.91, 0.18))
	if nightmare:
		_draw_symbiote_overgrowth()


func _draw_symbiote_overgrowth() -> void:
	for side in [-1.0, 1.0]:
		for row in range(4):
			var root := Vector2(34.0 if side < 0.0 else 1246.0, 558.0 - float(row) * 58.0)
			var reach := 220.0 + float(row) * 58.0
			var wave := sin(_clock * (1.8 + float(row) * 0.15) + side) * (18.0 + float(row) * 5.0)
			var tip := root + Vector2(-side * reach, -110.0 - wave)
			var path := PackedVector2Array([
				root, root + Vector2(-side * 58.0, -26.0),
				root + Vector2(-side * reach * 0.55, -66.0 + wave * 0.25), tip
			])
			draw_polyline(path, INK, 31.0 - float(row) * 2.0)
			draw_polyline(path, Color(0.045, 0.065, 0.085), 19.0 - float(row) * 1.5)
			draw_polyline(PackedVector2Array([path[1], path[2], path[3]]), Color(0.15, 0.21, 0.25, 0.7), 3.0)
	for i in range(7):
		var x := 170.0 + float(i) * 156.0
		var wave := sin(_clock * 2.8 + float(i) * 1.7) * 12.0
		draw_line(Vector2(x, 570.0), Vector2(x + 42.0, 540.0 + wave), INK, 17.0)
		draw_line(Vector2(x, 570.0), Vector2(x + 42.0, 540.0 + wave), Color(0.065, 0.09, 0.11), 7.0)
