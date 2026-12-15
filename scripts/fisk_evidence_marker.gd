extends Node2D

var collected := false
var pulse := 0.0

func _ready() -> void:
	add_to_group("fisk_evidence")
	z_index = 12

func _process(delta: float) -> void:
	pulse += delta
	queue_redraw()

func is_near(player: CharacterBody2D) -> bool:
	return not collected and is_instance_valid(player) and global_position.distance_to(player.global_position + Vector2(0.0, -38.0)) <= 104.0

func collect() -> bool:
	if collected:
		return false
	collected = true
	queue_redraw()
	return true

func is_collected() -> bool:
	return collected

func _draw() -> void:
	if collected:
		draw_circle(Vector2.ZERO, 27.0, Color(0.31, 0.92, 0.72, 0.09))
		draw_arc(Vector2.ZERO, 25.0, 0.0, TAU, 30, Color(0.38, 0.92, 0.76, 0.3), 2.0)
		return
	var glow := 0.25 + 0.12 * sin(pulse * 3.8)
	draw_circle(Vector2.ZERO, 36.0, Color(0.33, 0.94, 0.75, glow * 0.25))
	draw_rect(Rect2(-22.0, -14.0, 44.0, 28.0), Color(0.08, 0.15, 0.17))
	draw_rect(Rect2(-22.0, -14.0, 44.0, 28.0), Color(0.54, 0.90, 0.77), false, 2.0)
	draw_rect(Rect2(-16.0, -8.0, 31.0, 4.0), Color(0.73, 0.85, 0.75))
	draw_line(Vector2(-15.0, 1.0), Vector2(14.0, 1.0), Color(0.50, 0.69, 0.69), 2.0)
	draw_line(Vector2(-15.0, 7.0), Vector2(9.0, 7.0), Color(0.50, 0.69, 0.69), 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(-7.0, -22.0), "EVIDENCE", HORIZONTAL_ALIGNMENT_LEFT, 120.0, 10, Color(0.69, 1.0, 0.84))
	draw_circle(Vector2(0.0, -34.0), 3.5 + glow * 3.0, Color(0.64, 1.0, 0.82))
