extends Node2D

const INK := Color(0.008, 0.014, 0.021)
const STRUCTURE_X: Array[float] = [620.0, 1180.0, 1770.0]
const STRUCTURE_HP := [2, 2, 3]

var _broken: Array[bool] = [false, false, false]
var _impact_flash: Array[float] = [0.0, 0.0, 0.0]
var _dust_time := 0.0
var _dust_seed := 0.0

func _ready() -> void:
	z_index = -8
	_dust_seed = randf() * 100.0
	for side_x in [20.0, 2480.0]:
		var boundary := StaticBody2D.new()
		boundary.name = "ArenaBoundary_%d" % int(side_x)
		boundary.position = Vector2(side_x, 350.0)
		boundary.collision_layer = 1
		boundary.collision_mask = 0
		var boundary_shape := RectangleShape2D.new()
		boundary_shape.size = Vector2(40.0, 700.0)
		var boundary_collision := CollisionShape2D.new()
		boundary_collision.shape = boundary_shape
		boundary.add_child(boundary_collision)
		add_child(boundary)
	for index in range(STRUCTURE_X.size()):
		var barrier := StaticBody2D.new()
		barrier.name = "BreakableSupport_%d" % index
		barrier.collision_layer = 0
		barrier.collision_mask = 0
		barrier.position = Vector2(STRUCTURE_X[index], 578.0)
		var shape := RectangleShape2D.new()
		shape.size = Vector2(42.0, 118.0)
		var collision := CollisionShape2D.new()
		collision.name = "CollisionShape2D"
		collision.position = Vector2(0.0, -59.0)
		collision.shape = shape
		barrier.add_child(collision)
		add_child(barrier)

func _process(delta: float) -> void:
	_dust_time += delta
	for i in range(_impact_flash.size()):
		_impact_flash[i] = maxf(0.0, _impact_flash[i] - delta)
	queue_redraw()

func damage_near(world_x: float) -> int:
	var local_x := world_x - global_position.x
	var nearest := -1
	var nearest_distance := 185.0
	for i in range(STRUCTURE_X.size()):
		if _broken[i]:
			continue
		var distance := absf(local_x - STRUCTURE_X[i])
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = i
	if nearest < 0:
		return -1
	_impact_flash[nearest] = 0.35
	_broken[nearest] = true
	var barrier := get_node_or_null("BreakableSupport_%d" % nearest)
	if is_instance_valid(barrier):
		var collision := barrier.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if is_instance_valid(collision):
			collision.set_deferred("disabled", true)
	queue_redraw()
	return nearest

func is_structure_broken(index: int) -> bool:
	return index >= 0 and index < _broken.size() and _broken[index]

func get_broken_count() -> int:
	var count := 0
	for value in _broken:
		if value:
			count += 1
	return count

func _draw() -> void:
	# Distant Manhattan skyline: deep silhouette, lit windows and a second roofline.
	draw_rect(Rect2(0.0, 0.0, 2500.0, 720.0), Color(0.012, 0.024, 0.050))
	for star in range(46):
		var sx := fposmod(float(star) * 173.0 + _dust_seed, 2500.0)
		var sy := 45.0 + fposmod(float(star) * 59.0, 275.0)
		draw_circle(Vector2(sx, sy), 1.0 + float(star % 3) * 0.45, Color(0.66, 0.82, 0.94, 0.30))
	for layer in range(3):
		for building in range(18):
			var bx := float(building) * 154.0 - float(layer) * 38.0
			var height := 150.0 + float((building * 47 + layer * 31) % 205)
			var top := 474.0 - height - float(layer) * 22.0
			var width := 116.0 + float((building * 13) % 25)
			var shade: Color = [Color(0.022, 0.045, 0.078), Color(0.035, 0.060, 0.095), Color(0.055, 0.073, 0.108)][layer]
			draw_rect(Rect2(bx, top, width, height), shade)
			draw_rect(Rect2(bx + 5.0, top + 8.0, width - 10.0, 3.0), Color(0.22, 0.31, 0.42, 0.4))
			for row in range(5):
				for col in range(4):
					var wx := bx + 13.0 + float(col) * 23.0
					var wy := top + 22.0 + float(row) * 29.0
					var lit := (building * 3 + col * 5 + row * 7 + layer) % 6 < 2
					var window_color := Color(0.95, 0.69, 0.34, 0.60) if lit else Color(0.12, 0.23, 0.34, 0.68)
					draw_rect(Rect2(wx, wy, 9.0, 13.0), window_color)
					if lit:
						draw_line(Vector2(wx + 2.0, wy + 2.0), Vector2(wx + 7.0, wy + 2.0), Color(1.0, 0.90, 0.62, 0.48), 1.0)
	# Rooftop crane, gantry rails, HVAC units and the steel catwalk.
	draw_line(Vector2(150.0, 90.0), Vector2(150.0, 430.0), Color(0.12, 0.19, 0.24), 12.0)
	draw_line(Vector2(150.0, 98.0), Vector2(510.0, 98.0), Color(0.12, 0.19, 0.24), 10.0)
	draw_line(Vector2(180.0, 110.0), Vector2(465.0, 110.0), Color(0.38, 0.50, 0.54), 2.0)
	for cable in range(5):
		var cable_x := 205.0 + float(cable) * 66.0
		draw_line(Vector2(cable_x, 110.0), Vector2(cable_x, 276.0), Color(0.17, 0.25, 0.31), 2.0)
	draw_rect(Rect2(0.0, 468.0, 2500.0, 112.0), Color(0.035, 0.051, 0.063))
	draw_line(Vector2(0.0, 469.0), Vector2(2500.0, 469.0), Color(0.34, 0.43, 0.47), 5.0)
	draw_line(Vector2(0.0, 480.0), Vector2(2500.0, 480.0), Color(0.09, 0.13, 0.16), 3.0)
	for rail in range(18):
		var rx := float(rail) * 148.0
		draw_line(Vector2(rx, 470.0), Vector2(rx - 42.0, 578.0), Color(0.11, 0.16, 0.20), 5.0)
		draw_circle(Vector2(rx, 470.0), 4.0, Color(0.64, 0.76, 0.75))
	# Three supports are drawn as actual foreground structures with warning stripes.
	for i in range(STRUCTURE_X.size()):
		var x: float = STRUCTURE_X[i]
		var flash := _impact_flash[i] > 0.0
		var color := Color(1.0, 0.62, 0.24) if flash else Color(0.24, 0.30, 0.32)
		if _broken[i]:
			draw_polygon(PackedVector2Array([
				Vector2(x - 34.0, 570.0), Vector2(x - 20.0, 520.0),
				Vector2(x + 2.0, 556.0), Vector2(x + 28.0, 533.0),
				Vector2(x + 41.0, 578.0)
			]), PackedColorArray([Color(0.17, 0.20, 0.21)]))
			for fragment in range(5):
				var fx: float = x - 46.0 + float(fragment) * 21.0
				draw_polygon(PackedVector2Array([
					Vector2(fx, 572.0), Vector2(fx + 8.0, 552.0 - float(fragment % 2) * 8.0),
					Vector2(fx + 20.0, 578.0)
				]), PackedColorArray([Color(0.32, 0.37, 0.38, 0.9)]))
		else:
			draw_rect(Rect2(x - 22.0, 470.0, 44.0, 110.0), Color(0.095, 0.13, 0.15))
			draw_rect(Rect2(x - 15.0, 476.0, 30.0, 96.0), color)
			for stripe in range(6):
				var sy := 480.0 + float(stripe) * 16.0
				draw_line(Vector2(x - 14.0, sy), Vector2(x + 14.0, sy + 8.0), Color(0.85, 0.65, 0.26, 0.82), 4.0)
			draw_rect(Rect2(x - 28.0, 462.0, 56.0, 12.0), Color(0.42, 0.52, 0.54))
			draw_rect(Rect2(x - 28.0, 462.0, 56.0, 12.0), INK, false, 2.0)
	# Background signage hints at Fisk's private redevelopment contract.
	draw_rect(Rect2(1930.0, 255.0, 310.0, 82.0), Color(0.035, 0.055, 0.068, 0.92))
	draw_rect(Rect2(1930.0, 255.0, 310.0, 82.0), Color(0.64, 0.52, 0.34, 0.72), false, 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(1954.0, 288.0), "FISK URBAN RENEWAL", HORIZONTAL_ALIGNMENT_LEFT, 275.0, 19, Color(0.88, 0.78, 0.59))
	draw_string(ThemeDB.fallback_font, Vector2(1954.0, 317.0), "PRIVATE SECURITY  •  AUTHORIZED", HORIZONTAL_ALIGNMENT_LEFT, 275.0, 12, Color(0.63, 0.76, 0.77))
	for i in range(8):
		var light_x := 120.0 + float(i) * 330.0
		var pulse := 0.62 + 0.20 * sin(_dust_time * 3.0 + float(i))
		draw_circle(Vector2(light_x, 432.0), 7.0, Color(1.0, 0.64, 0.28, pulse))
		draw_circle(Vector2(light_x, 432.0), 17.0, Color(1.0, 0.48, 0.15, 0.10))
	draw_rect(Rect2(0.0, 580.0, 2500.0, 140.0), Color(0.018, 0.025, 0.030))
	for seam in range(24):
		var sx := float(seam) * 112.0
		draw_line(Vector2(sx, 582.0), Vector2(sx - 30.0, 720.0), Color(0.13, 0.18, 0.20, 0.55), 2.0)
	for puddle in range(12):
		var px := float(puddle) * 205.0 + 34.0
		draw_line(Vector2(px, 624.0), Vector2(px + 68.0, 624.0), Color(0.24, 0.55, 0.66, 0.12), 3.0)

func _draw_oval(center: Vector2, rx: float, ry: float, fill: Color, outline: Color, width: float) -> void:
	var points := PackedVector2Array()
	for i in range(20):
		var angle := float(i) * TAU / 20.0
		points.append(center + Vector2(cos(angle) * rx, sin(angle) * ry))
	draw_polygon(points, PackedColorArray([fill]))
	points.append(points[0])
	draw_polyline(points, outline, width)
