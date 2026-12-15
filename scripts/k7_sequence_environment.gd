extends Node2D

const WORLD_WIDTH := 7000.0
const FLOOR_TOP := 560.0
const INK := Color(0.002, 0.006, 0.012)
const STEEL := Color(0.075, 0.105, 0.13)
const STEEL_EDGE := Color(0.28, 0.37, 0.41)
const CYAN := Color(0.23, 0.82, 0.94)
const ALARM := Color(1.0, 0.18, 0.11)
const DOOR_POSITIONS := [560.0, 1160.0, 1760.0]
const ARENA_START := 2250.0
const WALL_X := 4250.0
const COURTYARD_END := 6900.0

var mode := "arena"
var nightmare_focus := Vector2(3220.0, FLOOR_TOP)
var trap_active := false
var trap_center := Vector2.ZERO
var _trap_bodies: Array[StaticBody2D] = []
var doors_closed: Array[bool] = [false, false, false]
var doors_succeeded: Array[bool] = [false, false, false]
var _door_hold_timer: Array[float] = [0.0, 0.0, 0.0]
var wall_breached := false
var symbiote_destroyed := false
var symbiote_remains_position := Vector2(3650.0, FLOOR_TOP)
var _clock := 0.0
var _door_bodies: Array[StaticBody2D] = []
var _wall_shape: CollisionShape2D


func _ready() -> void:
	z_index = -8
	_build_world_collision()
	queue_redraw()


func set_mode(next_mode: String) -> void:
	if next_mode not in ["archive", "calibration", "chase", "arena", "nightmare", "courtyard", "aftermath"]:
		next_mode = "arena"
	mode = next_mode
	queue_redraw()


func _build_world_collision() -> void:
	_add_static_box("K7Floor", Vector2(WORLD_WIDTH * 0.5, 640.0), Vector2(WORLD_WIDTH, 160.0), 1, 0)
	_add_static_box("K7LeftBoundary", Vector2(0.0, 330.0), Vector2(30.0, 660.0), 1, 0)
	_add_static_box("K7RightBoundary", Vector2(WORLD_WIDTH, 330.0), Vector2(30.0, 660.0), 1, 0)
	for i in range(DOOR_POSITIONS.size()):
		var door := _add_static_box("BlastDoor%d" % (i + 1), Vector2(DOOR_POSITIONS[i], 340.0), Vector2(64.0, 440.0), 1, 0)
		var shape := door.get_node("CollisionShape2D") as CollisionShape2D
		shape.disabled = true
		_door_bodies.append(door)
	var wall := _add_static_box("OscorpCourtyardWall", Vector2(WALL_X, 310.0), Vector2(40.0, 500.0), 1, 0)
	_wall_shape = wall.get_node("CollisionShape2D") as CollisionShape2D


func _add_static_box(node_name: String, center: Vector2, dimensions: Vector2, layer: int, mask: int) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.name = node_name
	body.position = center
	body.collision_layer = layer
	body.collision_mask = mask
	var collision := CollisionShape2D.new()
	collision.name = "CollisionShape2D"
	var rectangle := RectangleShape2D.new()
	rectangle.size = dimensions
	collision.shape = rectangle
	body.add_child(collision)
	add_child(body)
	return body


func close_blast_door(index: int) -> bool:
	if index < 0 or index >= _door_bodies.size() or doors_succeeded[index]:
		return false
	doors_succeeded[index] = true
	doors_closed[index] = true
	_door_hold_timer[index] = 2.15
	var shape := _door_bodies[index].get_node("CollisionShape2D") as CollisionShape2D
	shape.set_deferred("disabled", false)
	queue_redraw()
	return true


func breach_courtyard_wall() -> void:
	if wall_breached:
		return
	wall_breached = true
	if is_instance_valid(_wall_shape):
		_wall_shape.set_deferred("disabled", true)
	queue_redraw()


func set_nightmare_focus(world_position: Vector2) -> void:
	nightmare_focus = world_position
	queue_redraw()


func trap_player_with_tendrils(world_position: Vector2) -> void:
	if trap_active:
		return
	trap_active = true
	trap_center = world_position
	for body in _trap_bodies:
		if is_instance_valid(body):
			body.queue_free()
	_trap_bodies.clear()
	_trap_bodies.append(_add_static_box("TendrilTrapLeft", world_position + Vector2(-88.0, -94.0), Vector2(24.0, 188.0), 1, 0))
	_trap_bodies.append(_add_static_box("TendrilTrapRight", world_position + Vector2(88.0, -94.0), Vector2(24.0, 188.0), 1, 0))
	_trap_bodies.append(_add_static_box("TendrilTrapRoof", world_position + Vector2(0.0, -194.0), Vector2(196.0, 22.0), 1, 0))
	queue_redraw()


func mark_symbiote_destroyed(world_position: Vector2) -> void:
	symbiote_destroyed = true
	symbiote_remains_position = world_position
	mode = "aftermath"
	queue_redraw()


func get_web_swing_anchors() -> Array[Vector2]:
	var anchors: Array[Vector2] = []
	for x in range(250, int(COURTYARD_END), 220):
		var height := 150.0 + float((x / 220) % 4) * 32.0
		anchors.append(Vector2(float(x), height))
	return anchors


func get_web_zip_anchor(player_position: Vector2, facing: int) -> Vector2:
	var preferred_x := player_position.x + float(facing) * 440.0
	var best := Vector2.ZERO
	var best_distance := INF
	for anchor in get_web_swing_anchors():
		var offset := anchor - player_position
		if offset.x * float(facing) < 70.0 or offset.y > -100.0:
			continue
		var distance := absf(anchor.x - preferred_x) + absf(offset.y + 220.0) * 0.42
		if offset.length() < 180.0 or offset.length() > 610.0:
			continue
		if distance < best_distance:
			best_distance = distance
			best = anchor
	return best


func _process(delta: float) -> void:
	_clock += delta
	for i in range(_door_hold_timer.size()):
		if not doors_closed[i]:
			continue
		_door_hold_timer[i] = maxf(0.0, _door_hold_timer[i] - delta)
		if _door_hold_timer[i] <= 0.0:
			doors_closed[i] = false
			var shape := _door_bodies[i].get_node("CollisionShape2D") as CollisionShape2D
			shape.set_deferred("disabled", true)
	queue_redraw()


func _draw() -> void:
	# The setpiece occupies the whole playable world, so no city layer can
	# peek through when the camera travels from the archive to the courtyard.
	draw_rect(Rect2(0.0, 0.0, WORLD_WIDTH, 720.0), Color(0.004, 0.010, 0.019))
	_draw_corridor()
	_draw_resonance_hall()
	_draw_courtyard()
	_draw_world_floor()
	_draw_blast_doors()
	_draw_courtyard_wall()
	if mode == "nightmare":
		_draw_symbiote_overgrowth()
	if trap_active:
		_draw_tendril_trap()
	if symbiote_destroyed:
		_draw_dead_symbiote()


func _draw_corridor() -> void:
	var pulse := 0.5 + 0.5 * sin(_clock * 5.2)
	draw_polygon(PackedVector2Array([
		Vector2(0, 0), Vector2(ARENA_START, 0), Vector2(ARENA_START - 180.0, 198.0), Vector2(150, 198.0)
	]), PackedColorArray([Color(0.014, 0.030, 0.043)]))
	for bay in range(11):
		var x := 150.0 + float(bay) * 196.0
		draw_line(Vector2(x, 184.0), Vector2(x, 555.0), Color(0.10, 0.17, 0.21), 15.0)
		draw_line(Vector2(x + 7.0, 202.0), Vector2(x + 7.0, 545.0), Color(0.31, 0.40, 0.43, 0.54), 2.4)
		draw_line(Vector2(x - 24.0, 216.0), Vector2(x + 20.0, 252.0), Color(0.19, 0.28, 0.32), 3.0)
		draw_line(Vector2(x + 20.0, 252.0), Vector2(x - 20.0, 290.0), Color(0.19, 0.28, 0.32), 3.0)
		if bay % 2 == 0:
			draw_rect(Rect2(x + 18.0, 320.0, 44.0, 86.0), Color(0.025, 0.047, 0.06))
			draw_rect(Rect2(x + 22.0, 326.0, 36.0, 74.0), Color(0.10, 0.17, 0.20))
			draw_line(Vector2(x + 25.0, 334.0), Vector2(x + 54.0, 334.0), STEEL_EDGE, 2.0)
	for pipe in range(6):
		var py := 68.0 + float(pipe) * 23.0
		draw_line(Vector2(0.0, py), Vector2(ARENA_START, py + 4.0), INK, 17.0)
		draw_line(Vector2(0.0, py - 2.0), Vector2(ARENA_START, py + 2.0), STEEL_EDGE, 2.6)
	for lamp in range(11):
		var lx := 100.0 + float(lamp) * 198.0
		draw_rect(Rect2(lx - 26.0, 244.0, 52.0, 8.0), Color(0.015, 0.024, 0.03))
		draw_rect(Rect2(lx - 19.0, 246.0, 38.0, 4.0), Color(0.64, 0.86, 0.91, 0.40 + pulse * 0.22))
	for cable in range(10):
		var cx := 48.0 + float(cable) * 210.0
		var sag := 24.0 + float(cable % 3) * 12.0
		var points := PackedVector2Array([
			Vector2(cx, 92.0), Vector2(cx + 18.0, 136.0 + sag),
			Vector2(cx + 66.0, 144.0 + sag), Vector2(cx + 88.0, 102.0)
		])
		draw_polyline(points, INK, 8.0)
		draw_polyline(points, STEEL_EDGE, 2.0)
	for dust in range(46):
		var dx := fposmod(float(dust) * 149.0 + _clock * (2.0 + float(dust % 3)), ARENA_START - 40.0) + 20.0
		var dy := 225.0 + fposmod(float(dust) * 61.0, 305.0)
		draw_circle(Vector2(dx, dy), 1.0 + float(dust % 2), Color(0.69, 0.79, 0.82, 0.16))


func _draw_resonance_hall() -> void:
	draw_polygon(PackedVector2Array([
		Vector2(ARENA_START, 0), Vector2(WALL_X, 0), Vector2(WALL_X, 190),
		Vector2(WALL_X - 180.0, 210), Vector2(ARENA_START + 180.0, 210)
	]), PackedColorArray([Color(0.012, 0.025, 0.040)]))
	for bay in range(9):
		var x := ARENA_START + 150.0 + float(bay) * 205.0
		var h := 275.0 + float((bay * 39) % 116)
		draw_rect(Rect2(x, 160.0, 104.0, h), Color(0.022, 0.044, 0.061))
		draw_rect(Rect2(x + 8.0, 170.0, 88.0, h - 18.0), Color(0.045, 0.073, 0.091))
		draw_line(Vector2(x + 8.0, 172.0), Vector2(x + 96.0, 172.0), STEEL_EDGE, 2.4)
		for bolt in range(5):
			draw_circle(Vector2(x + 14.0 + float(bolt) * 18.0, 188.0), 2.0, Color(0.43, 0.52, 0.55, 0.6))
	# Resonance rings and broken magnetic support.
	for ring in range(6):
		var radius := 136.0 + float(ring) * 48.0
		var alpha := 0.54 - float(ring) * 0.065
		draw_arc(Vector2(nightmare_focus.x, nightmare_focus.y - 274.0), radius, 0.10, PI - 0.10, 72, Color(CYAN.r, CYAN.g, CYAN.b, alpha), 7.0 - float(ring) * 0.75)
		draw_arc(Vector2(3220.0, 286.0), radius, PI + 0.10, TAU - 0.10, 72, Color(CYAN.r, CYAN.g, CYAN.b, alpha), 7.0 - float(ring) * 0.75)
	draw_rect(Rect2(3206.0, 226.0, 28.0, 142.0), Color(0.10, 0.20, 0.26))
	draw_line(Vector2(3220.0, 210.0), Vector2(3220.0, 384.0), Color(CYAN.r, CYAN.g, CYAN.b, 0.72), 3.0)
	for side in [-1.0, 1.0]:
		var x := 2420.0 if side < 0.0 else 4020.0
		draw_polygon(PackedVector2Array([
			Vector2(x - 88.0, 170.0), Vector2(x + 64.0, 170.0),
			Vector2(x + 94.0, 550.0), Vector2(x - 94.0, 550.0)
		]), PackedColorArray([Color(0.030, 0.055, 0.073)]))
		for rib in range(7):
			var rx := x - 68.0 + float(rib) * 20.0
			draw_line(Vector2(rx, 202.0), Vector2(rx + side * 4.0, 536.0), STEEL_EDGE, 3.0)
		var blink := 0.5 + 0.5 * sin(_clock * 7.0)
		draw_circle(Vector2(x, 228.0), 19.0, Color(ALARM.r, ALARM.g, ALARM.b, 0.12 + blink * 0.10))
		draw_circle(Vector2(x, 228.0), 6.0, Color(ALARM.r, ALARM.g, ALARM.b, 0.70))
	for x in [2650.0, 3780.0]:
		draw_rect(Rect2(x - 100.0, 392.0, 200.0, 138.0), Color(0.023, 0.041, 0.056))
		draw_rect(Rect2(x - 100.0, 392.0, 200.0, 138.0), STEEL_EDGE, false, 3.0)
		for row in range(4):
			for col in range(5):
				draw_rect(Rect2(x - 82.0 + float(col) * 39.0, 410.0 + float(row) * 27.0, 23.0, 8.0), Color(CYAN.r, CYAN.g, CYAN.b, 0.18 + 0.12 * sin(_clock * 3.0 + float(row + col))))


func _draw_courtyard() -> void:
	# A private Oscorp service court, not a cut-out to the city skyline.
	draw_rect(Rect2(WALL_X, 0.0, COURTYARD_END - WALL_X, 560.0), Color(0.006, 0.013, 0.024))
	draw_polygon(PackedVector2Array([
		Vector2(WALL_X, 0), Vector2(COURTYARD_END, 0), Vector2(COURTYARD_END, 250),
		Vector2(WALL_X + 210.0, 226.0)
	]), PackedColorArray([Color(0.016, 0.030, 0.047)]))
	# Tall Oscorp facade, recessed windows and service architecture.
	draw_rect(Rect2(WALL_X + 85.0, 76.0, 2380.0, 410.0), Color(0.018, 0.034, 0.051))
	draw_rect(Rect2(WALL_X + 105.0, 92.0, 2340.0, 380.0), Color(0.032, 0.055, 0.075))
	for bay in range(13):
		var x := WALL_X + 142.0 + float(bay) * 177.0
		draw_rect(Rect2(x, 134.0, 122.0, 205.0), Color(0.008, 0.021, 0.035))
		draw_rect(Rect2(x + 7.0, 141.0, 108.0, 190.0), Color(0.025, 0.065, 0.085))
		draw_line(Vector2(x + 7.0, 236.0), Vector2(x + 115.0, 236.0), Color(0.16, 0.36, 0.43, 0.6), 2.0)
		if bay % 3 == 0:
			draw_rect(Rect2(x + 18.0, 153.0, 88.0, 165.0), Color(0.12, 0.34, 0.41, 0.22))
	# Service dock, ventilation units, pipes and loading lights.
	for i in range(6):
		var x := WALL_X + 240.0 + float(i) * 365.0
		draw_rect(Rect2(x, 395.0, 178.0, 124.0), Color(0.025, 0.044, 0.059))
		draw_rect(Rect2(x + 12.0, 410.0, 154.0, 92.0), Color(0.014, 0.027, 0.040))
		for slat in range(6):
			draw_line(Vector2(x + 18.0, 424.0 + float(slat) * 12.0), Vector2(x + 160.0, 424.0 + float(slat) * 12.0), STEEL_EDGE, 2.0)
		draw_rect(Rect2(x + 66.0, 376.0, 46.0, 8.0), Color(0.9, 0.17, 0.12, 0.50 + 0.18 * sin(_clock * 5.0 + float(i))))
	draw_line(Vector2(WALL_X + 40.0, 88.0), Vector2(COURTYARD_END, 88.0), INK, 22.0)
	draw_line(Vector2(WALL_X + 40.0, 88.0), Vector2(COURTYARD_END, 88.0), STEEL_EDGE, 3.0)
	# Wet yard concrete, puddles, drain grates and painted safety lines.
	draw_rect(Rect2(WALL_X, 540.0, COURTYARD_END - WALL_X, 180.0), Color(0.010, 0.020, 0.031))
	for puddle in range(16):
		var x := WALL_X + 75.0 + float(puddle) * 158.0
		var width := 54.0 + float(puddle % 4) * 20.0
		draw_arc(Vector2(x, 614.0 + float(puddle % 3) * 21.0), width, 0.12, PI - 0.12, 28, Color(0.16, 0.31, 0.39, 0.25), 3.0)
		draw_line(Vector2(x - width * 0.65, 614.0 + float(puddle % 3) * 21.0), Vector2(x + width * 0.65, 614.0 + float(puddle % 3) * 21.0), Color(0.26, 0.45, 0.53, 0.14), 2.0)
	for stripe in range(25):
		var x := WALL_X + 40.0 + float(stripe) * 106.0
		draw_line(Vector2(x, 566.0), Vector2(x + 50.0, 566.0), Color(0.96, 0.61, 0.14, 0.55), 4.0)
	for drain in range(7):
		var x := WALL_X + 185.0 + float(drain) * 350.0
		draw_rect(Rect2(x, 676.0, 116.0, 12.0), Color(0.026, 0.043, 0.054))
		for grate in range(8):
			draw_line(Vector2(x + 6.0 + float(grate) * 14.0, 678.0), Vector2(x + 6.0 + float(grate) * 14.0, 686.0), STEEL_EDGE, 1.5)
	# Drifting rain streaks catch the courtyard floodlights.
	for rain in range(50):
		var rx := WALL_X + fposmod(float(rain) * 131.0 + _clock * (14.0 + float(rain % 4) * 3.0), COURTYARD_END - WALL_X)
		var ry := fposmod(float(rain) * 73.0 + _clock * 190.0, 540.0)
		draw_line(Vector2(rx, ry), Vector2(rx - 5.0, ry + 18.0), Color(0.60, 0.77, 0.84, 0.17), 1.2)


func _draw_world_floor() -> void:
	draw_rect(Rect2(0.0, FLOOR_TOP, WORLD_WIDTH, 160.0), Color(0.012, 0.022, 0.032))
	draw_line(Vector2(0.0, FLOOR_TOP), Vector2(WORLD_WIDTH, FLOOR_TOP), Color(0.40, 0.51, 0.56), 5.0)
	for x in range(0, int(WORLD_WIDTH), 82):
		draw_line(Vector2(float(x), FLOOR_TOP + 8.0), Vector2(float(x + 32), 720.0), Color(0.13, 0.21, 0.25, 0.68), 2.0)
	for y in [610.0, 664.0, 710.0]:
		draw_line(Vector2(0.0, y), Vector2(WORLD_WIDTH, y), Color(0.09, 0.15, 0.18, 0.62), 2.0)


func _draw_blast_doors() -> void:
	for i in range(DOOR_POSITIONS.size()):
		var x: float = DOOR_POSITIONS[i]
		var closed := doors_closed[i]
		draw_rect(Rect2(x - 74.0, 156.0, 148.0, 404.0), Color(0.018, 0.032, 0.044))
		var panel_y := 168.0 if closed else -248.0
		draw_rect(Rect2(x - 63.0, panel_y, 126.0, 380.0), Color(0.065, 0.095, 0.112))
		for rib in range(9):
			var rx := x - 55.0 + float(rib) * 13.5
			draw_line(Vector2(rx, panel_y + 10.0), Vector2(rx, panel_y + 372.0), Color(0.20, 0.29, 0.34), 3.0)
		var light := Color(0.24, 0.92, 0.78) if closed else Color(ALARM.r, ALARM.g, ALARM.b, 0.42 + 0.36 * sin(_clock * 6.0))
		draw_rect(Rect2(x - 66.0, 148.0, 132.0, 8.0), light)
		if closed:
			for web in range(9):
				var t := float(web) / 8.0
				draw_line(Vector2(x - 58.0 + t * 116.0, 198.0), Vector2(x + 58.0 - t * 116.0, 538.0), Color(0.85, 0.93, 1.0, 0.76), 2.2)
			draw_line(Vector2(x - 63.0, 365.0), Vector2(x + 63.0, 365.0), Color(0.79, 0.91, 1.0, 0.62), 4.0)


func _draw_courtyard_wall() -> void:
	if wall_breached:
		draw_polygon(PackedVector2Array([
			Vector2(WALL_X - 18.0, 0.0), Vector2(WALL_X + 20.0, 0.0),
			Vector2(WALL_X + 20.0, 130.0), Vector2(WALL_X - 12.0, 174.0),
			Vector2(WALL_X + 14.0, 238.0), Vector2(WALL_X - 8.0, 296.0),
			Vector2(WALL_X + 19.0, 372.0), Vector2(WALL_X - 18.0, 432.0),
			Vector2(WALL_X + 14.0, 508.0), Vector2(WALL_X - 18.0, 560.0)
		]), PackedColorArray([Color(0.015, 0.027, 0.041)]))
		for i in range(24):
			var x := WALL_X + float((i * 43) % 181) - 90.0
			var y := 180.0 + float((i * 67) % 391)
			draw_line(Vector2(x, y), Vector2(x + float((i * 17) % 61) - 30.0, y + float((i * 23) % 41) - 20.0), Color(0.35, 0.43, 0.46, 0.62), 3.0)
	else:
		draw_rect(Rect2(WALL_X - 24.0, 0.0, 48.0, FLOOR_TOP), Color(0.020, 0.039, 0.057))
		draw_rect(Rect2(WALL_X - 13.0, 0.0, 26.0, FLOOR_TOP), Color(0.060, 0.088, 0.105))
		for i in range(10):
			var y := 20.0 + float(i) * 54.0
			draw_line(Vector2(WALL_X - 14.0, y), Vector2(WALL_X + 13.0, y + 12.0), STEEL_EDGE, 2.0)


func _draw_symbiote_overgrowth() -> void:
	var pulse := 0.5 + 0.5 * sin(_clock * 2.1)
	for side in [-1.0, 1.0]:
		for i in range(8):
			var root := Vector2(nightmare_focus.x + side * (28.0 + float(i % 3) * 18.0), FLOOR_TOP - float(i % 4) * 38.0)
			var reach := 330.0 + float(i % 4) * 150.0
			var height := 120.0 + float(i % 3) * 150.0
			var wave := sin(_clock * (1.5 + float(i % 4) * 0.24) + float(i)) * 34.0
			var tip := root + Vector2(side * reach, -height + wave)
			var curve := PackedVector2Array([root, root + Vector2(side * 75.0, -42.0), tip + Vector2(-side * 72.0, -28.0), tip])
			draw_polyline(curve, INK, 34.0 + float(i % 3) * 8.0)
			draw_polyline(curve, Color(0.05, 0.075, 0.10), 13.0 + float(i % 3) * 2.0)
			draw_polyline(PackedVector2Array([curve[1], curve[2], curve[3]]), Color(0.17, 0.23, 0.29, 0.70 + pulse * 0.15), 2.5)


func _draw_tendril_trap() -> void:
	var p := trap_center
	var pulse := 0.5 + 0.5 * sin(_clock * 2.8)
	for side in [-1.0, 1.0]:
		var root := p + Vector2(side * 230.0, 0.0)
		var points := PackedVector2Array([
			root,
			p + Vector2(side * 135.0, -72.0),
			p + Vector2(side * 92.0, -146.0),
			p + Vector2(side * 88.0, -188.0)
		])
		draw_polyline(points, INK, 31.0)
		draw_polyline(points, Color(0.035, 0.052, 0.071), 23.0)
		draw_polyline(PackedVector2Array([points[1], points[2], points[3]]), Color(0.20, 0.28, 0.34, 0.72), 2.5)
	var roof := PackedVector2Array([
		p + Vector2(-88.0, -194.0),
		p + Vector2(-56.0, -232.0 + pulse * 8.0),
		p + Vector2(18.0, -244.0 - pulse * 6.0),
		p + Vector2(88.0, -194.0)
	])
	draw_polyline(roof, INK, 30.0)
	draw_polyline(roof, Color(0.045, 0.065, 0.085), 21.0)
	for i in range(7):
		var x := p.x - 70.0 + float(i) * 23.0
		draw_line(Vector2(x, p.y - 205.0), Vector2(x + 18.0, p.y - 184.0), Color(0.25, 0.34, 0.40, 0.54), 2.0)


func _draw_dead_symbiote() -> void:
	var p := symbiote_remains_position
	for i in range(13):
		var offset := Vector2(float(i % 5) * 29.0 - 57.0, -float((i * 7) % 36))
		var radius := 11.0 + float((i * 5) % 13)
		draw_circle(p + offset, radius + 3.0, INK)
		draw_circle(p + offset, radius, Color(0.018, 0.022, 0.029))
		draw_line(p + offset + Vector2(-radius * 0.6, -2.0), p + offset + Vector2(radius * 0.7, 3.0), Color(0.11, 0.13, 0.16, 0.62), 2.0)
	for i in range(7):
		var sx := p.x - 125.0 + float(i) * 41.0
		draw_line(Vector2(sx, p.y - 7.0), Vector2(sx + 20.0, p.y - 2.0), Color(0.16, 0.18, 0.20, 0.42), 2.0)
