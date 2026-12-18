extends Node2D

const RUBIK_FONT: Font = preload("res://assets/fonts/Rubik-Bugle.ttf")
const CYCLE_DURATION := 105.0
const BUGLE_HEADLINES := [
	"ДЖЕЙМСОН ТРЕБУЕТ ОТВЕТОВ",
	"ЧЕЛОВЕК-ПАУК: ГЕРОЙ ИЛИ УГРОЗА?",
	"СРОЧНО: НЬЮ-ЙОРК СМОТРИТ ВПЕРЁД",
	"НОВЫЙ ВЫПУСК DAILY BUGLE",
]
const BUGLE_HEADLINE_INTERVAL := 10.0

var time_of_day: float = 0.14 # 0.0=Dawn, 0.22=Day, 0.48=Sunset, 0.74=Night
var camera_ref: Camera2D = null
var _redraw_timer := 0.0
var _clock := 0.0
var _bugle_headline_timer := 7.0
var _bugle_headline_index := -1
var _bugle_story_headline := ""
var _bugle_story_ticker := ""

const DAILY_BUGLE_BILLBOARD_LOCAL_RECT := Rect2(736.0, 176.0, 288.0, 172.0)

var _stars: Array = []

const BUILDINGS_FG := [
	{"x": 20.0, "w": 280.0, "h": 425.0, "col": Color(0.24, 0.28, 0.38), "trim": Color(0.18, 0.2, 0.28), "fire_escape": true},
	{"x": 335.0, "w": 340.0, "h": 500.0, "col": Color(0.38, 0.22, 0.26), "trim": Color(0.26, 0.14, 0.18), "fire_escape": false},
	{"x": 715.0, "w": 365.0, "h": 410.0, "col": Color(0.2, 0.3, 0.39), "trim": Color(0.13, 0.21, 0.29), "fire_escape": true},
	{"x": 1120.0, "w": 370.0, "h": 480.0, "col": Color(0.31, 0.25, 0.36), "trim": Color(0.21, 0.16, 0.25), "fire_escape": false},
	{"x": 1540.0, "w": 325.0, "h": 440.0, "col": Color(0.22, 0.29, 0.34), "trim": Color(0.14, 0.2, 0.24), "fire_escape": true},
	{"x": 1910.0, "w": 310.0, "h": 495.0, "col": Color(0.36, 0.23, 0.28), "trim": Color(0.24, 0.15, 0.19), "fire_escape": false},
	{"x": 2280.0, "w": 345.0, "h": 440.0, "col": Color(0.24, 0.29, 0.38), "trim": Color(0.15, 0.2, 0.28), "fire_escape": true},
	{"x": 2650.0, "w": 365.0, "h": 500.0, "col": Color(0.38, 0.24, 0.27), "trim": Color(0.26, 0.16, 0.19), "fire_escape": false},
	{"x": 3040.0, "w": 330.0, "h": 420.0, "col": Color(0.21, 0.29, 0.36), "trim": Color(0.14, 0.2, 0.26), "fire_escape": true},
	{"x": 3395.0, "w": 370.0, "h": 475.0, "col": Color(0.32, 0.25, 0.34), "trim": Color(0.21, 0.16, 0.24), "fire_escape": false},
	{"x": 3780.0, "w": 340.0, "h": 430.0, "col": Color(0.23, 0.31, 0.35), "trim": Color(0.15, 0.21, 0.25), "fire_escape": true},
	{"x": 4140.0, "w": 380.0, "h": 495.0, "col": Color(0.37, 0.23, 0.28), "trim": Color(0.25, 0.15, 0.2), "fire_escape": false},
	{"x": 4535.0, "w": 330.0, "h": 410.0, "col": Color(0.22, 0.3, 0.4), "trim": Color(0.14, 0.21, 0.3), "fire_escape": true},
	{"x": 4890.0, "w": 360.0, "h": 480.0, "col": Color(0.35, 0.25, 0.32), "trim": Color(0.23, 0.17, 0.23), "fire_escape": false},
	{"x": 5275.0, "w": 350.0, "h": 445.0, "col": Color(0.2, 0.3, 0.35), "trim": Color(0.13, 0.21, 0.25), "fire_escape": true},
	{"x": 5650.0, "w": 365.0, "h": 505.0, "col": Color(0.36, 0.24, 0.29), "trim": Color(0.24, 0.16, 0.2), "fire_escape": false},
	{"x": 6035.0, "w": 330.0, "h": 420.0, "col": Color(0.23, 0.3, 0.39), "trim": Color(0.15, 0.21, 0.28), "fire_escape": true},
	{"x": 6390.0, "w": 360.0, "h": 470.0, "col": Color(0.37, 0.23, 0.28), "trim": Color(0.24, 0.15, 0.19), "fire_escape": false},
	{"x": 6775.0, "w": 350.0, "h": 440.0, "col": Color(0.22, 0.29, 0.37), "trim": Color(0.14, 0.2, 0.27), "fire_escape": true},
]


func _ready() -> void:
	z_index = -5
	for i in range(65):
		_stars.append({
			"x": fmod(float(i * 397 + 43), 7200.0) - 100.0,
			"y": 18.0 + fmod(float(i * 89 + 17), 270.0),
			"r": 1.2 + fmod(float(i * 13), 1.6),
			"phase": float(i) * 0.7,
		})
	queue_redraw()


func _process(delta: float) -> void:
	_clock += delta
	_bugle_headline_timer += delta
	if _bugle_headline_timer >= BUGLE_HEADLINE_INTERVAL:
		_bugle_headline_timer = 0.0
		_cycle_daily_bugle_headline()
	time_of_day = fmod(time_of_day + delta / CYCLE_DURATION, 1.0)
	_redraw_timer -= delta
	if _redraw_timer <= 0.0:
		_redraw_timer = 1.0 / 15.0
		queue_redraw()


func set_daily_bugle_story(headline_text: String, ticker_text: String) -> void:
	_bugle_story_headline = headline_text.strip_edges()
	_bugle_story_ticker = ticker_text.strip_edges()
	var headline := get_node_or_null("DailyBugleBroadcast/BroadcastHeadline") as Label
	var ticker := get_node_or_null("DailyBugleBroadcast/BroadcastTicker") as Label
	if is_instance_valid(headline):
		headline.text = _bugle_story_headline
	if is_instance_valid(ticker):
		ticker.text = _bugle_story_ticker


func clear_daily_bugle_story() -> void:
	_bugle_story_headline = ""
	_bugle_story_ticker = ""
	_cycle_daily_bugle_headline()


func _cycle_daily_bugle_headline() -> void:
	if not _bugle_story_headline.is_empty():
		var story_headline := get_node_or_null("DailyBugleBroadcast/BroadcastHeadline") as Label
		var story_ticker := get_node_or_null("DailyBugleBroadcast/BroadcastTicker") as Label
		if is_instance_valid(story_headline):
			story_headline.text = _bugle_story_headline
		if is_instance_valid(story_ticker) and not _bugle_story_ticker.is_empty():
			story_ticker.text = _bugle_story_ticker
		return
	_bugle_headline_index = (_bugle_headline_index + 1) % BUGLE_HEADLINES.size()
	var headline := get_node_or_null("DailyBugleBroadcast/BroadcastHeadline") as Label
	if is_instance_valid(headline):
		headline.text = BUGLE_HEADLINES[_bugle_headline_index]


func _sample_sky() -> Dictionary:
	var stops := [
		{"t": 0.00, "top": Color(0.24, 0.27, 0.52), "mid": Color(0.68, 0.44, 0.56), "low": Color(0.96, 0.68, 0.46), "night": 0.22, "warm": 0.65},
		{"t": 0.22, "top": Color(0.18, 0.47, 0.84), "mid": Color(0.35, 0.66, 0.94), "low": Color(0.66, 0.84, 0.98), "night": 0.00, "warm": 0.00},
		{"t": 0.48, "top": Color(0.22, 0.20, 0.46), "mid": Color(0.76, 0.34, 0.42), "low": Color(0.98, 0.60, 0.26), "night": 0.30, "warm": 1.00},
		{"t": 0.72, "top": Color(0.04, 0.06, 0.15), "mid": Color(0.08, 0.12, 0.26), "low": Color(0.14, 0.19, 0.35), "night": 1.00, "warm": 0.12},
		{"t": 0.88, "top": Color(0.05, 0.07, 0.18), "mid": Color(0.10, 0.14, 0.30), "low": Color(0.22, 0.22, 0.42), "night": 0.92, "warm": 0.20},
		{"t": 1.00, "top": Color(0.24, 0.27, 0.52), "mid": Color(0.68, 0.44, 0.56), "low": Color(0.96, 0.68, 0.46), "night": 0.22, "warm": 0.65},
	]
	var a: Dictionary = stops[0]
	var b: Dictionary = stops[1]
	for i in range(stops.size() - 1):
		if time_of_day >= stops[i]["t"] and time_of_day <= stops[i + 1]["t"]:
			a = stops[i]
			b = stops[i + 1]
			break
	var span := maxf(0.0001, float(b["t"]) - float(a["t"]))
	var u := smoothstep(0.0, 1.0, (time_of_day - float(a["t"])) / span)
	return {
		"top": (a["top"] as Color).lerp(b["top"], u),
		"mid": (a["mid"] as Color).lerp(b["mid"], u),
		"low": (a["low"] as Color).lerp(b["low"], u),
		"night": lerpf(a["night"], b["night"], u),
		"warm": lerpf(a["warm"], b["warm"], u),
	}


func get_sky_palette() -> Dictionary:
	return _sample_sky()


func get_web_swing_anchors() -> Array[Vector2]:
	var anchors: Array[Vector2] = []
	for building in BUILDINGS_FG:
		var bx: float = building["x"]
		var bw: float = building["w"]
		var bh: float = building["h"]
		var roof_y := 568.0 - bh - 12.0
		anchors.append(Vector2(bx + bw * 0.22, roof_y))
		anchors.append(Vector2(bx + bw * 0.50, roof_y - 10.0))
		anchors.append(Vector2(bx + bw * 0.78, roof_y))
	return anchors


func get_daily_bugle_billboard_world_rect() -> Rect2:
	var local_rect := DAILY_BUGLE_BILLBOARD_LOCAL_RECT
	return Rect2(to_global(local_rect.position), local_rect.size)


func _draw() -> void:
	var cam_x := 640.0
	if is_instance_valid(camera_ref):
		cam_x = camera_ref.get_screen_center_position().x
	var cam_delta := cam_x - 640.0
	var visible_left := cam_x - 760.0
	var visible_right := cam_x + 760.0

	var sky := _sample_sky()
	var night_amt: float = sky["night"]
	var warm_amt: float = sky["warm"]
	var top_col: Color = sky["top"]
	var mid_col: Color = sky["mid"]
	var low_col: Color = sky["low"]

	var x_min := -360.0
	var width := 8000.0
	var ground_y := 580.0
	var outline := Color(0.07, 0.07, 0.1, 0.92)

	# Smooth 8-band sky gradient
	var sky_bands := 8
	var band_h := ground_y / float(sky_bands)
	for i in range(sky_bands):
		var f := float(i) / float(sky_bands - 1)
		var col := top_col.lerp(mid_col, minf(f * 2.0, 1.0)) if f < 0.5 else mid_col.lerp(low_col, (f - 0.5) * 2.0)
		draw_rect(Rect2(x_min, float(i) * band_h, width, band_h + 2.0), col, true)

	# Stars at dusk/night
	if night_amt > 0.15:
		var star_alpha := clampf((night_amt - 0.15) / 0.65, 0.0, 1.0)
		for st in _stars:
			var star_x := float(st["x"]) + cam_delta * 0.92
			if star_x < visible_left or star_x > visible_right:
				continue
			var tw := 0.55 + 0.45 * sin(time_of_day * 90.0 + float(st["phase"]))
			draw_circle(Vector2(star_x, float(st["y"])), float(st["r"]), Color(0.95, 0.97, 1.0, star_alpha * tw))

	# Sun & Moon arcing across sky
	var sun_angle := (time_of_day - 0.02) * TAU
	var sun_pos := Vector2(cam_x + cos(sun_angle - PI) * 520.0, 390.0 - sin(sun_angle) * 305.0)
	if sun_pos.y < 520.0:
		var sun_col := Color(1.0, 0.92, 0.65).lerp(Color(1.0, 0.45, 0.2), warm_amt)
		draw_circle(sun_pos, 52.0, Color(sun_col.r, sun_col.g, sun_col.b, 0.22))
		draw_circle(sun_pos, 28.0, sun_col)

	var moon_pos := Vector2(cam_x + cos(sun_angle) * 520.0, 390.0 + sin(sun_angle) * 305.0)
	if moon_pos.y < 500.0 and night_amt > 0.1:
		var ma := clampf(night_amt * 1.2, 0.0, 1.0)
		draw_circle(moon_pos, 38.0, Color(0.75, 0.85, 1.0, 0.14 * ma))
		draw_circle(moon_pos, 22.0, Color(0.92, 0.95, 1.0, ma))
		draw_circle(moon_pos + Vector2(8.0, -4.0), 19.0, top_col.lerp(mid_col, 0.35))

	# Soft atmospheric clouds
	var cloud_col := Color(0.96, 0.97, 1.0, 0.85).lerp(Color(0.98, 0.62, 0.48, 0.72), warm_amt).lerp(Color(0.18, 0.22, 0.38, 0.45), night_amt)
	for cx in [140.0, 560.0, 1020.0, 1490.0, 1960.0, 2700.0, 3450.0, 4200.0, 4950.0, 5700.0, 6450.0, 7100.0]:
		var px: float = float(cx) + cam_delta * 0.78
		if px < visible_left - 120.0 or px > visible_right + 120.0:
			continue
		var cy := 92.0 + fmod(cx * 0.11, 64.0)
		for off in [Vector2(-32, 6), Vector2(30, 7), Vector2(0, -5)]:
			draw_circle(Vector2(px, cy) + off, 26.0, cloud_col)

	# Far Manhattan skyline (parallax 0.22x)
	var far_col := low_col.lerp(Color(0.14, 0.2, 0.34), 0.55).darkened(night_amt * 0.38)
	for i in range(44):
		var sx := -260.0 + float(i) * 165.0 + cam_delta * 0.78
		var sh := 210.0 + float((i * 67) % 165)
		var sw := 125.0 + float((i * 23) % 35)
		if sx + sw < visible_left or sx > visible_right:
			continue
		draw_rect(Rect2(sx, ground_y - sh, sw, sh), far_col, true)
		if i % 3 == 0:
			draw_line(Vector2(sx + sw * 0.5, ground_y - sh), Vector2(sx + sw * 0.5, ground_y - sh - 46.0), far_col, 3.0)

	# Mid-ground silhouette buildings (parallax 0.55x)
	var mid_b_col := Color(0.18, 0.21, 0.31).lerp(Color(0.28, 0.18, 0.28), warm_amt * 0.45).darkened(night_amt * 0.42)
	for i in range(32):
		var mx := -120.0 + float(i) * 230.0 + cam_delta * 0.45
		var mh := 290.0 + float((i * 83) % 140)
		var mw := 175.0
		if mx + mw < visible_left or mx > visible_right:
			continue
		draw_rect(Rect2(mx, ground_y - mh, mw, mh), mid_b_col, true)
		draw_rect(Rect2(mx, ground_y - mh, mw, mh), Color(0, 0, 0, 0.25), false, 1.5)
		if i % 2 == 1:
			var tx := mx + mw * 0.62
			var ty := ground_y - mh
			draw_line(Vector2(tx - 10, ty), Vector2(tx - 6, ty - 24), mid_b_col, 3.0)
			draw_line(Vector2(tx + 10, ty), Vector2(tx + 6, ty - 24), mid_b_col, 3.0)
			draw_rect(Rect2(tx - 15, ty - 52, 30, 28), mid_b_col.lightened(0.08), true)

	# Foreground detailed buildings
	var shade_tint := Color.WHITE.lerp(Color(1.0, 0.82, 0.72), warm_amt * 0.5).lerp(Color(0.45, 0.52, 0.72), night_amt * 0.85)
	for idx in range(BUILDINGS_FG.size()):
		var b: Dictionary = BUILDINGS_FG[idx]
		var bx: float = b["x"]
		var bw: float = b["w"]
		var bh: float = b["h"]
		if bx + bw < visible_left or bx > visible_right:
			continue
		var by := ground_y - bh
		var col := (b["col"] as Color) * shade_tint
		var trim := (b["trim"] as Color) * shade_tint

		draw_rect(Rect2(bx, by, bw, bh), col, true)
		draw_rect(Rect2(bx + bw - 26.0, by, 26.0, bh), col.darkened(0.24), true)
		draw_rect(Rect2(bx, by, bw, bh), outline, false, 2.0)

		draw_rect(Rect2(bx - 5.0, by - 12.0, bw + 10.0, 14.0), trim, true)
		draw_rect(Rect2(bx - 5.0, by - 12.0, bw + 10.0, 14.0), outline, false, 2.0)
		draw_rect(Rect2(bx + 24.0, by - 32.0, 42.0, 20.0), trim.lightened(0.1), true)
		draw_rect(Rect2(bx + 24.0, by - 32.0, 42.0, 20.0), outline, false, 1.8)

		var cols := int((bw - 52.0) / 48.0)
		var rows := int((bh - 95.0) / 52.0)
		var window_glow := clampf(night_amt * 1.15 + warm_amt * 0.4, 0.08, 1.0)
		for r in range(rows):
			for c in range(cols):
				var wx := bx + 24.0 + float(c) * 48.0
				var wy := by + 26.0 + float(r) * 52.0
				var is_lit := ((r * 7 + c * 5 + idx * 3) % 5) < 2
				var dark_win := Color(0.09, 0.12, 0.18) * shade_tint
				var lit_col := Color(1.0, 0.86, 0.42) if (r + c) % 3 != 0 else Color(0.58, 0.9, 1.0)
				var wcol := dark_win.lerp(lit_col, window_glow) if is_lit else dark_win
				draw_rect(Rect2(wx, wy, 26.0, 34.0), wcol, true)
				draw_rect(Rect2(wx, wy, 26.0, 34.0), outline, false, 1.6)
				draw_rect(Rect2(wx - 2.0, wy + 33.0, 30.0, 4.0), trim, true)

		if b["fire_escape"]:
			for fl in range(1, rows - 1, 2):
				var fy := by + 26.0 + float(fl) * 52.0 + 34.0
				draw_line(Vector2(bx + 14.0, fy), Vector2(bx + 96.0, fy), outline, 3.0)
				draw_line(Vector2(bx + 14.0, fy - 10.0), Vector2(bx + 96.0, fy - 10.0), outline, 2.0)
				draw_line(Vector2(bx + 32.0, fy), Vector2(bx + 76.0, fy + 52.0), outline, 2.5)

	# The Daily Bugle screen is painted onto a fixed foreground facade in world space.
	_draw_daily_bugle_billboard()

	# Sidewalk & road
	var sidewalk_col := Color(0.46, 0.48, 0.54) * shade_tint
	var road_col := Color(0.14, 0.15, 0.19) * shade_tint
	draw_rect(Rect2(x_min, 566.0, width, 18.0), sidewalk_col, true)
	draw_line(Vector2(x_min, 566.0), Vector2(x_min + width, 566.0), outline, 2.0)
	draw_rect(Rect2(x_min, 584.0, width, 180.0), road_col, true)
	draw_line(Vector2(x_min, 584.0), Vector2(x_min + width, 584.0), outline, 2.5)

	var puddle_col := mid_col.lerp(low_col, 0.5)
	puddle_col.a = 0.45
	for px in [510.0, 1290.0, 1840.0, 2660.0, 3420.0, 4180.0, 4940.0, 5700.0, 6460.0, 7100.0]:
		if px < visible_left - 50.0 or px > visible_right + 50.0:
			continue
		_draw_ellipse(Vector2(px, 622.0), 46.0, 7.5, puddle_col)

	var stripe_col := Color(0.92, 0.74, 0.18) * shade_tint
	for lx in range(-200, 7400, 130):
		if float(lx) + 72.0 < visible_left or float(lx) > visible_right:
			continue
		draw_rect(Rect2(float(lx), 648.0, 72.0, 8.0), stripe_col, true)

	# Streetlamps + glowing night cones
	var lamp_glow := clampf(night_amt * 1.15 + warm_amt * 0.35, 0.0, 1.0)
	for lamp_x in [270.0, 1080.0, 1790.0, 2580.0, 3400.0, 4220.0, 5040.0, 5860.0, 6680.0]:
		if lamp_x < visible_left - 110.0 or lamp_x > visible_right + 110.0:
			continue
		draw_line(Vector2(lamp_x, 566), Vector2(lamp_x, 342), outline, 7.0)
		draw_line(Vector2(lamp_x, 566), Vector2(lamp_x, 342), Color(0.22, 0.25, 0.3), 4.5)
		draw_line(Vector2(lamp_x, 345), Vector2(lamp_x + 20, 340), outline, 5.0)
		if lamp_glow > 0.08:
			var cone := PackedVector2Array([
				Vector2(lamp_x + 18, 346),
				Vector2(lamp_x - 62, 584),
				Vector2(lamp_x + 102, 584),
			])
			draw_polygon(cone, PackedColorArray([
				Color(1.0, 0.88, 0.45, 0.28 * lamp_glow),
				Color(1.0, 0.85, 0.4, 0.02 * lamp_glow),
				Color(1.0, 0.85, 0.4, 0.02 * lamp_glow),
			]))
			draw_circle(Vector2(lamp_x + 20, 344), 22.0, Color(1.0, 0.9, 0.45, 0.32 * lamp_glow))
		draw_circle(Vector2(lamp_x + 20, 344), 8.5, outline)
		draw_circle(Vector2(lamp_x + 20, 344), 6.0, Color(0.75, 0.75, 0.65).lerp(Color(1.0, 0.95, 0.55), lamp_glow))

	for taxi_x in [880.0, 2700.0, 4540.0, 6380.0]:
		if taxi_x >= visible_left - 200.0 and taxi_x <= visible_right + 200.0:
			_draw_taxi(Vector2(taxi_x, 552), shade_tint, lamp_glow, outline)
	for dumpster_x in [1460.0, 3300.0, 5140.0, 6980.0]:
		if dumpster_x >= visible_left - 90.0 and dumpster_x <= visible_right + 90.0:
			_draw_dumpster(Vector2(dumpster_x, 543), shade_tint, outline)

	for grp in ["player", "enemies", "props", "pedestrians"]:
		for n in get_tree().get_nodes_in_group(grp):
			if is_instance_valid(n):
				if absf(n.global_position.x - cam_x) > 760.0:
					continue
				var shadow_y := 582.0
				if n.global_position.y < 570.0 and absf(n.global_position.x - 880.0) < 90.0:
					shadow_y = 524.0
				elif n.global_position.y < 570.0 and absf(n.global_position.x - 1460.0) < 65.0:
					shadow_y = 506.0
				var h_above := maxf(0.0, shadow_y - n.global_position.y)
				var s := clampf(1.0 - h_above / 380.0, 0.35, 1.0)
				_draw_ellipse(Vector2(n.global_position.x, shadow_y), 26.0 * s, 7.5 * s, Color(0, 0, 0, 0.36))



func _draw_daily_bugle_billboard() -> void:
	var rect := DAILY_BUGLE_BILLBOARD_LOCAL_RECT
	var pulse := 0.5 + 0.5 * sin(_clock * 2.1)
	var ink := Color(0.012, 0.019, 0.035, 1.0)
	var screen := Color(0.018, 0.043, 0.078, 1.0)
	var red := Color(0.88, 0.12, 0.17, 1.0)
	var cyan := Color(0.40, 0.87, 1.0, 1.0)
	draw_rect(rect.grow(7.0), Color(1.0, 0.12, 0.16, 0.08 + pulse * 0.05), true)
	draw_rect(rect, ink, true)
	draw_rect(rect, Color(0.62, 0.72, 0.83), false, 4.0)
	draw_rect(Rect2(rect.position + Vector2(5.0, 5.0), rect.size - Vector2(10.0, 10.0)), screen, true)
	var header := Rect2(rect.position + Vector2(6.0, 6.0), Vector2(rect.size.x - 12.0, 30.0))
	draw_rect(header, red, true)
	draw_string(RUBIK_FONT, header.position + Vector2(10.0, 22.0), "DAILY BUGLE", HORIZONTAL_ALIGNMENT_LEFT, 160.0, 20, Color.WHITE)
	draw_string(RUBIK_FONT, header.position + Vector2(190.0, 20.0), "LIVE  *", HORIZONTAL_ALIGNMENT_LEFT, 76.0, 11, Color(1.0, 0.95, 0.82))
	var copy_origin := rect.position + Vector2(15.0, 57.0)
	draw_string(RUBIK_FONT, copy_origin, "JAMESON:", HORIZONTAL_ALIGNMENT_LEFT, 160.0, 12, Color(1.0, 0.63, 0.50))
	draw_string(RUBIK_FONT, copy_origin + Vector2(0.0, 25.0), "SPIDER-MAN:", HORIZONTAL_ALIGNMENT_LEFT, 170.0, 17, Color(0.96, 0.98, 1.0))
	draw_string(RUBIK_FONT, copy_origin + Vector2(0.0, 45.0), "HERO OR MENACE?", HORIZONTAL_ALIGNMENT_LEFT, 177.0, 15, Color(1.0, 0.84, 0.38))
	draw_line(copy_origin + Vector2(0.0, 58.0), copy_origin + Vector2(168.0, 58.0), Color(0.37, 0.77, 0.91, 0.52), 2.0)
	draw_string(RUBIK_FONT, copy_origin + Vector2(0.0, 75.0), "ДЖЕЙ ДЖЕЙ ДЖЕЙ", HORIZONTAL_ALIGNMENT_LEFT, 180.0, 12, Color.WHITE)
	var portrait := Rect2(rect.position + Vector2(205.0, 42.0), Vector2(72.0, 119.0))
	draw_rect(portrait, Color(0.07, 0.11, 0.17), true)
	draw_rect(portrait, Color(0.36, 0.72, 0.87, 0.70), false, 2.0)
	var head := portrait.position + Vector2(36.0 + sin(_clock * 1.7) * 2.4, 43.0 + sin(_clock * 2.8) * 1.4)
	var jaw_open := 2.5 + absf(sin(_clock * 5.2)) * 7.0
	draw_set_transform(head, sin(_clock * 1.45) * 0.055, Vector2.ONE)
	draw_rect(Rect2(-10.0, 24.0, 20.0, 28.0), Color(0.75, 0.51, 0.40), true)
	draw_polygon(PackedVector2Array([Vector2(-31.0, 67.0), Vector2(-25.0, 44.0), Vector2(-10.0, 34.0), Vector2(10.0, 34.0), Vector2(26.0, 44.0), Vector2(32.0, 67.0)]), PackedColorArray([Color(0.12, 0.17, 0.25)]))
	draw_polygon(PackedVector2Array([Vector2(-11.0, 35.0), Vector2(0.0, 48.0), Vector2(11.0, 35.0), Vector2(5.0, 68.0), Vector2(-5.0, 68.0)]), PackedColorArray([Color(0.91, 0.92, 0.88)]))
	draw_polygon(PackedVector2Array([Vector2(-4.0, 47.0), Vector2(4.0, 47.0), Vector2(2.0, 69.0), Vector2(-2.0, 69.0)]), PackedColorArray([red]))
	draw_circle(Vector2(-23.0, -2.0), 6.0, Color(0.76, 0.51, 0.39))
	draw_circle(Vector2(23.0, -2.0), 6.0, Color(0.76, 0.51, 0.39))
	draw_circle(Vector2.ZERO, 25.0, Color(0.91, 0.69, 0.53))
	draw_polygon(PackedVector2Array([Vector2(-25.0, -8.0), Vector2(-26.0, -28.0), Vector2(-10.0, -34.0), Vector2(2.0, -31.0), Vector2(15.0, -34.0), Vector2(27.0, -20.0), Vector2(22.0, -9.0), Vector2(11.0, -17.0), Vector2(-3.0, -14.0)]), PackedColorArray([Color(0.76, 0.81, 0.84)]))
	draw_line(Vector2(-16.0, -6.0), Vector2(-5.0, -8.0), Color(0.24, 0.17, 0.16), 2.2)
	draw_line(Vector2(5.0, -8.0), Vector2(16.0, -6.0), Color(0.24, 0.17, 0.16), 2.2)
	draw_circle(Vector2(-10.0, -2.0), 2.0, ink)
	draw_circle(Vector2(10.0, -2.0), 2.0, ink)
	draw_line(Vector2(0.0, -1.0), Vector2(-2.0, 9.0), Color(0.61, 0.39, 0.32), 1.5)
	draw_rect(Rect2(-8.0, 13.0, 16.0, jaw_open), ink, true)
	draw_line(Vector2(-5.0, 13.0), Vector2(5.0, 13.0), Color(0.96, 0.79, 0.73), 1.2)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for bar in range(5):
		var bar_height := 5.0 + absf(sin(_clock * 7.0 + float(bar) * 0.8)) * 12.0
		var bar_x := rect.position.x + 184.0 + float(bar) * 3.0
		draw_rect(Rect2(bar_x, rect.end.y - 27.0 - bar_height, 2.0, bar_height), Color(cyan.r, cyan.g, cyan.b, 0.60 + pulse * 0.36), true)
	draw_string(RUBIK_FONT, rect.position + Vector2(13.0, rect.size.y - 13.0), "BREAKING NEWS  /  NEW YORK", HORIZONTAL_ALIGNMENT_LEFT, 173.0, 9, Color(0.54, 0.78, 0.89))


func _draw_taxi(pos: Vector2, tint: Color, glow: float, outline: Color) -> void:
	var cab := Color(0.95, 0.74, 0.08) * tint
	var cab_dark := Color(0.78, 0.56, 0.04) * tint
	var body := Rect2(pos.x - 90, pos.y - 28, 180, 52)
	var roof := PackedVector2Array([
		Vector2(pos.x - 52, pos.y - 28),
		Vector2(pos.x - 36, pos.y - 54),
		Vector2(pos.x + 34, pos.y - 54),
		Vector2(pos.x + 54, pos.y - 28),
	])
	draw_rect(body, cab, true)
	draw_rect(Rect2(pos.x - 90, pos.y + 8, 180, 16), cab_dark, true)
	draw_rect(body, outline, false, 2.2)
	draw_polygon(roof, PackedColorArray([cab]))
	draw_polyline(PackedVector2Array([roof[0], roof[1], roof[2], roof[3]]), outline, 2.2)

	var win_col := Color(0.55, 0.82, 0.94) * tint
	var w1 := PackedVector2Array([
		Vector2(pos.x - 42, pos.y - 30),
		Vector2(pos.x - 30, pos.y - 48),
		Vector2(pos.x - 2, pos.y - 48),
		Vector2(pos.x - 2, pos.y - 30),
	])
	var w2 := PackedVector2Array([
		Vector2(pos.x + 4, pos.y - 30),
		Vector2(pos.x + 4, pos.y - 48),
		Vector2(pos.x + 28, pos.y - 48),
		Vector2(pos.x + 44, pos.y - 30),
	])
	draw_polygon(w1, PackedColorArray([win_col]))
	draw_polygon(w2, PackedColorArray([win_col]))
	draw_rect(Rect2(pos.x - 10, pos.y - 62, 20, 8), Color(1.0, 0.92, 0.35), true)

	for i in range(9):
		var col := Color.BLACK if i % 2 == 0 else Color.WHITE
		draw_rect(Rect2(pos.x - 74 + float(i) * 16.0, pos.y - 4, 16, 7), col, true)

	if glow > 0.12:
		var beam := PackedVector2Array([
			Vector2(pos.x + 90, pos.y - 10),
			Vector2(pos.x + 260, pos.y - 32),
			Vector2(pos.x + 260, pos.y + 32),
		])
		draw_polygon(beam, PackedColorArray([
			Color(1.0, 0.95, 0.65, 0.32 * glow),
			Color(1.0, 0.95, 0.65, 0.0),
			Color(1.0, 0.95, 0.65, 0.0),
		]))
		draw_circle(Vector2(pos.x - 89, pos.y - 6), 5.0, Color(1.0, 0.15, 0.15, 0.85 * glow))

	for wx in [pos.x - 52, pos.x + 52]:
		draw_circle(Vector2(wx, pos.y + 24), 17.0, Color(0.1, 0.1, 0.12))
		draw_circle(Vector2(wx, pos.y + 24), 8.0, Color(0.68, 0.72, 0.78) * tint)


func _draw_dumpster(pos: Vector2, tint: Color, outline: Color) -> void:
	var green := Color(0.14, 0.5, 0.26) * tint
	var dark := Color(0.08, 0.32, 0.16) * tint
	var r := Rect2(pos.x - 65, pos.y - 37, 130, 74)
	draw_rect(r, green, true)
	draw_rect(Rect2(pos.x - 65, pos.y + 12, 130, 25), dark, true)
	draw_rect(r, outline, false, 2.2)
	draw_rect(Rect2(pos.x - 69, pos.y - 44, 138, 12), Color(0.14, 0.18, 0.16) * tint, true)
	draw_rect(Rect2(pos.x - 69, pos.y - 44, 138, 12), outline, false, 2.0)
	for i in range(4):
		var rx := pos.x - 44 + float(i) * 29.0
		draw_line(Vector2(rx, pos.y - 24), Vector2(rx, pos.y + 26), dark, 4.0)


func _draw_ellipse(pos: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(14):
		var a := float(i) * TAU / 14.0
		pts.append(pos + Vector2(cos(a) * rx, sin(a) * ry))
	draw_polygon(pts, PackedColorArray([col]))
