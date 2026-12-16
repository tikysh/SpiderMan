extends Node2D

const ARENA_SIZE := Vector2(2400.0, 720.0)

var _clock := 0.0
var _setpiece_damage: Array[float] = [0.0, 0.0, 0.0]
var _setpiece_broken: Array[bool] = [false, false, false]
var _setpiece_flash: Array[float] = [0.0, 0.0, 0.0]

const INK := Color(0.002, 0.006, 0.016)
const STEEL := Color(0.16, 0.22, 0.30)
const STEEL_LIT := Color(0.30, 0.42, 0.53)
const TEAL := Color(0.20, 0.76, 0.82)
const AMBER := Color(1.0, 0.48, 0.18)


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
	for i in range(_setpiece_flash.size()):
		_setpiece_flash[i] = maxf(0.0, _setpiece_flash[i] - delta)
	queue_redraw()


func damage_near(local_x: float, impact: float = 1.0) -> int:
	var anchors := [223.0, 1925.0, 2175.0]
	var nearest := -1
	var best_distance := 270.0
	for i in range(anchors.size()):
		if _setpiece_broken[i]:
			continue
		var distance := absf(local_x - float(anchors[i]))
		if distance < best_distance:
			best_distance = distance
			nearest = i
	if nearest < 0:
		return -1
	_setpiece_damage[nearest] += maxf(0.35, impact)
	_setpiece_flash[nearest] = 0.48
	if _setpiece_damage[nearest] >= 1.0:
		_setpiece_broken[nearest] = true
	queue_redraw()
	return nearest


func get_broken_setpiece_count() -> int:
	var count := 0
	for broken in _setpiece_broken:
		if broken:
			count += 1
	return count


func _draw() -> void:
	# Fixed world-space set: the camera pans through the dock, never moves it.
	draw_rect(Rect2(Vector2.ZERO, ARENA_SIZE), INK)
	draw_rect(Rect2(0.0, 0.0, ARENA_SIZE.x, 220.0), Color(0.012, 0.025, 0.055))
	draw_rect(Rect2(0.0, 220.0, ARENA_SIZE.x, 220.0), Color(0.018, 0.033, 0.061))
	draw_rect(Rect2(0.0, 440.0, ARENA_SIZE.x, 126.0), Color(0.035, 0.046, 0.065))

	# Harbor skyline and shipyard silhouettes.
	for i in range(19):
		var x := float(i) * 132.0 - 20.0
		var width := 78.0 + float((i * 17) % 38)
		var height := 108.0 + float((i * 53) % 128)
		draw_rect(Rect2(x, 355.0 - height, width, height), Color(0.018, 0.033, 0.06))
		draw_rect(Rect2(x, 355.0 - height, width, height), INK, false, 3.0)
		for row in range(4):
			for col in range(2):
				var window := Rect2(x + 13.0 + float(col) * 31.0, 371.0 - height + float(row) * 25.0, 9.0, 13.0)
				draw_rect(window, Color(0.76, 0.70, 0.51, 0.15 + float((row + col + i) % 3) * 0.08))

	draw_line(Vector2(0.0, 382.0), Vector2(ARENA_SIZE.x, 382.0), Color(0.15, 0.25, 0.35), 4.0)
	for wave in range(20):
		var x := float(wave) * 126.0 + sin(_clock * 0.8 + float(wave)) * 14.0
		draw_line(Vector2(x, 398.0), Vector2(x + 76.0, 398.0), Color(0.20, 0.42, 0.53, 0.28), 2.0)

	# Wide industrial warehouse across the back plane.
	draw_rect(Rect2(390.0, 158.0, 1620.0, 344.0), Color(0.045, 0.073, 0.105))
	draw_rect(Rect2(390.0, 158.0, 1620.0, 344.0), INK, false, 8.0)
	draw_rect(Rect2(410.0, 177.0, 1580.0, 17.0), STEEL, true)
	draw_rect(Rect2(410.0, 478.0, 1580.0, 17.0), STEEL, true)
	draw_rect(Rect2(452.0, 208.0, 1496.0, 8.0), Color(0.13, 0.27, 0.35), true)
	for col in range(20):
		var wx := 455.0 + float(col) * 74.0
		draw_rect(Rect2(wx, 238.0, 50.0, 173.0), Color(0.025, 0.051, 0.079))
		draw_rect(Rect2(wx + 4.0, 243.0, 42.0, 164.0), Color(0.10, 0.22, 0.30, 0.48))
		draw_line(Vector2(wx + 4.0, 325.0), Vector2(wx + 46.0, 325.0), Color(0.37, 0.63, 0.68, 0.42), 2.0)
	for pillar_x in [430.0, 820.0, 1210.0, 1600.0, 1970.0]:
		draw_rect(Rect2(pillar_x, 220.0, 13.0, 272.0), Color(0.18, 0.25, 0.33))
		draw_circle(Vector2(pillar_x + 6.5, 226.0), 8.0, Color(0.92, 0.59, 0.29, 0.8 + 0.15 * sin(_clock * 2.0 + pillar_x)))

	draw_rect(Rect2(955.0, 115.0, 490.0, 42.0), Color(0.018, 0.034, 0.057))
	draw_rect(Rect2(955.0, 115.0, 490.0, 42.0), STEEL_LIT, false, 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(1085.0, 145.0), "RED HOOK  /  PIER 41", HORIZONTAL_ALIGNMENT_LEFT, 400.0, 24, Color(0.77, 0.88, 0.93))

	# Cranes frame the view but leave the centre unobstructed.
	_draw_crane(150.0, 0.92)
	_draw_crane(2070.0, -0.92)

	_draw_container(Rect2(28.0, 390.0, 390.0, 176.0), Color(0.065, 0.12, 0.18), "PIER 41", TEAL)
	_draw_container(Rect2(1980.0, 382.0, 390.0, 184.0), Color(0.16, 0.055, 0.075), "OSCORP CARGO", AMBER)
	_draw_container(Rect2(1810.0, 468.0, 230.0, 98.0), Color(0.085, 0.10, 0.14), "HARBOR", Color(0.75, 0.82, 0.9))

	# Searchlights cross the open concrete combat lane.
	for lamp in [Vector2(520.0, 142.0), Vector2(1860.0, 138.0)]:
		var pulse := 0.86 + 0.14 * sin(_clock * 2.1 + lamp.x)
		draw_polygon(PackedVector2Array([
			lamp + Vector2(-9.0, 6.0),
			lamp + Vector2(9.0, 6.0),
			lamp + Vector2(255.0, 408.0),
			lamp + Vector2(-220.0, 408.0)
		]), PackedColorArray([Color(0.80, 0.86, 0.95, 0.035 * pulse)]))
		draw_circle(lamp, 14.0, Color(1.0, 0.70, 0.39, 0.2))
		draw_circle(lamp, 6.0, Color(1.0, 0.84, 0.62, pulse))

	# Wide open deck and wet reflections.
	draw_rect(Rect2(0.0, 566.0, ARENA_SIZE.x, 154.0), Color(0.10, 0.125, 0.16))
	draw_line(Vector2(0.0, 566.0), Vector2(ARENA_SIZE.x, 566.0), Color(0.55, 0.62, 0.68), 5.0)
	draw_line(Vector2(0.0, 575.0), Vector2(ARENA_SIZE.x, 575.0), INK, 4.0)
	for x in range(0, 2400, 120):
		draw_line(Vector2(float(x), 612.0), Vector2(float(x + 55), 612.0), Color(0.39, 0.46, 0.52, 0.55), 3.0)
		draw_line(Vector2(float(x), 694.0), Vector2(float(x + 55), 694.0), Color(0.39, 0.46, 0.52, 0.32), 2.0)
	for x in [450.0, 1910.0]:
		draw_rect(Rect2(x, 548.0, 140.0, 18.0), AMBER)
		for stripe in range(5):
			var stripe_x: float = x + float(stripe) * 30.0
			draw_line(Vector2(stripe_x, 548.0), Vector2(stripe_x + 18.0, 566.0), INK, 5.0)
	for puddle in range(32):
		var px := fposmod(float(puddle) * 77.0 + _clock * (22.0 + float(puddle % 3) * 7.0), ARENA_SIZE.x)
		var py := 590.0 + float(puddle % 5) * 25.0
		var length := 26.0 + float(puddle % 4) * 17.0
		draw_line(Vector2(px, py), Vector2(px + length, py + sin(_clock * 1.8 + float(puddle)) * 1.6), Color(0.23, 0.50, 0.64, 0.24), 2.0)

	# Rain and comic-print texture.
	for row in range(14):
		for col in range(28):
			var alpha := 0.025 + float((row + col) % 3) * 0.012
			draw_circle(Vector2(830.0 + float(col) * 18.0, 18.0 + float(row) * 18.0), 1.5, Color(0.70, 0.82, 0.95, alpha))
	for rain in range(56):
		var rx := fposmod(float(rain) * 43.0 + _clock * 286.0, ARENA_SIZE.x)
		var ry := fposmod(float(rain) * 61.0 + _clock * 360.0, ARENA_SIZE.y)
		draw_line(Vector2(rx, ry), Vector2(rx - 8.0, ry + 23.0), Color(0.64, 0.77, 0.92, 0.16), 1.2)
	draw_rect(Rect2(10.0, 10.0, ARENA_SIZE.x - 20.0, ARENA_SIZE.y - 20.0), Color(0.0, 0.0, 0.0, 0.0), false, 7.0)
	draw_line(Vector2(0.0, 118.0), Vector2(ARENA_SIZE.x, 118.0), Color(0.20, 0.31, 0.42, 0.28), 2.0)
	for i in range(3):
		var center_x: float = [223.0, 1925.0, 2175.0][i]
		if _setpiece_broken[i]:
			draw_polygon(PackedVector2Array([Vector2(center_x - 128.0, 558.0), Vector2(center_x - 66.0, 470.0), Vector2(center_x + 12.0, 520.0), Vector2(center_x + 112.0, 446.0), Vector2(center_x + 132.0, 566.0)]), PackedColorArray([Color(0.025, 0.042, 0.064, 0.96)]))
			draw_polyline(PackedVector2Array([Vector2(center_x - 128.0, 558.0), Vector2(center_x - 66.0, 470.0), Vector2(center_x + 12.0, 520.0), Vector2(center_x + 112.0, 446.0), Vector2(center_x + 132.0, 566.0)]), INK, 7.0)
			draw_line(Vector2(center_x - 70.0, 492.0), Vector2(center_x + 48.0, 540.0), STEEL_LIT, 5.0)
			draw_line(Vector2(center_x + 14.0, 500.0), Vector2(center_x + 64.0, 438.0), AMBER, 3.0)
			draw_circle(Vector2(center_x + 62.0, 450.0), 15.0 + _setpiece_flash[i] * 12.0, Color(1.0, 0.38, 0.16, 0.18 + _setpiece_flash[i] * 0.42))
		elif _setpiece_flash[i] > 0.0:
			draw_circle(Vector2(center_x, 496.0), 14.0 + _setpiece_flash[i] * 12.0, Color(0.45, 0.88, 1.0, _setpiece_flash[i] * 0.30))


func _draw_crane(base_x: float, lean: float) -> void:
	var mast_top := Vector2(base_x + 75.0 * lean, 42.0)
	var mast_bottom := Vector2(base_x, 390.0)
	var crane_leg := PackedVector2Array([
		mast_bottom + Vector2(-24.0, 0.0),
		mast_bottom + Vector2(4.0, 0.0),
		mast_top + Vector2(16.0, 0.0),
		mast_top + Vector2(-8.0, 0.0)
	])
	draw_polygon(crane_leg, PackedColorArray([Color(0.07, 0.11, 0.16)]))
	draw_polyline(PackedVector2Array([
		mast_bottom + Vector2(-24.0, 0.0),
		mast_top + Vector2(-8.0, 0.0),
		mast_top + Vector2(16.0, 0.0),
		mast_bottom + Vector2(4.0, 0.0)
	]), INK, 7.0)
	var boom_end := Vector2(base_x + 420.0 * lean, 66.0)
	draw_line(mast_top + Vector2(0.0, 4.0), boom_end, STEEL_LIT, 13.0)
	draw_line(mast_top + Vector2(0.0, 4.0), boom_end, INK, 4.0)
	draw_line(boom_end, boom_end + Vector2(0.0, 178.0), Color(0.11, 0.16, 0.23), 5.0)
	draw_line(boom_end + Vector2(-12.0, 178.0), boom_end + Vector2(12.0, 178.0), AMBER, 6.0)
	for brace in range(4):
		var bx := base_x + float(brace) * 66.0 * lean
		draw_line(Vector2(bx, 86.0), Vector2(base_x + float(brace) * 72.0 * lean, 300.0), Color(0.14, 0.20, 0.28), 3.0)
	draw_circle(mast_top, 11.0, AMBER)
	draw_circle(mast_top, 4.0, Color(1.0, 0.94, 0.78))


func _draw_container(rect: Rect2, fill: Color, stencil: String, accent: Color) -> void:
	draw_rect(rect, fill)
	draw_rect(rect, INK, false, 7.0)
	draw_line(Vector2(rect.position.x + 7.0, rect.position.y + 13.0), Vector2(rect.end.x - 7.0, rect.position.y + 13.0), accent.darkened(0.24), 2.0)
	draw_line(Vector2(rect.position.x + 7.0, rect.end.y - 12.0), Vector2(rect.end.x - 7.0, rect.end.y - 12.0), INK, 3.0)
	for rib in range(1, 10):
		var x := rect.position.x + float(rib) * rect.size.x / 10.0
		draw_line(Vector2(x, rect.position.y + 9.0), Vector2(x - 3.0, rect.end.y - 9.0), Color(0.29, 0.36, 0.45, 0.34), 2.0)
	draw_rect(Rect2(rect.position.x + 22.0, rect.position.y + 33.0, 4.0, rect.size.y - 54.0), accent.darkened(0.12))
	draw_string(ThemeDB.fallback_font, Vector2(rect.position.x + 42.0, rect.position.y + 77.0), stencil, HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 60.0, 18, accent.darkened(0.08))
