extends Node2D

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var ink := Color(0.008, 0.014, 0.026)
	var concrete := Color(0.045, 0.073, 0.105)
	var panel := Color(0.07, 0.105, 0.14)
	draw_rect(Rect2(-260.0, 560.0, 2420.0, 600.0), concrete, true)
	draw_rect(Rect2(-260.0, 560.0, 2420.0, 9.0), Color(0.34, 0.45, 0.54), true)
	draw_rect(Rect2(-260.0, 570.0, 2420.0, 9.0), ink, true)
	for x in range(-240, 2180, 96):
		draw_rect(Rect2(float(x), 604.0, 82.0, 74.0), panel, false, 2.0)
		draw_line(Vector2(float(x + 10), 612.0), Vector2(float(x + 70), 612.0), Color(0.28, 0.4, 0.49, 0.55), 1.2)
		draw_circle(Vector2(float(x + 8), 670.0), 2.0, Color(0.43, 0.58, 0.68, 0.8))
		draw_circle(Vector2(float(x + 74), 670.0), 2.0, Color(0.43, 0.58, 0.68, 0.8))
	for seam in range(-180, 2140, 240):
		draw_line(Vector2(float(seam), 698.0), Vector2(float(seam + 160), 698.0), Color(0.18, 0.29, 0.39, 0.65), 2.0)
	draw_rect(Rect2(210.0, 552.0, 210.0, 8.0), Color(0.9, 0.58, 0.17), true)
	draw_rect(Rect2(1430.0, 552.0, 210.0, 8.0), Color(0.9, 0.58, 0.17), true)
	for x in range(220, 420, 26):
		draw_line(Vector2(float(x), 552.0), Vector2(float(x + 14), 560.0), ink, 4.0)
	for x in range(1440, 1640, 26):
		draw_line(Vector2(float(x), 552.0), Vector2(float(x + 14), 560.0), ink, 4.0)
	draw_line(Vector2(-250.0, 720.0), Vector2(2150.0, 720.0), Color(0.14, 0.22, 0.31), 3.0)
	var glint := 0.035 + 0.025 * (0.5 + 0.5 * sin(_time * 2.5))
	for puddle_x in [520.0, 1110.0, 1760.0]:
		draw_line(Vector2(puddle_x, 646.0), Vector2(puddle_x + 72.0, 646.0), Color(0.36, 0.76, 0.92, glint * 5.0), 3.0)
