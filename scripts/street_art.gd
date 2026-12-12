extends Node2D

const BUILDINGS := [
	{"x": 35.0, "w": 270.0, "h": 420.0, "col": Color(0.22, 0.26, 0.44), "lit": Color(1.0, 0.88, 0.35)},
	{"x": 345.0, "w": 330.0, "h": 490.0, "col": Color(0.35, 0.21, 0.38), "lit": Color(0.98, 0.72, 0.32)},
	{"x": 720.0, "w": 360.0, "h": 405.0, "col": Color(0.18, 0.34, 0.46), "lit": Color(0.65, 0.92, 1.0)},
	{"x": 1130.0, "w": 370.0, "h": 470.0, "col": Color(0.3, 0.24, 0.45), "lit": Color(1.0, 0.88, 0.35)},
	{"x": 1560.0, "w": 310.0, "h": 430.0, "col": Color(0.22, 0.31, 0.4), "lit": Color(0.7, 0.95, 1.0)},
	{"x": 1915.0, "w": 265.0, "h": 485.0, "col": Color(0.36, 0.23, 0.33), "lit": Color(1.0, 0.82, 0.35)},
]


func _ready() -> void:
	z_index = -5
	queue_redraw()


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var ground_y := 580.0
	var outline := Color.BLACK

	# Sky bands
	draw_rect(Rect2(0, 0, 2200, 220), Color(0.18, 0.54, 0.94), true)
	draw_rect(Rect2(0, 220, 2200, 190), Color(0.28, 0.65, 0.97), true)
	draw_rect(Rect2(0, 410, 2200, 170), Color(0.45, 0.76, 0.98), true)

	# Comic clouds
	for cx in [180.0, 560.0, 990.0, 1410.0, 1880.0]:
		var cy := 82.0 + fmod(cx * 0.13, 55.0)
		_draw_cloud(Vector2(cx, cy))

	# Distant skyline silhouettes
	for i in range(12):
		var sx := float(i) * 195.0 - 20.0
		var sh := 230.0 + float((i * 53) % 130)
		draw_rect(Rect2(sx, ground_y - sh, 150.0, sh), Color(0.17, 0.32, 0.55, 0.6), true)

	# Foreground buildings with cornices and windows
	for idx in range(BUILDINGS.size()):
		var b: Dictionary = BUILDINGS[idx]
		var bx: float = b["x"]
		var bw: float = b["w"]
		var bh: float = b["h"]
		var by := ground_y - bh
		var col: Color = b["col"]
		var lit: Color = b["lit"]

		draw_rect(Rect2(bx, by, bw, bh), col, true)
		draw_rect(Rect2(bx, by, bw, bh), outline, false, 3.5)
		draw_rect(Rect2(bx - 6.0, by - 12.0, bw + 12.0, 16.0), col.darkened(0.2), true)
		draw_rect(Rect2(bx - 6.0, by - 12.0, bw + 12.0, 16.0), outline, false, 3.0)

		var cols := int((bw - 40.0) / 48.0)
		var rows := int((bh - 90.0) / 52.0)
		for r in range(rows):
			for c in range(cols):
				var wx := bx + 28.0 + float(c) * 48.0
				var wy := by + 26.0 + float(r) * 52.0
				var is_lit := ((r * 7 + c * 3 + idx) % 5) < 2
				var wcol := lit if is_lit else col.darkened(0.45)
				draw_rect(Rect2(wx, wy, 26, 32), wcol, true)
				draw_rect(Rect2(wx, wy, 26, 32), outline, false, 2.0)

	# Sidewalk, curb & road
	draw_rect(Rect2(0, 566, 2200, 18), Color(0.55, 0.56, 0.62), true)
	draw_line(Vector2(0, 566), Vector2(2200, 566), outline, 3.0)
	draw_rect(Rect2(0, 584, 2200, 136), Color(0.16, 0.17, 0.21), true)
	draw_line(Vector2(0, 584), Vector2(2200, 584), outline, 3.0)

	# Dashed yellow road lines
	for lx in range(30, 2200, 130):
		draw_rect(Rect2(float(lx), 646.0, 72.0, 10.0), Color(0.95, 0.78, 0.16), true)

	# Streetlamps
	for lamp_x in [270.0, 1080.0, 1790.0]:
		draw_line(Vector2(lamp_x, 566), Vector2(lamp_x, 345), outline, 10.0)
		draw_line(Vector2(lamp_x, 566), Vector2(lamp_x, 345), Color(0.24, 0.27, 0.32), 6.0)
		draw_circle(Vector2(lamp_x + 14, 345), 11.0, outline)
		draw_circle(Vector2(lamp_x + 14, 345), 8.0, Color(1.0, 0.94, 0.45))

	# Detailed NYC Yellow Cab at (880, 552)
	_draw_taxi(Vector2(880, 552))
	# Detailed Green Dumpster at (1460, 543)
	_draw_dumpster(Vector2(1460, 543))

	# Ground shadows under player, enemies & props
	for grp in ["player", "enemies", "props"]:
		for n in get_tree().get_nodes_in_group(grp):
			if is_instance_valid(n):
				var h_above := maxf(0.0, 580.0 - n.global_position.y)
				var s := clampf(1.0 - h_above / 380.0, 0.35, 1.0)
				_draw_shadow(Vector2(n.global_position.x, 582.0), 26.0 * s)


func _draw_cloud(c: Vector2) -> void:
	for off in [Vector2(-24, 6), Vector2(24, 6), Vector2(0, -4)]:
		draw_circle(c + off, 24.0, Color.BLACK)
	for off in [Vector2(-24, 6), Vector2(24, 6), Vector2(0, -4)]:
		draw_circle(c + off, 21.0, Color(0.97, 0.98, 1.0))


func _draw_taxi(pos: Vector2) -> void:
	var outline := Color.BLACK
	var body := Rect2(pos.x - 90, pos.y - 28, 180, 56)
	var roof := Rect2(pos.x - 48, pos.y - 54, 92, 26)
	draw_rect(body, Color(0.98, 0.78, 0.08), true)
	draw_rect(body, outline, false, 3.5)
	draw_rect(roof, Color(0.98, 0.84, 0.2), true)
	draw_rect(roof, outline, false, 3.5)
	# Windows
	draw_rect(Rect2(pos.x - 40, pos.y - 48, 34, 18), Color(0.6, 0.88, 0.98), true)
	draw_rect(Rect2(pos.x + 2, pos.y - 48, 34, 18), Color(0.6, 0.88, 0.98), true)
	# Checker stripe
	for i in range(9):
		var col := Color.BLACK if i % 2 == 0 else Color.WHITE
		draw_rect(Rect2(pos.x - 78 + float(i) * 16.0, pos.y - 4, 16, 8), col, true)
	# Wheels
	for wx in [pos.x - 52, pos.x + 52]:
		draw_circle(Vector2(wx, pos.y + 26), 17.0, outline)
		draw_circle(Vector2(wx, pos.y + 26), 7.0, Color(0.75, 0.78, 0.82))


func _draw_dumpster(pos: Vector2) -> void:
	var outline := Color.BLACK
	var r := Rect2(pos.x - 65, pos.y - 37, 130, 74)
	draw_rect(r, Color(0.14, 0.56, 0.28), true)
	draw_rect(r, outline, false, 3.5)
	draw_rect(Rect2(pos.x - 69, pos.y - 44, 138, 12), Color(0.12, 0.2, 0.16), true)
	draw_rect(Rect2(pos.x - 69, pos.y - 44, 138, 12), outline, false, 3.0)
	for i in range(4):
		var rx := pos.x - 44 + float(i) * 29.0
		draw_line(Vector2(rx, pos.y - 24), Vector2(rx, pos.y + 26), Color(0.08, 0.36, 0.18), 4.0)


func _draw_shadow(pos: Vector2, rx: float) -> void:
	var pts := PackedVector2Array()
	for i in range(14):
		var a := float(i) * TAU / 14.0
		pts.append(pos + Vector2(cos(a) * rx, sin(a) * rx * 0.28))
	draw_polygon(pts, PackedColorArray([Color(0, 0, 0, 0.34)]))
