extends Node2D

enum LayerKind { SKY, FAR_CITY, MID_CITY, ROOFLINE }

@export_enum("Sky", "Far City", "Mid City", "Roofline") var layer_kind: int = LayerKind.SKY
@export_range(0.0, 1.0, 0.01) var parallax_factor: float = 0.08

var palette: Dictionary = {
	"top": Color(0.18, 0.47, 0.84),
	"mid": Color(0.35, 0.66, 0.94),
	"low": Color(0.66, 0.84, 0.98),
	"night": 0.0,
	"warm": 0.0,
}
var phase: float = 0.22
var _clock := 0.0
var _redraw_timer := 0.0

const INK := Color(0.012, 0.019, 0.034, 1.0)
const STEEL := Color(0.31, 0.42, 0.54, 1.0)
const WINDOW_GOLD := Color(1.0, 0.79, 0.39, 1.0)
const WINDOW_CYAN := Color(0.44, 0.83, 1.0, 1.0)


func set_environment(next_palette: Dictionary, next_phase: float) -> void:
	palette = next_palette.duplicate(true)
	phase = fposmod(next_phase, 1.0)
	queue_redraw()


func _process(delta: float) -> void:
	_clock += delta
	_redraw_timer -= delta
	if _redraw_timer <= 0.0:
		_redraw_timer = 1.0 / 15.0
		queue_redraw()


func _draw() -> void:
	match layer_kind:
		LayerKind.SKY:
			_draw_sky()
		LayerKind.FAR_CITY:
			_draw_far_city()
		LayerKind.MID_CITY:
			_draw_mid_city()
		LayerKind.ROOFLINE:
			_draw_roofline()


func _night() -> float:
	return clampf(float(palette.get("night", 0.0)), 0.0, 1.0)


func _warm() -> float:
	return clampf(float(palette.get("warm", 0.0)), 0.0, 1.0)


func _draw_sky() -> void:
	var top: Color = palette.get("top", Color(0.18, 0.47, 0.84))
	var mid: Color = palette.get("mid", Color(0.35, 0.66, 0.94))
	var low: Color = palette.get("low", Color(0.66, 0.84, 0.98))
	var night := _night()
	var warm := _warm()
	var sky_band_height := 30.0
	for band in range(19):
		var t := float(band) / 18.0
		var col := top.lerp(mid, t * 2.0) if t < 0.5 else mid.lerp(low, (t - 0.5) * 2.0)
		draw_rect(Rect2(-1800.0, float(band) * sky_band_height, 5400.0, sky_band_height + 2.0), col, true)

	# Warm horizon bloom is a separate vector layer, not a tint over a flat image.
	if warm > 0.02:
		var glow := Color(1.0, 0.58, 0.37, 0.09 + warm * 0.13)
		draw_circle(Vector2(960.0, 382.0), 310.0, glow)
		draw_rect(Rect2(-1800.0, 360.0, 5400.0, 120.0), Color(1.0, 0.54, 0.35, warm * 0.055), true)

	# Stars fade in continuously after sunset and twinkle independently.
	var star_alpha := clampf((night - 0.12) / 0.70, 0.0, 1.0)
	for i in range(104):
		var star_x := -420.0 + fposmod(float(i) * 173.0 + 41.0, 2860.0)
		var star_y := 20.0 + fposmod(float(i) * 71.0 + 19.0, 235.0)
		var twinkle := 0.62 + 0.38 * sin(_clock * 2.2 + float(i) * 0.71)
		var radius := 1.1 + fposmod(float(i) * 13.0, 1.7)
		draw_circle(Vector2(star_x, star_y), radius, Color(0.88, 0.94, 1.0, star_alpha * twinkle))

	# Sun and moon travel along opposing arcs, matching the city clock.
	var sun_angle := (phase - 0.02) * TAU
	var sun_pos := Vector2(960.0 + cos(sun_angle - PI) * 520.0, 356.0 - sin(sun_angle) * 286.0)
	var sun_visibility := clampf(1.0 - night * 1.15, 0.0, 1.0)
	if sun_pos.y < 520.0 and sun_visibility > 0.01:
		var sun_col := Color(1.0, 0.93, 0.68).lerp(Color(1.0, 0.48, 0.25), warm)
		draw_circle(sun_pos, 76.0, Color(sun_col.r, sun_col.g, sun_col.b, 0.08 * sun_visibility))
		draw_circle(sun_pos, 48.0, Color(sun_col.r, sun_col.g, sun_col.b, 0.18 * sun_visibility))
		draw_circle(sun_pos, 31.0, Color(sun_col.r, sun_col.g, sun_col.b, sun_visibility))
		draw_circle(sun_pos, 31.0, Color(1.0, 0.96, 0.77, 0.32 * sun_visibility), false, 2.0)

	var moon_pos := Vector2(960.0 + cos(sun_angle) * 520.0, 356.0 + sin(sun_angle) * 286.0)
	var moon_alpha := clampf(night * 1.18, 0.0, 1.0)
	if moon_pos.y < 510.0 and moon_alpha > 0.02:
		draw_circle(moon_pos, 46.0, Color(0.72, 0.83, 1.0, 0.10 * moon_alpha))
		draw_circle(moon_pos, 27.0, Color(0.83, 0.90, 1.0, moon_alpha))
		draw_circle(moon_pos + Vector2(9.0, -5.0), 23.0, top.lerp(mid, 0.38))
		draw_circle(moon_pos + Vector2(-9.0, 8.0), 3.0, Color(0.62, 0.72, 0.88, 0.42 * moon_alpha))

	# Inky comic clouds with a moving highlight edge.
	var cloud_col := Color(0.82, 0.88, 0.96, 0.58).lerp(Color(0.98, 0.59, 0.48, 0.66), warm)
	cloud_col = cloud_col.lerp(Color(0.16, 0.22, 0.38, 0.56), night)
	for i in range(8):
		var cx := -180.0 + float(i) * 390.0 + sin(_clock * 0.08 + float(i)) * 18.0
		var cy := 95.0 + float((i * 43) % 115)
		draw_circle(Vector2(cx, cy + 7.0), 24.0, INK)
		draw_circle(Vector2(cx - 27.0, cy + 12.0), 17.0, INK)
		draw_circle(Vector2(cx + 28.0, cy + 13.0), 18.0, INK)
		draw_circle(Vector2(cx, cy), 21.0, cloud_col)
		draw_circle(Vector2(cx - 25.0, cy + 5.0), 14.0, cloud_col)
		draw_circle(Vector2(cx + 25.0, cy + 6.0), 15.0, cloud_col)
		draw_line(Vector2(cx - 34.0, cy + 18.0), Vector2(cx + 39.0, cy + 18.0), Color(0.96, 0.76, 0.68, 0.18 + warm * 0.22), 2.0)


func _draw_far_city() -> void:
	var night := _night()
	var warm := _warm()
	var base := Color(0.22, 0.30, 0.44).lerp(Color(0.30, 0.20, 0.31), warm * 0.45)
	base = base.lerp(Color(0.035, 0.065, 0.13), night * 0.78)
	var outline := Color(0.025, 0.035, 0.065, 0.92)
	for i in range(34):
		var x := -820.0 + float(i) * 105.0
		var width := 82.0 + float((i * 29) % 34)
		var height := 152.0 + float((i * 67) % 154)
		var top_y := 512.0 - height
		var body := base.lerp(Color(0.42, 0.52, 0.65), float((i * 7) % 5) * 0.035)
		draw_rect(Rect2(x + 8.0, top_y + 7.0, width, height), body.darkened(0.28), true)
		draw_rect(Rect2(x, top_y, width, height), body, true)
		draw_rect(Rect2(x, top_y, width, height), outline, false, 3.0)
		draw_rect(Rect2(x - 4.0, top_y - 7.0, width + 8.0, 9.0), body.lightened(0.12), true)
		draw_line(Vector2(x - 4.0, top_y + 1.0), Vector2(x + width + 4.0, top_y + 1.0), outline, 2.0)

		var columns := maxi(2, int(width / 20.0))
		var rows := maxi(2, int(height / 34.0))
		for row in range(rows):
			for column in range(columns):
				var wx := x + 10.0 + float(column) * 20.0
				var wy := top_y + 19.0 + float(row) * 34.0
				var lit := ((row * 5 + column * 3 + i) % 7) < 2
				var window_dark := Color(0.10, 0.15, 0.23).lerp(body.darkened(0.2), night * 0.5)
				var glow := WINDOW_GOLD if (i + row + column) % 3 == 0 else WINDOW_CYAN
				var strength := clampf(night * 0.82 + warm * 0.12, 0.0, 0.88)
				var window_col := window_dark.lerp(glow, strength) if lit else window_dark
				draw_rect(Rect2(wx, wy, 9.0, 19.0), window_col, true)
		if i % 4 == 0:
			var mast_x := x + width * 0.55
			draw_line(Vector2(mast_x, top_y), Vector2(mast_x + 5.0, top_y - 34.0), outline, 3.0)
			draw_line(Vector2(mast_x + 5.0, top_y - 34.0), Vector2(mast_x + 5.0, top_y - 55.0), body.lightened(0.2), 2.0)
			draw_circle(Vector2(mast_x + 5.0, top_y - 55.0), 3.0, Color(1.0, 0.34, 0.22, 0.35 + night * 0.55))


func _draw_mid_city() -> void:
	var night := _night()
	var warm := _warm()
	var ink := Color(0.012, 0.021, 0.039, 0.98)
	for i in range(12):
		var x := -610.0 + float(i) * 250.0
		var width := 184.0 + float((i * 31) % 54)
		var height := 286.0 + float((i * 79) % 126)
		var top_y := 548.0 - height
		var base := Color(0.25, 0.32, 0.43).lerp(Color(0.37, 0.22, 0.30), warm * 0.48)
		base = base.lerp(Color(0.055, 0.085, 0.15), night * 0.72)
		var facade := base.lerp(Color(0.49, 0.58, 0.68), float(i % 4) * 0.045)
		draw_rect(Rect2(x + width - 25.0, top_y + 5.0, 25.0, height), facade.darkened(0.30), true)
		draw_rect(Rect2(x, top_y, width - 23.0, height), facade, true)
		draw_rect(Rect2(x, top_y, width, height), ink, false, 5.0)
		draw_rect(Rect2(x - 7.0, top_y - 12.0, width + 14.0, 14.0), facade.lightened(0.13), true)
		draw_rect(Rect2(x - 7.0, top_y - 12.0, width + 14.0, 14.0), ink, false, 3.0)
		draw_line(Vector2(x + 9.0, top_y + 5.0), Vector2(x + width - 10.0, top_y + 5.0), Color(0.82, 0.88, 0.94, 0.16 + warm * 0.20), 2.0)

		var columns := 3
		var rows := maxi(3, int((height - 50.0) / 48.0))
		var window_light := clampf(night * 0.88 + warm * 0.18, 0.0, 0.92)
		for row in range(rows):
			for column in range(columns):
				var wx := x + 19.0 + float(column) * 47.0
				var wy := top_y + 28.0 + float(row) * 48.0
				var is_lit := ((row * 7 + column * 3 + i * 5) % 6) < 2
				var glass := Color(0.045, 0.085, 0.13).lerp(WINDOW_GOLD if (row + column) % 2 == 0 else WINDOW_CYAN, window_light)
				if not is_lit:
					glass = Color(0.045, 0.075, 0.12).lerp(facade.darkened(0.30), night * 0.25)
				draw_rect(Rect2(wx, wy, 27.0, 31.0), glass, true)
				draw_rect(Rect2(wx, wy, 27.0, 31.0), ink, false, 1.5)
				draw_line(Vector2(wx + 4.0, wy + 27.0), Vector2(wx + 23.0, wy + 27.0), Color(0.7, 0.82, 0.9, 0.22), 1.0)

		# Fire escapes make the silhouettes read as New York, not generic blocks.
		if i % 2 == 0:
			for level in range(1, rows, 2):
				var fy := top_y + 24.0 + float(level) * 48.0
				draw_line(Vector2(x + 5.0, fy), Vector2(x + 88.0, fy), ink, 5.0)
				draw_line(Vector2(x + 5.0, fy - 8.0), Vector2(x + 88.0, fy - 8.0), facade.lightened(0.12), 2.0)
				draw_line(Vector2(x + 20.0, fy), Vector2(x + 72.0, fy + 43.0), ink, 3.0)
				draw_line(Vector2(x + 72.0, fy), Vector2(x + 20.0, fy + 43.0), ink, 2.0)

		if i % 3 == 1:
			var sign_rect := Rect2(x + 30.0, top_y + height * 0.54, 95.0, 26.0)
			draw_rect(sign_rect, Color(0.018, 0.035, 0.065), true)
			draw_rect(sign_rect, ink, false, 3.0)
			draw_line(sign_rect.position + Vector2(9.0, 8.0), sign_rect.position + Vector2(83.0, 8.0), Color(0.28, 0.78, 0.91, 0.34 + night * 0.46), 3.0)
			draw_line(sign_rect.position + Vector2(9.0, 17.0), sign_rect.position + Vector2(65.0, 17.0), Color(1.0, 0.62, 0.32, 0.28 + warm * 0.48), 2.0)

	# A timber water tower and its legs break the roofline.
	_draw_water_tower(Vector2(330.0, 306.0), night, warm)
	_draw_water_tower(Vector2(1600.0, 348.0), night, warm)


func _draw_water_tower(anchor: Vector2, night: float, warm: float) -> void:
	var wood := Color(0.22, 0.30, 0.37).lerp(Color(0.35, 0.21, 0.19), warm * 0.35).lerp(Color(0.08, 0.13, 0.21), night * 0.50)
	var metal := Color(0.48, 0.59, 0.66).lerp(Color(0.23, 0.31, 0.45), night * 0.55)
	for leg_offset in [-42.0, 42.0]:
		draw_line(anchor + Vector2(leg_offset, 42.0), anchor + Vector2(leg_offset * 1.35, 154.0), INK, 12.0)
		draw_line(anchor + Vector2(leg_offset, 42.0), anchor + Vector2(leg_offset * 1.35, 154.0), wood, 7.0)
	draw_line(anchor + Vector2(-70.0, 154.0), anchor + Vector2(70.0, 154.0), INK, 9.0)
	draw_rect(Rect2(anchor.x - 57.0, anchor.y - 44.0, 114.0, 88.0), wood, true)
	draw_rect(Rect2(anchor.x - 57.0, anchor.y - 44.0, 114.0, 88.0), INK, false, 7.0)
	draw_rect(Rect2(anchor.x - 47.0, anchor.y - 34.0, 94.0, 68.0), wood.darkened(0.12), true)
	draw_line(anchor + Vector2(-61.0, -25.0), anchor + Vector2(61.0, -25.0), metal, 5.0)
	draw_line(anchor + Vector2(-61.0, 20.0), anchor + Vector2(61.0, 20.0), metal, 5.0)
	draw_line(anchor + Vector2(-22.0, -45.0), anchor + Vector2(-22.0, 42.0), Color(0.72, 0.82, 0.86, 0.32), 2.0)


func _draw_roofline() -> void:
	var night := _night()
	var warm := _warm()
	var shade := Color(1.0, 1.0, 1.0).lerp(Color(0.58, 0.69, 0.86), night * 0.82)
	shade = shade.lerp(Color(1.0, 0.78, 0.65), warm * 0.20)
	var facade := Color(0.20, 0.29, 0.39) * shade
	var side := facade.darkened(0.30)
	var trim := Color(0.48, 0.59, 0.68) * shade
	var ink := Color(0.009, 0.016, 0.029, 1.0)

	# Framing tenements leave the centre open for movement and training.
	draw_rect(Rect2(-250.0, 292.0, 470.0, 268.0), side, true)
	draw_rect(Rect2(-250.0, 292.0, 445.0, 268.0), facade, true)
	draw_rect(Rect2(-250.0, 292.0, 470.0, 268.0), ink, false, 8.0)
	draw_rect(Rect2(-264.0, 278.0, 490.0, 18.0), trim, true)
	draw_rect(Rect2(-264.0, 278.0, 490.0, 18.0), ink, false, 5.0)
	draw_rect(Rect2(1655.0, 322.0, 540.0, 238.0), side, true)
	draw_rect(Rect2(1655.0, 322.0, 514.0, 238.0), facade.lightened(0.04), true)
	draw_rect(Rect2(1655.0, 322.0, 540.0, 238.0), ink, false, 8.0)
	draw_rect(Rect2(1640.0, 308.0, 570.0, 18.0), trim, true)
	draw_rect(Rect2(1640.0, 308.0, 570.0, 18.0), ink, false, 5.0)

	# Large industrial windows, lit from the room rather than painted into a backdrop.
	var window_light := clampf(night * 0.88 + warm * 0.16, 0.0, 0.95)
	for side_index in range(2):
		var start_x := -210.0 if side_index == 0 else 1700.0
		for row in range(3):
			for column in range(4):
				var wx := start_x + float(column) * 91.0
				var wy := 330.0 + float(row) * 69.0 if side_index == 0 else 356.0 + float(row) * 58.0
				var glass := Color(0.045, 0.10, 0.16).lerp(WINDOW_GOLD if (row + column) % 2 == 0 else WINDOW_CYAN, window_light)
				var rect := Rect2(wx, wy, 58.0, 42.0)
				draw_rect(rect, glass, true)
				draw_rect(rect, ink, false, 4.0)
				draw_line(Vector2(wx + 29.0, wy), Vector2(wx + 29.0, wy + 42.0), ink, 2.0)
				draw_line(Vector2(wx, wy + 32.0), Vector2(wx + 58.0, wy + 32.0), ink, 2.0)

	# Left fire escape and its ladder.
	for level in range(3):
		var fy := 366.0 + float(level) * 62.0
		draw_line(Vector2(-224.0, fy), Vector2(106.0, fy), ink, 8.0)
		draw_line(Vector2(-224.0, fy - 7.0), Vector2(106.0, fy - 7.0), trim, 3.0)
		draw_line(Vector2(-200.0, fy), Vector2(-130.0, fy + 62.0), ink, 4.0)
		draw_line(Vector2(-130.0, fy), Vector2(-200.0, fy + 62.0), ink, 3.0)
	for rail_x in range(-205, 100, 24):
		draw_line(Vector2(float(rail_x), 340.0), Vector2(float(rail_x), 365.0), ink, 3.0)

	# Water tank, aerials, dish and a cable run framing the right side.
	_draw_water_tower(Vector2(430.0, 274.0), night, warm)
	draw_line(Vector2(1760.0, 308.0), Vector2(1780.0, 128.0), ink, 8.0)
	draw_line(Vector2(1760.0, 308.0), Vector2(1780.0, 128.0), trim, 4.0)
	draw_line(Vector2(1780.0, 128.0), Vector2(1690.0, 92.0), ink, 6.0)
	draw_line(Vector2(1780.0, 128.0), Vector2(1870.0, 78.0), ink, 6.0)
	draw_line(Vector2(1780.0, 128.0), Vector2(1780.0, 44.0), ink, 6.0)
	draw_circle(Vector2(1780.0, 128.0), 8.0, Color(1.0, 0.45, 0.24, 0.44 + night * 0.52 + 0.04 * sin(_clock * 5.0)))
	draw_circle(Vector2(1780.0, 128.0), 3.0, Color(1.0, 0.84, 0.56, 0.8))
	draw_line(Vector2(430.0, 252.0), Vector2(780.0, 208.0), Color(0.025, 0.035, 0.05, 0.65), 3.0)
	draw_line(Vector2(780.0, 208.0), Vector2(1120.0, 240.0), Color(0.025, 0.035, 0.05, 0.65), 3.0)

	# Roof-mounted HVAC housings, access doors and neon safety strips.
	_draw_hvac(Vector2(110.0, 516.0), shade, night, warm, 0.92)
	_draw_hvac(Vector2(350.0, 528.0), shade, night, warm, 0.76)
	_draw_hvac(Vector2(1540.0, 526.0), shade, night, warm, 0.82)
	_draw_hvac(Vector2(1815.0, 518.0), shade, night, warm, 0.94)
	draw_rect(Rect2(40.0, 486.0, 178.0, 30.0), Color(0.025, 0.045, 0.07), true)
	draw_rect(Rect2(40.0, 486.0, 178.0, 30.0), ink, false, 4.0)
	draw_line(Vector2(54.0, 501.0), Vector2(198.0, 501.0), Color(0.20, 0.78, 0.94, 0.34 + night * 0.56), 3.0)
	draw_line(Vector2(54.0, 508.0), Vector2(170.0, 508.0), Color(1.0, 0.57, 0.28, 0.24 + warm * 0.55), 2.0)

	# Searchlight pools appear at dusk/night; their housings are always drawn.
	for lamp_x in [80.0, 1850.0]:
		var lamp_pos := Vector2(lamp_x, 468.0)
		var glow := clampf(night * 0.9 + warm * 0.28, 0.0, 1.0)
		if glow > 0.03:
			draw_polygon(PackedVector2Array([
				lamp_pos + Vector2(-7.0, 3.0),
				lamp_pos + Vector2(7.0, 3.0),
				lamp_pos + Vector2(94.0, 112.0),
				lamp_pos + Vector2(-82.0, 112.0),
			]), PackedColorArray([
				Color(1.0, 0.86, 0.48, 0.12 * glow),
				Color(1.0, 0.86, 0.48, 0.025 * glow),
				Color(1.0, 0.86, 0.48, 0.025 * glow),
				Color(1.0, 0.86, 0.48, 0.12 * glow),
			]))
		draw_circle(lamp_pos, 11.0, ink)
		draw_circle(lamp_pos, 5.5, Color(1.0, 0.87, 0.58, 0.24 + glow * 0.7))


func _draw_hvac(pos: Vector2, shade: Color, night: float, warm: float, scale_value: float) -> void:
	var size := Vector2(116.0, 52.0) * scale_value
	var rect := Rect2(pos - size * 0.5, size)
	var metal := Color(0.28, 0.39, 0.49) * shade
	var dark := Color(0.055, 0.09, 0.13) * shade
	draw_rect(rect, dark, true)
	draw_rect(Rect2(rect.position.x - 5.0, rect.position.y - 7.0, rect.size.x + 10.0, 10.0), metal.lightened(0.16), true)
	draw_rect(rect, INK, false, 5.0)
	for vent in range(4):
		var vy := rect.position.y + 12.0 + float(vent) * 8.0
		draw_line(Vector2(rect.position.x + 10.0, vy), Vector2(rect.end.x - 10.0, vy), metal.lightened(0.13), 2.0)
	draw_circle(Vector2(rect.end.x - 13.0, rect.position.y + 10.0), 3.2, Color(1.0, 0.55, 0.23, 0.35 + night * 0.5 + warm * 0.10))
