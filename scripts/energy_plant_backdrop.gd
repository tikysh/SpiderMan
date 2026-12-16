extends Node2D

const ARENA_SIZE := Vector2(2400.0, 720.0)
const INK := Color(0.004, 0.006, 0.012)
const STEEL := Color(0.10, 0.11, 0.13)
const STEEL_LIT := Color(0.28, 0.30, 0.34)
const AMBER := Color(1.0, 0.66, 0.18)
const ARC := Color(0.52, 0.94, 1.0)
const ALARM := Color(1.0, 0.24, 0.16)

var _clock := 0.0
var _arc_seed := 0.0
var _bay_damage: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var _bay_broken: Array[bool] = [false, false, false, false, false, false]
var _bay_flash: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]


func _ready() -> void:
	z_index = -8
	_create_arena_boundary("LeftArenaBoundary", 42.0)
	_create_arena_boundary("RightArenaBoundary", ARENA_SIZE.x - 42.0)
	queue_redraw()


func _create_arena_boundary(boundary_name: String, local_x: float) -> void:
	var boundary := StaticBody2D.new()
	boundary.name = boundary_name
	boundary.position = Vector2(local_x, ARENA_SIZE.y * 0.5)
	boundary.collision_layer = 1
	boundary.collision_mask = 0
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(84.0, 820.0)
	collision.shape = shape
	boundary.add_child(collision)
	add_child(boundary)


func _process(delta: float) -> void:
	_clock += delta
	_arc_seed += delta
	for i in range(_bay_flash.size()):
		_bay_flash[i] = maxf(0.0, _bay_flash[i] - delta)
	queue_redraw()


func damage_near(local_x: float, impact: float = 1.0) -> int:
	var nearest := -1
	var best_distance := 235.0
	for i in range(6):
		if _bay_broken[i]:
			continue
		var center_x := 306.0 + float(i) * 400.0
		var distance := absf(local_x - center_x)
		if distance < best_distance:
			best_distance = distance
			nearest = i
	if nearest < 0:
		return -1
	_bay_damage[nearest] += maxf(0.35, impact)
	_bay_flash[nearest] = 0.46
	if _bay_damage[nearest] >= 1.0:
		_bay_broken[nearest] = true
	queue_redraw()
	return nearest


func get_broken_bay_count() -> int:
	var count := 0
	for broken in _bay_broken:
		if broken:
			count += 1
	return count


func _draw() -> void:
	var pulse := 0.5 + 0.5 * sin(_clock * 2.3)
	draw_rect(Rect2(Vector2.ZERO, ARENA_SIZE), INK)
	# Night sky and the sleeping city far behind the fence line.
	draw_rect(Rect2(0.0, 0.0, ARENA_SIZE.x, 470.0), Color(0.012, 0.020, 0.043))
	draw_rect(Rect2(0.0, 0.0, ARENA_SIZE.x, 190.0), Color(0.020, 0.032, 0.070))
	for tower in range(26):
		var tx := float(tower) * 96.0 - 30.0
		var th := 96.0 + float((tower * 53) % 140)
		draw_rect(Rect2(tx, 470.0 - th, 74.0, th), Color(0.020, 0.035, 0.066))
		for window in range(6):
			if (tower * 7 + window * 5) % 4 == 0:
				draw_rect(Rect2(tx + 10.0 + float(window % 3) * 20.0, 470.0 - th + 18.0 + float(window / 3) * 26.0, 9.0, 12.0), Color(0.86, 0.72, 0.32, 0.5))
	# Perimeter fence and concrete plinth.
	draw_rect(Rect2(0.0, 300.0, ARENA_SIZE.x, 218.0), Color(0.035, 0.043, 0.058))
	for post in range(0, 2401, 64):
		draw_line(Vector2(float(post), 300.0), Vector2(float(post), 518.0), Color(0.16, 0.18, 0.22), 3.0)
	for wire in [318.0, 366.0, 414.0, 462.0]:
		draw_line(Vector2(0.0, wire), Vector2(ARENA_SIZE.x, wire), Color(0.13, 0.15, 0.19), 2.0)
	draw_rect(Rect2(0.0, 500.0, ARENA_SIZE.x, 20.0), Color(0.14, 0.15, 0.18))
	# Substation bays: transformers, cooling fins, insulator stacks and busbars.
	for bay in range(6):
		var bx := 180.0 + float(bay) * 400.0
		draw_rect(Rect2(bx, 330.0, 252.0, 172.0), Color(0.075, 0.085, 0.105))
		draw_rect(Rect2(bx, 330.0, 252.0, 172.0), STEEL, false, 5.0)
		for fin in range(7):
			draw_rect(Rect2(bx + 16.0 + float(fin) * 33.0, 356.0, 20.0, 84.0), Color(0.11, 0.13, 0.16))
			draw_rect(Rect2(bx + 16.0 + float(fin) * 33.0, 356.0, 20.0, 84.0), Color(0.22, 0.26, 0.31, 0.7), false, 2.0)
		for bushing in range(3):
			var ix := bx + 62.0 + float(bushing) * 64.0
			draw_rect(Rect2(ix - 9.0, 262.0, 18.0, 68.0), Color(0.30, 0.28, 0.24))
			for rib in range(4):
				draw_line(Vector2(ix - 12.0, 276.0 + float(rib) * 14.0), Vector2(ix + 12.0, 276.0 + float(rib) * 14.0), Color(0.52, 0.46, 0.36), 4.0)
			draw_circle(Vector2(ix, 258.0), 8.0, Color(0.62, 0.56, 0.42))
			var sparking := fposmod(_arc_seed * 1.7 + float(bay) * 0.61 + float(bushing) * 0.33, 3.4) < 0.22
			if sparking:
				draw_arc(Vector2(ix, 258.0), 16.0, 0.0, TAU, 18, Color(ARC.r, ARC.g, ARC.b, 0.8), 3.0)
				draw_line(Vector2(ix, 250.0), Vector2(ix + sin(_arc_seed * 60.0) * 12.0, 222.0), Color(0.86, 0.99, 1.0, 0.85), 2.5)
		var beacon_on := 0.35 + 0.65 * absf(sin(_clock * 2.0 + float(bay) * 0.8))
		draw_circle(Vector2(bx + 126.0, 352.0), 13.0, Color(ALARM.r, ALARM.g, ALARM.b, 0.16 * beacon_on))
		draw_circle(Vector2(bx + 126.0, 352.0), 6.0, Color(ALARM.r, ALARM.g, ALARM.b, 0.6 + beacon_on * 0.4))
		draw_rect(Rect2(bx, 372.0, 252.0, 118.0), Color(0.05, 0.06, 0.075, 0.9))
		draw_string(ThemeDB.fallback_font, Vector2(bx + 12.0, 398.0), "SUBSTATION 9  /  BAY %02d" % (bay + 1), HORIZONTAL_ALIGNMENT_LEFT, 230.0, 13, Color(0.62, 0.72, 0.80, 0.85))
	# Overhead transmission lines with sagging cables and pylons.
	for pylon in range(5):
		var px := 320.0 + float(pylon) * 460.0
		draw_line(Vector2(px, 86.0), Vector2(px - 34.0, 306.0), STEEL_LIT, 5.0)
		draw_line(Vector2(px, 86.0), Vector2(px + 34.0, 306.0), STEEL_LIT, 5.0)
		draw_line(Vector2(px - 34.0, 306.0), Vector2(px + 34.0, 306.0), STEEL_LIT, 4.0)
		draw_line(Vector2(px - 22.0, 196.0), Vector2(px + 22.0, 196.0), STEEL_LIT, 4.0)
		draw_line(Vector2(px, 86.0), Vector2(px, 306.0), STEEL_LIT, 3.0)
		for arm in [-22.0, 0.0, 22.0]:
			draw_circle(Vector2(px + float(arm), 196.0), 5.0, Color(0.44, 0.40, 0.32))
			if pylon < 4:
				var next_x := px + 460.0
				var sag := 34.0 + float(pylon % 2) * 10.0
				var points := PackedVector2Array()
				for step in range(11):
					var t := float(step) / 10.0
					points.append(Vector2(lerpf(px + float(arm), next_x + float(arm), t), 196.0 + sin(t * PI) * sag))
				draw_polyline(points, Color(0.16, 0.19, 0.24), 2.5)
	# Live copper busbars glowing with charge.
	for bar in range(5):
		var bar_x := 430.0 + float(bar) * 388.0
		draw_line(Vector2(bar_x, 300.0), Vector2(bar_x, 330.0), Color(0.72, 0.42, 0.16), 5.0)
		draw_circle(Vector2(bar_x, 330.0), 5.0, Color(AMBER.r, AMBER.g, AMBER.b, 0.5 + pulse * 0.4))
	# Ground: wet asphalt, hazard markings, cable trenches and reflections.
	draw_rect(Rect2(0.0, 518.0, ARENA_SIZE.x, 202.0), Color(0.055, 0.065, 0.080))
	draw_rect(Rect2(0.0, 518.0, ARENA_SIZE.x, 12.0), Color(0.16, 0.18, 0.21))
	draw_line(Vector2(0.0, 532.0), Vector2(ARENA_SIZE.x, 532.0), Color(0.48, 0.52, 0.57), 3.0)
	for trench in range(0, 2401, 150):
		draw_line(Vector2(float(trench), 552.0), Vector2(float(trench + 86), 720.0), Color(0.032, 0.040, 0.050), 3.0)
	for y in [600.0, 672.0]:
		draw_line(Vector2(0.0, y), Vector2(ARENA_SIZE.x, y), Color(0.10, 0.12, 0.15), 2.0)
	for stripe in range(24):
		var sx := float(stripe) * 102.0 - 10.0
		draw_polygon(PackedVector2Array([Vector2(sx, 518.0), Vector2(sx + 44.0, 518.0), Vector2(sx + 30.0, 534.0), Vector2(sx - 14.0, 534.0)]), PackedColorArray([Color(0.96, 0.70, 0.14, 0.82)]))
		draw_line(Vector2(sx + 6.0, 520.0), Vector2(sx + 26.0, 532.0), INK, 3.0)
	for reflection in range(46):
		var rx := fposmod(float(reflection) * 73.0 + _clock * (6.0 + float(reflection % 4) * 2.0), ARENA_SIZE.x)
		var ry := 548.0 + float(reflection % 6) * 24.0
		var length := 24.0 + float(reflection % 5) * 13.0
		draw_line(Vector2(rx, ry), Vector2(rx + length, ry + sin(_clock * 1.7 + float(reflection)) * 1.3), Color(0.30, 0.66, 0.80, 0.14), 2.0)
	# Voltage arcs crawl along the busbars while the grid is overloaded.
	var overload := 0.4 if fposmod(_arc_seed, 6.0) < 3.0 else 0.85
	for arc in range(4):
		var ax := fposmod(float(arc) * 611.0 + _arc_seed * 180.0, ARENA_SIZE.x)
		var ay := 300.0 + float((arc * 37) % 40)
		draw_arc(Vector2(ax, ay), 26.0 + float(arc % 2) * 14.0, 0.0, TAU, 18, Color(ARC.r, ARC.g, ARC.b, 0.18 * overload), 3.0)
		draw_polyline(PackedVector2Array([
			Vector2(ax - 18.0, ay + 12.0), Vector2(ax - 4.0, ay - 8.0),
			Vector2(ax + 6.0, ay + 6.0), Vector2(ax + 20.0, ay - 12.0)
		]), Color(0.82, 0.99, 1.0, 0.55 * overload), 2.0)
	# Station sign above the arena.
	draw_rect(Rect2(902.0, 26.0, 596.0, 52.0), Color(0.012, 0.018, 0.030, 0.90))
	draw_rect(Rect2(902.0, 26.0, 596.0, 52.0), Color(0.92, 0.62, 0.18, 0.66), false, 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(930.0, 60.0), "NYC POWER GRID  /  SUBSTATION 9", HORIZONTAL_ALIGNMENT_LEFT, 540.0, 19, Color(0.95, 0.83, 0.55))
	for i in range(6):
		var center_x := 306.0 + float(i) * 400.0
		if _bay_broken[i]:
			draw_rect(Rect2(center_x - 30.0, 282.0, 60.0, 208.0), Color(0.008, 0.014, 0.022, 0.82), true)
			draw_line(Vector2(center_x - 40.0, 302.0), Vector2(center_x - 8.0, 354.0), INK, 11.0)
			draw_line(Vector2(center_x - 8.0, 354.0), Vector2(center_x + 38.0, 322.0), STEEL_LIT, 8.0)
			draw_line(Vector2(center_x + 38.0, 322.0), Vector2(center_x + 20.0, 390.0), INK, 10.0)
			draw_polyline(PackedVector2Array([Vector2(center_x - 18.0, 250.0), Vector2(center_x + 8.0, 222.0), Vector2(center_x - 4.0, 206.0), Vector2(center_x + 24.0, 184.0)]), Color(0.60, 0.96, 1.0, 0.86), 3.0)
			draw_circle(Vector2(center_x + 6.0, 354.0), 11.0 + _bay_flash[i] * 15.0, Color(1.0, 0.34, 0.14, 0.22 + _bay_flash[i] * 0.42))
		elif _bay_flash[i] > 0.0:
			draw_circle(Vector2(center_x, 354.0), 14.0 + _bay_flash[i] * 14.0, Color(1.0, 0.75, 0.25, _bay_flash[i] * 0.40))
