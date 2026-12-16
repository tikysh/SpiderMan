extends Node2D

var progress: float = 0.0
var active: bool = false
var is_boss: bool = false
var _pulse: float = 0.0


func _process(delta: float) -> void:
	_pulse += delta
	queue_redraw()


func _draw() -> void:
	if not active:
		return
	var width := 78.0 if is_boss else 58.0
	var height := 9.0
	var alpha := 0.82 if progress < 0.96 else 0.95 + 0.05 * sin(_pulse * 22.0)
	var ink := Color(0.008, 0.012, 0.025, alpha)
	var fill := Color(0.28, 0.82, 0.95, alpha) if progress < 0.96 else Color(1.0, 0.72, 0.16, alpha)
	var left := -width * 0.5
	draw_rect(Rect2(left - 2.0, -height * 0.5 - 2.0, width + 4.0, height + 4.0), ink, true)
	draw_rect(Rect2(left, -height * 0.5, width, height), Color(0.12, 0.15, 0.22, alpha), true)
	draw_rect(Rect2(left + 1.0, -height * 0.5 + 1.0, (width - 2.0) * clampf(progress, 0.0, 1.0), height - 2.0), fill, true)
	draw_rect(Rect2(left - 2.0, -height * 0.5 - 2.0, width + 4.0, height + 4.0), Color(0.02, 0.03, 0.05, alpha), false, 1.4)
	if ThemeDB.fallback_font:
		var label := "BREAK" if progress >= 0.96 else "STAGGER"
		draw_string(ThemeDB.fallback_font, Vector2(-width * 0.5, -12.0), label, HORIZONTAL_ALIGNMENT_CENTER, width, 9, Color(0.9, 0.96, 1.0, alpha))
