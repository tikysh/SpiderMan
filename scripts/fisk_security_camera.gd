extends Node2D

signal disabled(camera: Node2D)

var target_player: CharacterBody2D = null
var is_dead := false
var scan_phase := 0.0
var disabled_timer := 0.0
var is_disabled := false
var radius := 620.0
var _blink := 0.0

func _ready() -> void:
	z_index = 8
	add_to_group("enemies")
	add_to_group("fisk_cameras")
	scan_phase = randf() * TAU
	queue_redraw()

func _process(delta: float) -> void:
	scan_phase += delta * 0.82
	_blink += delta
	if disabled_timer > 0.0:
		disabled_timer = maxf(0.0, disabled_timer - delta)
		if disabled_timer <= 0.0:
			is_disabled = false
	queue_redraw()

func is_webbed() -> bool:
	return is_disabled

func is_winding_up() -> bool:
	return not is_disabled

func apply_web(duration: float, _symbiote: bool = false) -> void:
	if is_disabled:
		disabled_timer = maxf(disabled_timer, duration)
		return
	is_disabled = true
	disabled_timer = maxf(2.5, duration * 2.4)
	disabled.emit(self)
	queue_redraw()

func take_hit(_amount: int, _knockback: Vector2, _heavy: bool = false) -> void:
	apply_web(4.0)

func is_player_detected(player: CharacterBody2D) -> bool:
	if is_disabled or not is_instance_valid(player) or player.is_dead:
		return false
	var to_player := player.global_position + Vector2(0.0, -45.0) - global_position
	if to_player.length() > radius:
		return false
	var heading := PI * 0.5 + sin(scan_phase) * 0.72
	var target_angle := atan2(to_player.y, to_player.x)
	var angular_error := absf(wrapf(target_angle - heading, -PI, PI))
	return angular_error <= 0.54

func _draw() -> void:
	var lens_color := Color(0.32, 0.92, 1.0) if is_disabled else Color(1.0, 0.24, 0.16)
	var heading := PI * 0.5 + sin(scan_phase) * 0.72
	if not is_disabled:
		var beam := PackedVector2Array([
			Vector2.ZERO,
			Vector2(cos(heading - 0.25), sin(heading - 0.25)) * radius,
			Vector2(cos(heading + 0.25), sin(heading + 0.25)) * radius
		])
		draw_colored_polygon(beam, Color(1.0, 0.24, 0.13, 0.055))
		draw_line(Vector2.ZERO, Vector2(cos(heading), sin(heading)) * 220.0, Color(1.0, 0.25, 0.15, 0.18), 1.5)
	draw_rect(Rect2(-27.0, -19.0, 54.0, 38.0), Color(0.07, 0.10, 0.13))
	draw_rect(Rect2(-27.0, -19.0, 54.0, 38.0), Color(0.42, 0.54, 0.58), false, 3.0)
	draw_rect(Rect2(-18.0, -12.0, 36.0, 24.0), Color(0.025, 0.045, 0.060))
	draw_circle(Vector2(0.0, 0.0), 8.0, lens_color.lightened(0.12 * sin(_blink * 5.0)))
	draw_circle(Vector2.ZERO, 3.0, Color.WHITE)
	draw_line(Vector2(-8.0, 19.0), Vector2(8.0, 19.0), Color(0.65, 0.73, 0.74), 3.0)
	draw_line(Vector2(0.0, 19.0), Vector2(0.0, 31.0), Color(0.43, 0.53, 0.55), 4.0)
	if is_disabled:
		draw_line(Vector2(-21.0, -14.0), Vector2(21.0, 14.0), Color(0.42, 0.88, 1.0), 4.0)
		draw_line(Vector2(-21.0, 14.0), Vector2(21.0, -14.0), Color(0.42, 0.88, 1.0), 4.0)
