extends Node2D

var _pulse: float = 0.0
var _pipe_damage: Array[float] = [0.0, 0.0, 0.0, 0.0]
var _vent_broken: Array[bool] = [false, false, false, false]
var _impact_flash: Array[float] = [0.0, 0.0, 0.0, 0.0]


func _ready() -> void:
	z_index = -8
	queue_redraw()


func _process(delta: float) -> void:
	_pulse += delta
	for i in range(_impact_flash.size()):
		_impact_flash[i] = maxf(0.0, _impact_flash[i] - delta)
	queue_redraw()


func damage_near(world_x: float, impact: float = 1.0) -> int:
	var pipe_x := [210.0, 420.0, 1980.0, 2180.0]
	var nearest := -1
	var nearest_distance := 230.0
	for i in range(pipe_x.size()):
		if _vent_broken[i]:
			continue
		var distance := absf(world_x - float(pipe_x[i]))
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = i
	if nearest < 0:
		return -1
	_pipe_damage[nearest] += maxf(0.35, impact)
	_impact_flash[nearest] = 0.42
	if _pipe_damage[nearest] >= 1.0:
		_vent_broken[nearest] = true
	queue_redraw()
	return nearest


func _draw() -> void:
	var ink := Color(0.035, 0.045, 0.075)
	var navy := Color(0.055, 0.085, 0.15)
	var steel := Color(0.19, 0.25, 0.34)
	var light_blue := Color(0.32, 0.8, 0.95)
	var pulse := 0.55 + 0.45 * sin(_pulse * 3.4)

	draw_rect(Rect2(0, 0, 2400, 720), ink, true)
	for i in range(9):
		var t := float(i) / 8.0
		var col := navy.lerp(Color(0.19, 0.19, 0.3), t * 0.7)
		draw_rect(Rect2(0, float(i) * 72.0, 2400, 74.0), col, true)

	# Night skyline beyond the Oscorp roof.
	for i in range(18):
		var x := float(i) * 142.0 - 30.0
		var h := 170.0 + float((i * 61) % 210)
		draw_rect(Rect2(x, 565.0 - h, 116.0, h), Color(0.035, 0.05, 0.09), true)
		for r in range(3):
			for c in range(2):
				var wx := x + 18.0 + float(c) * 43.0
				var wy := 580.0 - h + 28.0 + float(r) * 38.0
				draw_rect(Rect2(wx, wy, 17.0, 22.0), Color(0.35, 0.53, 0.67, 0.24 + 0.12 * pulse), true)

	# Large Oscorp laboratory tower.
	draw_rect(Rect2(610.0, 92.0, 1180.0, 470.0), Color(0.08, 0.12, 0.19), true)
	draw_rect(Rect2(610.0, 92.0, 1180.0, 470.0), ink, false, 7.0)
	draw_rect(Rect2(628.0, 112.0, 1144.0, 15.0), Color(0.18, 0.29, 0.39), true)
	draw_rect(Rect2(628.0, 536.0, 1144.0, 14.0), Color(0.18, 0.29, 0.39), true)

	for c in range(15):
		var wx := 652.0 + float(c) * 75.0
		draw_rect(Rect2(wx, 158.0, 43.0, 284.0), Color(0.06, 0.1, 0.17), true)
		draw_rect(Rect2(wx + 4.0, 165.0, 35.0, 260.0), Color(0.17, 0.35, 0.48, 0.45 + 0.08 * pulse), true)
		draw_line(Vector2(wx + 4.0, 292.0), Vector2(wx + 39.0, 292.0), Color(0.4, 0.75, 0.88, 0.5), 2.0)
	for x in [640.0, 890.0, 1140.0, 1390.0, 1640.0]:
		draw_rect(Rect2(x, 142.0, 12.0, 350.0), Color(0.23, 0.3, 0.4), true)
		draw_circle(Vector2(x + 6.0, 148.0), 8.0, Color(0.25, 0.82, 0.95, pulse))

	# Glowing Oscorp emblem and lab equipment.
	draw_circle(Vector2(1200.0, 245.0), 106.0, Color(0.1, 0.6, 0.82, 0.08))
	draw_arc(Vector2(1200.0, 245.0), 82.0, 0.0, TAU, 64, Color(0.2, 0.8, 0.95, 0.72), 6.0)
	draw_arc(Vector2(1200.0, 245.0), 59.0, 0.0, TAU, 64, Color(0.2, 0.8, 0.95, 0.38), 3.0)
	draw_line(Vector2(1150.0, 245.0), Vector2(1250.0, 245.0), light_blue, 5.0)
	draw_line(Vector2(1200.0, 195.0), Vector2(1200.0, 295.0), light_blue, 5.0)
	if ThemeDB.fallback_font:
		draw_string(ThemeDB.fallback_font, Vector2(1090.0, 385.0), "OSCORP", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 44, Color(0.52, 0.78, 0.88, 0.68))

	# Pipes, aerials and roof machinery.
	for i in range(4):
		var pipe_x: float = [210.0, 420.0, 1980.0, 2180.0][i]
		if _vent_broken[i]:
			draw_line(Vector2(pipe_x + 2.0, 550.0), Vector2(pipe_x + 22.0, 506.0), Color(0.31, 0.39, 0.48), 9.0)
			draw_line(Vector2(pipe_x + 22.0, 506.0), Vector2(pipe_x + 42.0, 526.0), Color(0.31, 0.39, 0.48), 8.0)
			draw_circle(Vector2(pipe_x + 24.0, 498.0), 8.0 + _impact_flash[i] * 8.0, Color(0.96, 0.56, 0.24, 0.18 + _impact_flash[i] * 0.5))
		else:
			draw_rect(Rect2(pipe_x, 430.0, 34.0, 136.0), Color(0.12, 0.17, 0.24), true)
			draw_rect(Rect2(pipe_x - 9.0, 428.0, 52.0, 12.0), Color(0.35, 0.43, 0.51), true)
			draw_line(Vector2(pipe_x + 17.0, 438.0), Vector2(pipe_x + 17.0, 562.0), Color(0.48, 0.58, 0.66), 3.0)
			if _impact_flash[i] > 0.0:
				draw_circle(Vector2(pipe_x + 17.0, 494.0), 10.0 + _impact_flash[i] * 10.0, Color(1.0, 0.78, 0.3, _impact_flash[i]))
	for vent_x in [80.0, 520.0, 1840.0, 2240.0]:
		draw_rect(Rect2(vent_x - 54.0, 512.0, 108.0, 54.0), Color(0.16, 0.21, 0.28), true)
		draw_rect(Rect2(vent_x - 54.0, 512.0, 108.0, 54.0), ink, false, 3.0)
		for i in range(5):
			draw_line(Vector2(vent_x - 43.0 + float(i) * 21.0, 520.0), Vector2(vent_x - 43.0 + float(i) * 21.0, 558.0), Color(0.4, 0.48, 0.56), 3.0)

	# Rooftop floor and comic-style hazard striping.
	draw_rect(Rect2(0, 566.0, 2400.0, 154.0), Color(0.12, 0.14, 0.18), true)
	draw_line(Vector2(0.0, 566.0), Vector2(2400.0, 566.0), Color(0.5, 0.59, 0.65), 5.0)
	draw_rect(Rect2(0.0, 583.0, 2400.0, 7.0), Color(0.04, 0.055, 0.075), true)
	for x in range(0, 2400, 110):
		draw_line(Vector2(float(x), 610.0), Vector2(float(x + 46), 610.0), Color(0.38, 0.43, 0.48, 0.5), 3.0)
		draw_line(Vector2(float(x), 698.0), Vector2(float(x + 46), 698.0), Color(0.38, 0.43, 0.48, 0.3), 3.0)
	for x in [300.0, 2080.0]:
		draw_rect(Rect2(x, 548.0, 140.0, 18.0), Color(0.76, 0.48, 0.12), true)
		for i in range(5):
			draw_line(Vector2(x + float(i) * 30.0, 548.0), Vector2(x + float(i) * 30.0 + 18.0, 566.0), ink, 5.0)
