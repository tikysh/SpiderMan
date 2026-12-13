extends Node2D

const DESIGN_SIZE := Vector2(1280.0, 720.0)

var _clock := 0.0
var _camera_ref: Camera2D = null

const INK := Color(0.002, 0.006, 0.016)
const STEEL_LIT := Color(0.15, 0.20, 0.28)
const TEAL := Color(0.22, 0.76, 0.82)
const AMBER := Color(1.0, 0.48, 0.18)


func _ready() -> void:
	z_index = -4
	queue_redraw()


func follow_camera(camera: Camera2D) -> void:
	_camera_ref = camera
	_sync_to_camera()


func _process(delta: float) -> void:
	_clock += delta
	_sync_to_camera()
	queue_redraw()


func _sync_to_camera() -> void:
	if not is_instance_valid(_camera_ref):
		return
	var viewport_size := get_viewport_rect().size
	var zoom := _camera_ref.zoom
	var safe_zoom := Vector2(maxf(zoom.x, 0.001), maxf(zoom.y, 0.001))
	var visible_world_size := viewport_size / safe_zoom
	global_position = _camera_ref.global_position - visible_world_size * 0.5
	scale = visible_world_size / DESIGN_SIZE

func _process(delta: float) -> void:
	_clock += delta
	queue_redraw()


func _draw() -> void:
	# Camera-locked Red Hook play space behind the live combat actors.
	draw_rect(Rect2(0, 0, DESIGN_SIZE.x, 475), Color(0.006, 0.012, 0.03))
	draw_rect(Rect2(0, 0, DESIGN_SIZE.x, 172), Color(0.012, 0.023, 0.055))
	draw_rect(Rect2(0, 172, DESIGN_SIZE.x, 190), Color(0.018, 0.028, 0.052))
	draw_rect(Rect2(0, 362, DESIGN_SIZE.x, 113), Color(0.028, 0.035, 0.05))

	# Distant Brooklyn skyline and dock lights.
	for i in range(13):
		var x := float(i) * 112.0 - 20.0
		var h := 92.0 + float((i * 47) % 115)
		var w := 72.0 + float((i * 19) % 32)
		var building := Rect2(x, 355.0 - h, w, h)
		draw_rect(building, Color(0.014, 0.025, 0.05))
		draw_rect(building, INK, false, 3.0)
		for row in range(4):
			for col in range(2):
				var light := Color(0.68, 0.75, 0.82, 0.22 + float((row + col + i) % 3) * 0.08)
				draw_rect(Rect2(x + 13.0 + float(col) * 27.0, 369.0 - h + float(row) * 24.0, 7.0, 11.0), light)
	draw_polyline(PackedVector2Array([Vector2(0, 276), Vector2(165, 244), Vector2(325, 280), Vector2(490, 247), Vector2(650, 276)]), Color(0.15, 0.22, 0.31, 0.85), 3.0)
	for x in [164.0, 488.0]:
		draw_line(Vector2(x, 244), Vector2(x, 357), Color(0.12, 0.18, 0.27), 8.0)
		draw_line(Vector2(x - 9.0, 250), Vector2(x + 9.0, 250), Color(0.34, 0.42, 0.52), 2.0)

	# Huge dock crane, diagonal trusses and hanging hook.
	var crane := PackedVector2Array([
		Vector2(34, 390), Vector2(62, 390), Vector2(116, 72), Vector2(139, 72),
		Vector2(184, 390), Vector2(211, 390), Vector2(159, 42), Vector2(96, 42)
	])
	draw_polygon(crane, PackedColorArray([Color(0.07, 0.10, 0.15)]))
	draw_polyline(PackedVector2Array([Vector2(34, 390), Vector2(116, 72), Vector2(139, 72), Vector2(211, 390)]), INK, 8.0)
	draw_line(Vector2(105, 80), Vector2(520, 80), STEEL_LIT, 13.0)
	draw_line(Vector2(105, 80), Vector2(520, 80), INK, 4.0)
	draw_line(Vector2(490, 80), Vector2(490, 263), Color(0.09, 0.13, 0.19), 5.0)
	draw_line(Vector2(480, 263), Vector2(500, 263), AMBER, 6.0)
	for brace in range(5):
		var bx := 162.0 + float(brace) * 68.0
		draw_line(Vector2(bx, 82), Vector2(120.0 + float(brace) * 64.0, 275.0), Color(0.11, 0.15, 0.22), 3.0)
	draw_circle(Vector2(490, 80), 12.0, AMBER)
	draw_circle(Vector2(490, 80), 5.0, Color(1.0, 0.92, 0.72))

	# Containers at three depth planes.
	_draw_container(Rect2(-54, 300, 360, 178), Color(0.075, 0.13, 0.20), "PIER 41", TEAL)
	_draw_container(Rect2(890, 270, 438, 208), Color(0.16, 0.055, 0.075), "OSCORP CARGO", AMBER)
	_draw_container(Rect2(480, 368, 330, 110), Color(0.09, 0.095, 0.13), "RED HOOK", Color(0.72, 0.82, 0.91))

	# Floodlights carve graphic cones through the rain.
	for lamp in [Vector2(292.0, 154.0), Vector2(1072.0, 138.0)]:
		var pulse := 0.85 + 0.15 * sin(_clock * 2.2 + lamp.x)
		draw_polygon(PackedVector2Array([
			lamp + Vector2(-9.0, 5.0), lamp + Vector2(9.0, 5.0),
			lamp + Vector2(185.0, 338.0), lamp + Vector2(-175.0, 338.0)
		]), PackedColorArray([Color(0.78, 0.83, 0.9, 0.025 * pulse)]))
		draw_circle(lamp, 13.0, Color(1.0, 0.72, 0.42, 0.18))
		draw_circle(lamp, 6.0, Color(1.0, 0.82, 0.56, pulse))

	# Wet dock floor, painted safety stripes and water reflections.
	draw_rect(Rect2(0, 475, DESIGN_SIZE.x, 245), Color(0.015, 0.022, 0.036))
	draw_line(Vector2(0, 475), Vector2(DESIGN_SIZE.x, 475), INK, 8.0)
	draw_line(Vector2(0, 480), Vector2(DESIGN_SIZE.x, 480), Color(0.20, 0.25, 0.33), 2.0)
	for x in range(-60, 1370, 150):
		draw_polygon(PackedVector2Array([
			Vector2(float(x), 482), Vector2(float(x + 57), 482),
			Vector2(float(x + 26), 496), Vector2(float(x - 32), 496)
		]), PackedColorArray([Color(0.95, 0.48, 0.17, 0.56)]))
	for i in range(24):
		var x := fposmod(float(i) * 79.0 + _clock * (38.0 + float(i % 3) * 9.0), DESIGN_SIZE.x + 40.0) - 20.0
		var y := 514.0 + float(i % 5) * 34.0
		var width := 28.0 + float(i % 4) * 18.0
		draw_line(Vector2(x, y), Vector2(x + width, y + sin(_clock * 2.0 + float(i)) * 2.0), Color(0.23, 0.46, 0.62, 0.20), 2.0)

	# Comic halftone, animated rain and panel framing.
	for row in range(14):
		for col in range(19):
			var dot_alpha := 0.035 + float((row + col) % 3) * 0.012
			draw_circle(Vector2(920.0 + float(col) * 18.0, 35.0 + float(row) * 18.0), 1.6, Color(0.66, 0.78, 0.93, dot_alpha))
	for rain in range(42):
		var rx := fposmod(float(rain) * 47.0 + _clock * 280.0, DESIGN_SIZE.x + 40.0) - 20.0
		var ry := fposmod(float(rain) * 61.0 + _clock * 365.0, 720.0)
		draw_line(Vector2(rx, ry), Vector2(rx - 8.0, ry + 23.0), Color(0.61, 0.74, 0.89, 0.17), 1.0)
	draw_rect(Rect2(10, 10, DESIGN_SIZE.x - 20.0, DESIGN_SIZE.y - 20.0), Color(0.0, 0.0, 0.0, 0.0), false, 7.0)
	draw_line(Vector2(0, 118), Vector2(1280, 118), Color(0.20, 0.27, 0.38, 0.3), 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(35, 101), "RED HOOK  /  PIER 41", HORIZONTAL_ALIGNMENT_LEFT, 320.0, 19, Color(0.86, 0.91, 0.98, 0.82))


func _draw_container(rect: Rect2, fill: Color, stencil: String, accent: Color) -> void:
	draw_rect(rect, fill)
	draw_rect(rect, INK, false, 7.0)
	draw_line(Vector2(rect.position.x + 7.0, rect.position.y + 13.0), Vector2(rect.end.x - 7.0, rect.position.y + 13.0), accent.darkened(0.24), 2.0)
	draw_line(Vector2(rect.position.x + 7.0, rect.end.y - 12.0), Vector2(rect.end.x - 7.0, rect.end.y - 12.0), INK, 3.0)
	for rib in range(1, 10):
		var x := rect.position.x + float(rib) * rect.size.x / 10.0
		draw_line(Vector2(x, rect.position.y + 9.0), Vector2(x - 3.0, rect.end.y - 9.0), Color(0.29, 0.36, 0.45, 0.32), 2.0)
	draw_rect(Rect2(rect.position.x + 22.0, rect.position.y + 33.0, 4.0, rect.size.y - 54.0), accent.darkened(0.12))
	draw_string(ThemeDB.fallback_font, Vector2(rect.position.x + 42.0, rect.position.y + 77.0), stencil, HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 60.0, 18, accent.darkened(0.08))
