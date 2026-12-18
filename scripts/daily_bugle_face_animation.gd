extends Node2D

# This overlay animates only the face on the Daily Bugle broadcast.
# Coordinates use the 276x155 source texture's top-left as the origin.
const EYE_WHITE := Color(0.96, 0.90, 0.80)
const PUPIL := Color(0.10, 0.13, 0.15)
const SKIN := Color(0.78, 0.56, 0.42)
const LIP := Color(0.39, 0.20, 0.18)
const MOUTH := Color(0.12, 0.035, 0.045)

var _clock := 0.0
var _redraw_clock := 0.0
var mouth_open_amount := 0.0
var eye_look_offset := Vector2.ZERO
var blink_amount := 0.0


func _process(delta: float) -> void:
	_clock += delta
	_redraw_clock += delta
	# Irregular syllable rhythm keeps the broadcast from looking like a metronome.
	var syllable := maxf(0.0, sin(_clock * 5.8 + sin(_clock * 1.7) * 0.65) * 0.72 + sin(_clock * 10.1 + 0.8) * 0.24)
	var brief_pause := 0.45 + 0.55 * maxf(0.0, sin(_clock * 1.15 + 0.7))
	mouth_open_amount = clampf(0.07 + syllable * brief_pause, 0.05, 1.0)
	# Jameson looks between the camera and the studio monitors.
	eye_look_offset = Vector2(
		sin(_clock * 0.88) * 2.5 + sin(_clock * 1.73 + 0.4) * 0.7,
		sin(_clock * 1.21 + 0.8) * 0.7
	)
	var blink_phase := fposmod(_clock, 5.4)
	blink_amount = clampf(1.0 - absf(blink_phase - 4.25) / 0.12, 0.0, 1.0)
	if _redraw_clock >= 1.0 / 30.0:
		_redraw_clock = 0.0
		queue_redraw()


func _draw() -> void:
	_draw_eye(Vector2(122.0, 67.0), 0.0)
	_draw_eye(Vector2(161.0, 67.0), 0.35)
	_draw_mouth()


func _draw_eye(center: Vector2, phase: float) -> void:
	if blink_amount > 0.82:
		draw_line(center + Vector2(-7.0, 0.0), center + Vector2(7.0, 0.0), Color(0.37, 0.22, 0.17), 1.5, true)
		draw_line(center + Vector2(-4.5, 1.0), center + Vector2(4.5, 1.0), SKIN.lightened(0.12), 0.7, true)
		return
	_draw_ellipse(center, 7.0, 3.4, EYE_WHITE)
	var pupil_center := center + Vector2(eye_look_offset.x * (0.9 + phase), eye_look_offset.y)
	_draw_ellipse(pupil_center, 2.15, 2.65, PUPIL)
	draw_circle(pupil_center + Vector2(-0.65, -0.8), 0.72, Color(1.0, 0.98, 0.88))


func _draw_mouth() -> void:
	var center := Vector2(139.0, 88.6)
	var open_height := 1.0 + mouth_open_amount * 6.0
	# A soft skin patch hides the static closed mouth in the source illustration.
	_draw_ellipse(center + Vector2(0.0, 1.0), 14.0, 8.0, SKIN)
	_draw_ellipse(center + Vector2(0.0, 0.3), 11.0, 2.0 + mouth_open_amount * 4.8, LIP)
	_draw_ellipse(center + Vector2(0.0, 0.6), 9.0, 1.0 + mouth_open_amount * 4.1, MOUTH)
	if mouth_open_amount > 0.34:
		draw_line(center + Vector2(-4.2, open_height * 0.46), center + Vector2(4.2, open_height * 0.46), Color(0.74, 0.32, 0.30), 0.9, true)
	else:
		draw_line(center + Vector2(-6.0, 1.1), center + Vector2(6.0, 1.1), Color(0.80, 0.62, 0.50), 0.7, true)


func _draw_ellipse(center: Vector2, radius_x: float, radius_y: float, color: Color) -> void:
	var points := PackedVector2Array()
	for index in range(20):
		var angle := float(index) * TAU / 20.0
		points.append(center + Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
	draw_polygon(points, PackedColorArray([color]))


func get_animation_probe() -> Dictionary:
	return {
		"mouth_open_amount": mouth_open_amount,
		"eye_look_offset": eye_look_offset,
		"blink_amount": blink_amount,
	}
