extends Node2D

const ARENA_SIZE := Vector2(2400.0, 720.0)
const INK := Color(0.002, 0.006, 0.014)
const STEEL := Color(0.095, 0.15, 0.20)
const STEEL_LIT := Color(0.23, 0.38, 0.47)
const CYAN := Color(0.24, 0.86, 0.98)
const AMBER := Color(1.0, 0.48, 0.17)

var _clock := 0.0
var _coil_damage: Array[float] = [0.0, 0.0, 0.0]
var _coil_broken: Array[bool] = [false, false, false]
var _coil_flash: Array[float] = [0.0, 0.0, 0.0]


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
	for i in range(_coil_flash.size()):
		_coil_flash[i] = maxf(0.0, _coil_flash[i] - delta)
	queue_redraw()


func damage_near(local_x: float, impact: float = 1.0) -> int:
	var anchors := [650.0, 1200.0, 1750.0]
	var nearest := -1
	var best_distance := 270.0
	for i in range(anchors.size()):
		if _coil_broken[i]:
			continue
		var distance := absf(local_x - float(anchors[i]))
		if distance < best_distance:
			best_distance = distance
			nearest = i
	if nearest < 0:
		return -1
	_coil_damage[nearest] += maxf(0.35, impact)
	_coil_flash[nearest] = 0.48
	if _coil_damage[nearest] >= 1.0:
		_coil_broken[nearest] = true
	queue_redraw()
	return nearest


func get_broken_coil_count() -> int:
	var count := 0
	for broken in _coil_broken:
		if broken:
			count += 1
	return count


func _draw() -> void:
	var pulse := 0.5 + 0.5 * sin(_clock * 2.0)
	draw_rect(Rect2(Vector2.ZERO, ARENA_SIZE), INK)
	draw_rect(Rect2(0.0, 0.0, ARENA_SIZE.x, 560.0), Color(0.008, 0.021, 0.039))

	# Deep chamber ribs, distant service galleries and upper pipework.
	for bay in range(18):
		var x := float(bay) * 138.0 - 20.0
		var width := 112.0 + float((bay * 17) % 28)
		var top := 122.0 + float((bay * 31) % 52)
		var height := 322.0 - float((bay * 13) % 44)
		draw_rect(Rect2(x, top, width, height), Color(0.014, 0.036, 0.060))
		draw_rect(Rect2(x + 6.0, top + 8.0, width - 12.0, height - 16.0), Color(0.028, 0.079, 0.105, 0.66))
		draw_rect(Rect2(x + 6.0, top + 8.0, width - 12.0, height - 16.0), Color(0.16, 0.38, 0.48, 0.34), false, 2.0)
		for rib in range(4):
			var rx := x + 17.0 + float(rib) * (width - 34.0) / 3.0
			draw_line(Vector2(rx, top + 13.0), Vector2(rx, top + height - 13.0), Color(0.11, 0.25, 0.34, 0.40), 2.0)
		for row in range(3):
			var wy := top + 48.0 + float(row) * 82.0
			draw_line(Vector2(x + 12.0, wy), Vector2(x + width - 12.0, wy), Color(0.21, 0.47, 0.57, 0.18), 1.5)

	# Ceiling bridge with structural trusses.
	draw_rect(Rect2(0.0, 0.0, ARENA_SIZE.x, 92.0), Color(0.025, 0.053, 0.076))
	draw_rect(Rect2(0.0, 88.0, ARENA_SIZE.x, 12.0), STEEL_LIT)
	for x in range(0, 2401, 120):
		var sx := float(x)
		draw_rect(Rect2(sx, 18.0, 13.0, 74.0), Color(0.055, 0.11, 0.15))
		draw_line(Vector2(sx, 18.0), Vector2(sx + 82.0, 88.0), Color(0.17, 0.30, 0.38, 0.72), 3.0)
		draw_line(Vector2(sx + 82.0, 18.0), Vector2(sx, 88.0), Color(0.17, 0.30, 0.38, 0.42), 2.0)
	for lamp_x in [210.0, 600.0, 990.0, 1380.0, 1770.0, 2160.0]:
		var lamp_pulse := 0.82 + 0.18 * sin(_clock * 3.0 + lamp_x)
		draw_polygon(PackedVector2Array([
			Vector2(lamp_x - 12.0, 103.0), Vector2(lamp_x + 12.0, 103.0),
			Vector2(lamp_x + 124.0, 530.0), Vector2(lamp_x - 124.0, 530.0)
		]), PackedColorArray([Color(0.14, 0.64, 0.79, 0.035 * lamp_pulse)]))
		draw_rect(Rect2(lamp_x - 32.0, 84.0, 64.0, 14.0), Color(0.16, 0.28, 0.36))
		draw_rect(Rect2(lamp_x - 21.0, 88.0, 42.0, 5.0), Color(0.66, 0.94, 1.0, lamp_pulse))

	# Large segmented resonance chamber dominates the middle distance.
	draw_rect(Rect2(390.0, 124.0, 1620.0, 392.0), Color(0.011, 0.029, 0.049))
	draw_rect(Rect2(410.0, 145.0, 1580.0, 348.0), Color(0.023, 0.071, 0.095, 0.92))
	draw_rect(Rect2(410.0, 145.0, 1580.0, 348.0), Color(0.27, 0.46, 0.56), false, 7.0)
	for pane in range(13):
		var px := 430.0 + float(pane) * 128.0
		draw_rect(Rect2(px, 160.0, 6.0, 318.0), Color(0.35, 0.58, 0.66, 0.46))
		draw_line(Vector2(px + 14.0, 173.0), Vector2(px + 14.0, 465.0), Color(0.12, 0.30, 0.40, 0.36), 2.0)
		for shelf in range(4):
			var sy := 194.0 + float(shelf) * 75.0
			draw_line(Vector2(px + 24.0, sy), Vector2(px + 108.0, sy), Color(0.15, 0.39, 0.49, 0.32), 2.0)

	# Resonance rings and radial supports repeat along the whole stage length.
	for chamber_x in [650.0, 1200.0, 1750.0]:
		var local_pulse := 0.5 + 0.5 * sin(_clock * 2.2 + chamber_x * 0.004)
		for ring in range(5):
			var radius := 82.0 + float(ring) * 26.0 + sin(_clock * 1.7 + float(ring)) * 2.5
			draw_arc(Vector2(chamber_x, 314.0), radius, 0.0, TAU, 76, Color(0.20, 0.79, 0.93, 0.28 - float(ring) * 0.035), 3.0)
		for spoke in range(16):
			var angle := TAU * float(spoke) / 16.0 + _clock * 0.035
			var inner := Vector2(chamber_x, 314.0) + Vector2(cos(angle), sin(angle)) * 62.0
			var outer := Vector2(chamber_x, 314.0) + Vector2(cos(angle), sin(angle)) * 156.0
			draw_line(inner, outer, Color(0.28, 0.62, 0.73, 0.36), 3.0)
		draw_circle(Vector2(chamber_x, 314.0), 40.0 + local_pulse * 7.0, Color(0.16, 0.82, 0.96, 0.12))
		draw_circle(Vector2(chamber_x, 314.0), 23.0, Color(0.012, 0.064, 0.090))
		draw_circle(Vector2(chamber_x, 314.0), 12.0, Color(0.55, 0.96, 1.0, 0.9))

	for i in range(3):
		if _coil_broken[i]:
			var coil_x: float = [650.0, 1200.0, 1750.0][i]
			draw_circle(Vector2(coil_x, 314.0), 54.0, Color(0.004, 0.012, 0.022, 0.92))
			draw_arc(Vector2(coil_x, 314.0), 100.0, 0.25, 2.5, 34, Color(0.28, 0.54, 0.64, 0.72), 5.0)
			draw_arc(Vector2(coil_x, 314.0), 142.0, 3.2, 5.5, 34, Color(0.16, 0.38, 0.50, 0.58), 4.0)
			draw_line(Vector2(coil_x - 72.0, 254.0), Vector2(coil_x - 18.0, 292.0), INK, 10.0)
			draw_line(Vector2(coil_x - 18.0, 292.0), Vector2(coil_x + 28.0, 266.0), Color(0.28, 0.76, 0.88, 0.88), 4.0)
			draw_line(Vector2(coil_x + 32.0, 352.0), Vector2(coil_x + 78.0, 390.0), INK, 9.0)
		elif _coil_flash[i] > 0.0:
			var coil_x: float = [650.0, 1200.0, 1750.0][i]
			draw_circle(Vector2(coil_x, 314.0), 44.0 + _coil_flash[i] * 38.0, Color(0.40, 0.94, 1.0, _coil_flash[i] * 0.24))

	# Control decks, industrial arms and numbered containment stations.
	for station in range(8):
		var sx := 160.0 + float(station) * 300.0
		draw_rect(Rect2(sx, 396.0, 152.0, 132.0), Color(0.028, 0.059, 0.078))
		draw_rect(Rect2(sx + 10.0, 408.0, 132.0, 53.0), Color(0.006, 0.025, 0.039))
		draw_rect(Rect2(sx + 10.0, 408.0, 132.0, 53.0), Color(0.19, 0.36, 0.44, 0.5), false, 2.0)
		for light in range(7):
			var lx := sx + 20.0 + float(light) * 18.0
			draw_circle(Vector2(lx, 428.0), 3.5, Color(0.21, 0.83, 0.96, 0.4 + pulse * 0.28))
		for meter in range(3):
			draw_line(Vector2(sx + 22.0, 478.0 + float(meter) * 12.0), Vector2(sx + 128.0, 478.0 + float(meter) * 12.0), Color(0.24, 0.47, 0.55, 0.56), 2.0)

	# Floor and wet metal reflections, with safety lanes and cable trenches.
	draw_rect(Rect2(0.0, 558.0, ARENA_SIZE.x, 162.0), Color(0.080, 0.105, 0.126))
	draw_rect(Rect2(0.0, 558.0, ARENA_SIZE.x, 13.0), Color(0.19, 0.29, 0.36))
	draw_line(Vector2(0.0, 568.0), Vector2(ARENA_SIZE.x, 568.0), Color(0.56, 0.67, 0.72), 4.0)
	draw_line(Vector2(0.0, 578.0), Vector2(ARENA_SIZE.x, 578.0), INK, 4.0)
	for x in range(0, 2401, 96):
		draw_line(Vector2(float(x), 588.0), Vector2(float(x + 58), 720.0), Color(0.035, 0.057, 0.075), 2.0)
	for y in [620.0, 684.0]:
		draw_line(Vector2(0.0, y), Vector2(ARENA_SIZE.x, y), Color(0.12, 0.17, 0.20), 2.0)
	for stripe in range(24):
		var sx := float(stripe) * 104.0 - 12.0
		draw_polygon(PackedVector2Array([Vector2(sx, 558.0), Vector2(sx + 21.0, 558.0), Vector2(sx + 10.0, 571.0), Vector2(sx - 11.0, 571.0)]), PackedColorArray([AMBER]))
	for reflection in range(48):
		var rx := fposmod(float(reflection) * 71.0 + _clock * (7.0 + float(reflection % 4) * 2.0), ARENA_SIZE.x)
		var ry := 590.0 + float(reflection % 6) * 20.0
		var length := 26.0 + float(reflection % 5) * 12.0
		draw_line(Vector2(rx, ry), Vector2(rx + length, ry + sin(_clock * 1.6 + float(reflection)) * 1.4), Color(0.20, 0.64, 0.79, 0.17), 2.0)

	# Pulsing overhead conduits, dust and subtle comic-print grain.
	for pipe in range(5):
		var py := 112.0 + float(pipe) * 17.0
		draw_line(Vector2(0.0, py), Vector2(ARENA_SIZE.x, py), Color(0.042, 0.102, 0.135), 9.0)
		draw_line(Vector2(0.0, py - 2.0), Vector2(ARENA_SIZE.x, py - 2.0), Color(0.17, 0.38, 0.46, 0.64), 2.0)
	for dust in range(88):
		var dx := fposmod(float(dust) * 57.0 + _clock * (5.0 + float(dust % 5)), ARENA_SIZE.x)
		var dy := fposmod(float(dust) * 83.0 + _clock * 2.4, 540.0)
		draw_circle(Vector2(dx, dy), 1.0 + float(dust % 3) * 0.35, Color(0.65, 0.88, 0.96, 0.12))
	for grain in range(150):
		var gx := fposmod(float(grain) * 47.0, ARENA_SIZE.x)
		var gy := fposmod(float(grain) * 71.0, 520.0)
		draw_circle(Vector2(gx, gy), 1.0, Color(0.65, 0.82, 0.90, 0.035))

	# The chamber designation remains readable during the fight.
	draw_rect(Rect2(932.0, 31.0, 536.0, 52.0), Color(0.004, 0.019, 0.034, 0.86))
	draw_rect(Rect2(932.0, 31.0, 536.0, 52.0), Color(0.20, 0.68, 0.82, 0.62), false, 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(1045.0, 66.0), "OSCORP  /  ECHO CONTAINMENT CHAMBER", HORIZONTAL_ALIGNMENT_LEFT, 400.0, 18, Color(0.72, 0.91, 0.97))
