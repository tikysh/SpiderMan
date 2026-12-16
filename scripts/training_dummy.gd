extends Node2D
class_name TrainingDummy

var is_dead: bool = false
var velocity: Vector2 = Vector2.ZERO
var _web_timer := 0.0
var _flash_timer := 0.0
var _hit_count := 0
var _winding_up := false
var _redraw_timer := 0.0


func _ready() -> void:
	add_to_group("enemies")
	z_index = 14
	queue_redraw()


func reset_training_state() -> void:
	is_dead = false
	velocity = Vector2.ZERO
	_web_timer = 0.0
	_flash_timer = 0.0
	_hit_count = 0
	_winding_up = false
	queue_redraw()


func take_hit(_damage: int, knockback: Vector2, _heavy: bool = false) -> void:
	_hit_count += 1
	_flash_timer = 0.16
	velocity = knockback * 0.04
	queue_redraw()


func apply_web(duration: float, _symbiote_web: bool = false) -> void:
	_web_timer = maxf(_web_timer, duration)
	queue_redraw()


func is_webbed() -> bool:
	return _web_timer > 0.0


func is_winding_up() -> bool:
	return _winding_up


func set_winding_up(enabled: bool) -> void:
	_winding_up = enabled
	queue_redraw()


func get_hit_count() -> int:
	return _hit_count


func _process(delta: float) -> void:
	_web_timer = maxf(0.0, _web_timer - delta)
	_flash_timer = maxf(0.0, _flash_timer - delta)
	_redraw_timer -= delta
	if _redraw_timer <= 0.0:
		_redraw_timer = 1.0 / 24.0
		queue_redraw()


func _draw() -> void:
	var ink := Color(0.012, 0.018, 0.03)
	var bag := Color(0.48, 0.12, 0.15)
	var bag_shadow := Color(0.24, 0.055, 0.085)
	var highlight := Color(0.85, 0.34, 0.29)
	if _flash_timer > 0.0:
		highlight = Color(1.0, 0.91, 0.72)
	if _web_timer > 0.0:
		bag = Color(0.36, 0.56, 0.67)
		bag_shadow = Color(0.14, 0.25, 0.36)
		highlight = Color(0.82, 0.94, 1.0)

	draw_ellipse(Vector2(0.0, -1.0), 42.0, 9.0, Color(0.0, 0.0, 0.0, 0.32))
	draw_line(Vector2(0.0, -152.0), Vector2(0.0, -112.0), ink, 7.0)
	draw_line(Vector2(0.0, -151.0), Vector2(0.0, -113.0), Color(0.46, 0.52, 0.58), 2.2)
	draw_circle(Vector2(0.0, -150.0), 5.5, ink)
	draw_circle(Vector2(0.0, -150.0), 2.5, Color(0.67, 0.72, 0.76))

	var silhouette := PackedVector2Array([
		Vector2(-17.0, -116.0), Vector2(17.0, -116.0),
		Vector2(27.0, -101.0), Vector2(25.0, -30.0),
		Vector2(15.0, -15.0), Vector2(-15.0, -15.0),
		Vector2(-25.0, -30.0), Vector2(-27.0, -101.0),
	])
	draw_polygon(silhouette, PackedColorArray([bag]))
	draw_polyline(PackedVector2Array([
		silhouette[0], silhouette[1], silhouette[2], silhouette[3],
		silhouette[4], silhouette[5], silhouette[6], silhouette[7], silhouette[0]
	]), ink, 4.0)
	draw_line(Vector2(-17.0, -110.0), Vector2(-11.0, -24.0), highlight.darkened(0.24), 2.0)
	draw_line(Vector2(17.0, -108.0), Vector2(12.0, -23.0), bag_shadow, 3.0)
	draw_line(Vector2(-22.0, -34.0), Vector2(22.0, -34.0), ink, 2.0)
	draw_line(Vector2(-23.0, -103.0), Vector2(23.0, -103.0), ink, 2.0)
	draw_circle(Vector2(0.0, -70.0), 22.0, bag_shadow)
	draw_circle(Vector2(0.0, -70.0), 17.0, highlight)
	draw_circle(Vector2(0.0, -70.0), 11.5, bag_shadow)
	draw_circle(Vector2(0.0, -70.0), 5.0, Color(1.0, 0.88, 0.72))
	draw_line(Vector2(-10.0, -70.0), Vector2(10.0, -70.0), ink, 1.2)
	draw_line(Vector2(0.0, -80.0), Vector2(0.0, -60.0), ink, 1.2)

	if _web_timer > 0.0:
		for i in range(4):
			var y := -107.0 + float(i) * 24.0
			draw_line(Vector2(-31.0, y), Vector2(31.0, y + 9.0), Color(0.87, 0.95, 1.0, 0.92), 2.4)
			draw_line(Vector2(31.0, y), Vector2(-31.0, y + 9.0), Color(0.87, 0.95, 1.0, 0.92), 2.4)

	if _winding_up:
		var alert := PackedVector2Array([
			Vector2(0.0, -157.0), Vector2(-13.0, -137.0), Vector2(13.0, -137.0)
		])
		draw_polygon(alert, PackedColorArray([Color(1.0, 0.77, 0.19)]))
		draw_polyline(PackedVector2Array([alert[0], alert[1], alert[2], alert[0]]), ink, 2.0)
		draw_line(Vector2(0.0, -151.0), Vector2(0.0, -144.0), ink, 2.0)
		draw_circle(Vector2(0.0, -141.0), 1.3, ink)

	draw_string(ThemeDB.fallback_font, Vector2(-36.0, 20.0), "TRAINING", HORIZONTAL_ALIGNMENT_LEFT, 72.0, 10, Color(0.82, 0.89, 0.95, 0.75))
	draw_string(ThemeDB.fallback_font, Vector2(-8.0, -124.0), str(_hit_count), HORIZONTAL_ALIGNMENT_LEFT, 20.0, 10, Color(0.95, 0.96, 1.0, 0.7))


func draw_ellipse(center: Vector2, radius_x: float, radius_y: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(24):
		var angle := float(i) * TAU / 24.0
		points.append(center + Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
	draw_polygon(points, PackedColorArray([color]))
