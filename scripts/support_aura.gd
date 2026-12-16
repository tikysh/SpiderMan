extends Node2D

var _pulse := 0.0


func _process(delta: float) -> void:
	_pulse += delta
	queue_redraw()


func _draw() -> void:
	var alpha := 0.26 + 0.22 * (0.5 + 0.5 * sin(_pulse * 6.0))
	var cyan := Color(0.32, 0.92, 1.0, alpha)
	for index in range(6):
		var angle := TAU * float(index) / 6.0 + _pulse * 0.18
		var point := Vector2(cos(angle) * 34.0, sin(angle) * 26.0)
		draw_circle(point, 3.0, cyan)
	draw_arc(Vector2.ZERO, 34.0, 0.0, TAU, 28, Color(0.34, 0.94, 1.0, alpha * 0.82), 2.0)
	draw_line(Vector2(-7.0, 0.0), Vector2(7.0, 0.0), cyan, 2.0)
	draw_line(Vector2(0.0, -7.0), Vector2(0.0, 7.0), cyan, 2.0)
