extends Node2D
class_name MysterioActor

enum ActingState { IDLE, WALK, RUN, JUMP, COMBAT, GESTURE, RESCUE, VANISH }

const INK := Color(0.008, 0.012, 0.026, 1.0)
const EMERALD := Color(0.035, 0.22, 0.16, 1.0)
const EMERALD_LIGHT := Color(0.08, 0.39, 0.27, 1.0)
const EMERALD_SHADOW := Color(0.018, 0.105, 0.09, 1.0)
const GOLD := Color(0.84, 0.58, 0.20, 1.0)
const GOLD_LIGHT := Color(1.0, 0.82, 0.40, 1.0)
const GOLD_SHADOW := Color(0.43, 0.25, 0.09, 1.0)
const CAPE := Color(0.29, 0.035, 0.105, 1.0)
const CAPE_LIGHT := Color(0.53, 0.075, 0.18, 1.0)
const CYAN := Color(0.37, 0.92, 1.0, 1.0)

var performance: int = int(ActingState.IDLE)
var _clock := 0.0
var _fade := 1.0
var _facing := 1.0
var _walk_phase := 0.0
var _body_bob := 0.0
var _body_tilt := 0.0


func _ready() -> void:
	# Match the player character's in-world height; the art is authored at 184px
	# so poses retain detail while rendering at the same scale as Spider-Man.
	scale = Vector2(0.52, 0.52)


func set_performance(value: String) -> void:
	match value.to_lower():
		"walk": performance = int(ActingState.WALK)
		"run": performance = int(ActingState.RUN)
		"jump": performance = int(ActingState.JUMP)
		"combat", "fight": performance = int(ActingState.COMBAT)
		"gesture", "wave": performance = int(ActingState.GESTURE)
		"rescue": performance = int(ActingState.RESCUE)
		"vanish": performance = int(ActingState.VANISH)
		_: performance = int(ActingState.IDLE)
	queue_redraw()


func set_facing(direction: float) -> void:
	_facing = -1.0 if direction < 0.0 else 1.0
	queue_redraw()


func get_animation_probe() -> Dictionary:
	return {
		"body_height": 184.0,
		"shoulder_width": 66.0,
		"helmet_radius": 27.0,
		"helmet_glass_tint": Color(0.76, 0.91, 0.98, 0.42),
		"cape_palette": "MAROON",
		"suit_palette": "EMERALD",
		"style": "CEL_SHADED_COMIC",
		"world_scale": scale.x,
		"world_body_height": 184.0 * scale.y,
		"cape_motion": sin(_clock * 2.4) * 0.5 + 0.5,
		"cloud_motion": sin(_clock * 1.8) * 0.5 + 0.5,
		"performance": ActingState.keys()[performance],
		"fade": _fade,
		"body_bob": _body_bob,
		"body_tilt": _body_tilt,
		"locomotion_phase": _walk_phase
	}


func _process(delta: float) -> void:
	_clock += delta
	if performance == int(ActingState.VANISH):
		_fade = maxf(0.0, _fade - delta * 1.35)
	else:
		_fade = minf(1.0, _fade + delta * 2.0)

	var running := performance == int(ActingState.RUN)
	var walking := performance == int(ActingState.WALK)
	var jumping := performance == int(ActingState.JUMP)
	var rescuing := performance == int(ActingState.RESCUE)
	_walk_phase = sin(_clock * (10.0 if running else 6.2))
	if running or walking:
		_body_bob = -absf(_walk_phase) * (4.4 if running else 2.2)
		_body_tilt = -0.065 if running else -0.025
	elif jumping:
		_body_bob = -9.0 - absf(sin(_clock * 7.5)) * 3.2
		_body_tilt = 0.045
	elif rescuing:
		_body_bob = -1.5 + sin(_clock * 2.3) * 1.2
		_body_tilt = -0.012
	else:
		_body_bob = sin(_clock * 2.0) * 1.4
		_body_tilt = 0.0
	queue_redraw()


func _draw() -> void:
	if _fade <= 0.01:
		return
	var walk_amount := 1.18 if performance == int(ActingState.RUN) else (0.88 if performance == int(ActingState.WALK) else 0.16)
	var jumping := performance == int(ActingState.JUMP)
	var fighting := performance == int(ActingState.COMBAT)
	var cape_wave := sin(_clock * 2.25) * 8.0 + (sin(_clock * 5.0) * 5.0 if jumping else 0.0)
	var breathe := sin(_clock * 1.65) * 1.8
	var gesture := performance == int(ActingState.GESTURE)
	var rescue := performance == int(ActingState.RESCUE)

	draw_set_transform(Vector2(0.0, _body_bob), _body_tilt, Vector2(_facing, 1.0))
	_draw_cape(cape_wave, rescue or jumping)
	_draw_legs(_walk_phase, walk_amount, rescue or jumping)
	_draw_torso(breathe, rescue)
	_draw_arms(_walk_phase, walk_amount, gesture or fighting, rescue or jumping, rescue, jumping)
	if fighting:
		_draw_combat_accents()
	_draw_helmet()
	_draw_cape_clasp()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_cape(wave: float, crouched: bool) -> void:
	var drop := 10.0 if crouched else 0.0
	var cape_points := PackedVector2Array([
		Vector2(-22.0, -130.0),
		Vector2(-42.0, -116.0),
		Vector2(-70.0 + wave, -91.0),
		Vector2(-83.0 + wave * 1.35, -38.0 - drop),
		Vector2(-58.0 + wave * 0.75, -20.0 - drop),
		Vector2(-23.0, -42.0),
		Vector2(8.0, -35.0),
		Vector2(42.0 + wave * 0.55, -11.0 - drop),
		Vector2(71.0 + wave, -27.0 - drop),
		Vector2(61.0 + wave * 0.6, -89.0),
		Vector2(30.0, -124.0)
	])
	_poly(cape_points, CAPE, INK, 3.0)
	_poly(PackedVector2Array([
		Vector2(-46.0, -107.0),
		Vector2(-68.0 + wave, -70.0),
		Vector2(-57.0 + wave * 0.7, -37.0),
		Vector2(-30.0, -55.0),
		Vector2(-16.0, -111.0)
	]), CAPE_LIGHT, GOLD_SHADOW, 1.5)
	draw_line(Vector2(4.0, -117.0), Vector2(43.0 + wave * 0.45, -35.0), Color(0.76, 0.20, 0.30, 0.78), 2.0, true)
	draw_line(Vector2(-25.0, -112.0), Vector2(-57.0 + wave, -35.0), Color(0.73, 0.19, 0.31, 0.72), 1.8, true)


func _draw_legs(phase: float, amount: float, crouched: bool) -> void:
	var bend := -8.0 if crouched else 0.0
	var left_swing := phase * 12.0 * amount
	var right_swing := -phase * 12.0 * amount
	_limb(Vector2(-13.0, -63.0), Vector2(-20.0 + left_swing, -29.0 + bend), EMERALD_SHADOW, 17.0, EMERALD, 12.0)
	_limb(Vector2(13.0, -63.0), Vector2(19.0 + right_swing, -29.0 + bend), EMERALD_SHADOW, 17.0, EMERALD_LIGHT, 12.0)
	_poly(PackedVector2Array([
		Vector2(-34.0 + left_swing, -31.0 + bend),
		Vector2(-10.0 + left_swing, -31.0 + bend),
		Vector2(-7.0 + left_swing, -10.0 + bend),
		Vector2(-15.0 + left_swing, -3.0 + bend),
		Vector2(-46.0 + left_swing, -3.0 + bend),
		Vector2(-49.0 + left_swing, -12.0 + bend)
	]), GOLD, INK, 2.7)
	_poly(PackedVector2Array([
		Vector2(7.0 + right_swing, -31.0 + bend),
		Vector2(31.0 + right_swing, -31.0 + bend),
		Vector2(49.0 + right_swing, -13.0 + bend),
		Vector2(45.0 + right_swing, -3.0 + bend),
		Vector2(12.0 + right_swing, -3.0 + bend),
		Vector2(5.0 + right_swing, -12.0 + bend)
	]), GOLD, INK, 2.7)
	draw_line(Vector2(-38.0 + left_swing, -16.0 + bend), Vector2(-13.0 + left_swing, -16.0 + bend), GOLD_LIGHT, 2.2, true)
	draw_line(Vector2(14.0 + right_swing, -16.0 + bend), Vector2(42.0 + right_swing, -16.0 + bend), GOLD_LIGHT, 2.2, true)


func _draw_torso(breathe: float, crouched: bool) -> void:
	var lift := 7.0 if crouched else 0.0
	_poly(PackedVector2Array([
		Vector2(-19.0, -130.0 + lift),
		Vector2(18.0, -130.0 + lift),
		Vector2(31.0, -104.0 + lift),
		Vector2(25.0, -68.0 + lift),
		Vector2(17.0, -57.0 + lift),
		Vector2(-17.0, -57.0 + lift),
		Vector2(-27.0, -74.0 + lift),
		Vector2(-30.0, -105.0 + lift)
	]), EMERALD, INK, 3.0)
	_poly(PackedVector2Array([
		Vector2(-19.0, -127.0 + lift),
		Vector2(-5.0, -123.0 + lift),
		Vector2(-8.0, -75.0 + lift),
		Vector2(-22.0, -72.0 + lift),
		Vector2(-29.0, -104.0 + lift)
	]), EMERALD_LIGHT, INK, 1.5)
	_poly(PackedVector2Array([
		Vector2(2.0, -126.0 + lift),
		Vector2(20.0, -125.0 + lift),
		Vector2(30.0, -103.0 + lift),
		Vector2(23.0, -72.0 + lift),
		Vector2(9.0, -78.0 + lift),
		Vector2(10.0, -108.0 + lift)
	]), EMERALD_SHADOW, INK, 1.5)
	_poly(PackedVector2Array([
		Vector2(-18.0, -129.0 + lift),
		Vector2(-8.0, -142.0 + lift),
		Vector2(9.0, -142.0 + lift),
		Vector2(21.0, -128.0 + lift),
		Vector2(11.0, -114.0 + lift),
		Vector2(-8.0, -114.0 + lift)
	]), GOLD, INK, 2.7)
	_poly(PackedVector2Array([
		Vector2(-7.0, -134.0 + lift),
		Vector2(5.0, -136.0 + lift),
		Vector2(12.0, -126.0 + lift),
		Vector2(4.0, -119.0 + lift),
		Vector2(-7.0, -123.0 + lift)
	]), CYAN, GOLD_SHADOW, 1.4)
	_poly(PackedVector2Array([
		Vector2(-23.0, -107.0 + lift),
		Vector2(-13.0, -116.0 + lift),
		Vector2(-3.0, -109.0 + lift),
		Vector2(-5.0, -92.0 + lift),
		Vector2(-18.0, -88.0 + lift)
	]), GOLD, INK, 2.2)
	_poly(PackedVector2Array([
		Vector2(13.0, -116.0 + lift),
		Vector2(26.0, -107.0 + lift),
		Vector2(21.0, -88.0 + lift),
		Vector2(8.0, -92.0 + lift),
		Vector2(5.0, -109.0 + lift)
	]), GOLD, INK, 2.2)
	_poly(PackedVector2Array([
		Vector2(-17.0, -89.0 + lift),
		Vector2(17.0, -89.0 + lift),
		Vector2(14.0, -73.0 + lift),
		Vector2(-13.0, -73.0 + lift)
	]), GOLD_SHADOW, INK, 2.0)
	draw_line(Vector2(-16.0, -82.0 + lift), Vector2(15.0, -82.0 + lift), GOLD_LIGHT, 1.8, true)
	draw_line(Vector2(-15.0, -69.0 + lift), Vector2(-7.0, -61.0 + lift), GOLD, 2.0, true)
	draw_line(Vector2(15.0, -69.0 + lift), Vector2(7.0, -61.0 + lift), GOLD, 2.0, true)
	_poly(PackedVector2Array([Vector2(-26.0, -75.0 + lift), Vector2(-13.0, -81.0 + lift), Vector2(-4.0, -70.0 + lift), Vector2(-10.0, -61.0 + lift), Vector2(-24.0, -63.0 + lift)]), GOLD, INK, 2.0)
	_poly(PackedVector2Array([Vector2(4.0, -70.0 + lift), Vector2(13.0, -81.0 + lift), Vector2(27.0, -74.0 + lift), Vector2(25.0, -63.0 + lift), Vector2(10.0, -61.0 + lift)]), GOLD, INK, 2.0)
	draw_line(Vector2(-2.0, -115.0 + lift + breathe), Vector2(3.0, -96.0 + lift + breathe), Color(0.33, 0.91, 0.98, 0.8), 2.0, true)


func _draw_arms(phase: float, amount: float, gesturing: bool, crouched: bool, rescue_mode: bool, jumping: bool) -> void:
	var shoulder_y := -118.0 + (7.0 if crouched else 0.0)
	var left_hand := Vector2(-39.0 + phase * 13.0 * amount, -66.0 + absf(phase) * 3.0)
	var right_hand := Vector2(43.0 - phase * 13.0 * amount, -67.0 + absf(phase) * 3.0)
	if rescue_mode:
		left_hand = Vector2(-65.0, -120.0 + sin(_clock * 2.8) * 4.0)
		right_hand = Vector2(68.0, -128.0 + cos(_clock * 2.8) * 4.0)
	elif jumping:
		left_hand = Vector2(-55.0, -132.0 + sin(_clock * 6.0) * 4.0)
		right_hand = Vector2(60.0, -143.0 + cos(_clock * 6.0) * 5.0)
	elif gesturing:
		right_hand = Vector2(72.0, -125.0 + sin(_clock * 3.0) * 5.0)
	elif crouched:
		left_hand = Vector2(-51.0, -41.0)
		right_hand = Vector2(48.0, -40.0)
	_limb(Vector2(-23.0, shoulder_y), left_hand + Vector2(4.0, 0.0), EMERALD_SHADOW, 16.0, EMERALD_LIGHT, 11.0)
	_limb(Vector2(23.0, shoulder_y), right_hand + Vector2(-4.0, 0.0), EMERALD_SHADOW, 16.0, EMERALD, 11.0)
	_poly(PackedVector2Array([Vector2(-38.0, shoulder_y + 4.0), Vector2(-27.0, shoulder_y - 14.0), Vector2(-12.0, shoulder_y - 11.0), Vector2(-11.0, shoulder_y + 5.0), Vector2(-25.0, shoulder_y + 13.0)]), GOLD, INK, 2.5)
	_poly(PackedVector2Array([Vector2(12.0, shoulder_y - 11.0), Vector2(27.0, shoulder_y - 14.0), Vector2(39.0, shoulder_y + 4.0), Vector2(25.0, shoulder_y + 13.0), Vector2(11.0, shoulder_y + 5.0)]), GOLD, INK, 2.5)
	_poly(PackedVector2Array([
		left_hand + Vector2(-10.0, -8.0),
		left_hand + Vector2(9.0, -9.0),
		left_hand + Vector2(13.0, 5.0),
		left_hand + Vector2(4.0, 12.0),
		left_hand + Vector2(-10.0, 6.0)
	]), GOLD, INK, 2.6)
	_poly(PackedVector2Array([
		right_hand + Vector2(-9.0, -9.0),
		right_hand + Vector2(9.0, -7.0),
		right_hand + Vector2(12.0, 6.0),
		right_hand + Vector2(1.0, 13.0),
		right_hand + Vector2(-11.0, 5.0)
	]), GOLD, INK, 2.6)
	draw_line(left_hand + Vector2(-7.0, -4.0), left_hand + Vector2(7.0, -4.0), GOLD_LIGHT, 2.0, true)
	draw_line(right_hand + Vector2(-7.0, -4.0), right_hand + Vector2(7.0, -4.0), GOLD_LIGHT, 2.0, true)
	var left_bracer := left_hand.lerp(Vector2(-23.0, shoulder_y), 0.28)
	var right_bracer := right_hand.lerp(Vector2(23.0, shoulder_y), 0.28)
	draw_line(left_bracer + Vector2(-5.0, -5.0), left_bracer + Vector2(5.0, 5.0), GOLD_LIGHT, 4.0, true)
	draw_line(right_bracer + Vector2(-5.0, -5.0), right_bracer + Vector2(5.0, 5.0), GOLD_LIGHT, 4.0, true)


func _draw_combat_accents() -> void:
	var punch := sin(_clock * 13.0)
	var flash := 0.55 + 0.45 * sin(_clock * 17.0)
	var fist := Vector2(78.0 + punch * 8.0, -111.0)
	draw_arc(fist, 18.0 + flash * 3.0, -0.9, 1.7, 24, GOLD_LIGHT, 2.4, true)
	for i in range(4):
		var angle := -0.6 + float(i) * 0.42
		draw_line(fist + Vector2(cos(angle) * 20.0, sin(angle) * 20.0), fist + Vector2(cos(angle) * 30.0, sin(angle) * 30.0), CYAN, 1.8, true)


func _draw_helmet() -> void:
	var bob := sin(_clock * 2.0) * 1.2
	var center := Vector2(0.0, -160.0 + bob)
	# Large translucent ice-blue fishbowl: the head and inner mist remain visible.
	draw_circle(center + Vector2(0.0, 2.8), 30.0, INK)
	draw_circle(center, 27.0, Color(0.46, 0.69, 0.82, 0.36))
	draw_circle(center + Vector2(-1.5, -2.0), 23.7, Color(0.82, 0.93, 0.99, 0.30))
	draw_circle(center + Vector2(3.0, 5.0), 18.0, Color(0.20, 0.57, 0.72, 0.20))
	# A darker lower crescent gives the glass volume without turning it opaque.
	draw_arc(center + Vector2(0.0, 3.0), 22.5, 0.20, PI - 0.20, 40, Color(0.15, 0.47, 0.62, 0.48), 2.0, true)
	# Soft cloudy motes inside the fishbowl keep the helmet from reading as a solid sphere.
	for i in range(6):
		var haze_phase := _clock * (0.55 + float(i) * 0.08) + float(i) * 1.23
		var haze_center := center + Vector2(sin(haze_phase) * (8.0 + float(i % 2) * 5.0), cos(haze_phase * 0.8) * (5.0 + float(i) * 1.1))
		draw_circle(haze_center, 3.2 + float(i % 3) * 1.2, Color(0.92, 0.98, 1.0, 0.12))
		draw_arc(haze_center, 4.8 + float(i % 2) * 1.4, haze_phase, haze_phase + 2.6, 16, Color(0.91, 0.98, 1.0, 0.42), 1.0, true)
	# Bright glass rim and the signature gold collar ring.
	draw_arc(center, 27.0, 0.0, TAU, 64, Color(0.82, 0.94, 1.0, 0.96), 3.0, true)
	draw_arc(center + Vector2(0.0, 1.0), 25.2, 0.15, PI - 0.15, 40, GOLD, 3.0, true)
	draw_arc(center, 21.5, -2.65, 0.95, 28, Color(0.88, 0.98, 1.0, 0.88), 2.0, true)
	# Layered specular glints make the helmet read as curved glass at game scale.
	draw_line(center + Vector2(-15.0, -13.0), center + Vector2(-7.0, -21.0), Color(1.0, 1.0, 1.0, 0.98), 3.0, true)
	draw_line(center + Vector2(-10.0, -7.0), center + Vector2(-4.0, -13.0), Color(1.0, 1.0, 1.0, 0.78), 1.8, true)
	draw_circle(center + Vector2(18.0, -13.0), 2.2, Color(1.0, 1.0, 1.0, 0.94))
	for i in range(3):
		var angle := _clock * (0.7 + float(i) * 0.12) + float(i) * 2.1
		var cloud_center := center + Vector2(cos(angle) * (7.0 + float(i) * 3.0), sin(angle * 1.3) * (5.0 + float(i) * 2.0))
		draw_arc(cloud_center, 4.2 + float(i), angle, angle + 3.7, 18, Color(0.88, 0.98, 1.0, 0.62), 1.5, true)


func _draw_cape_clasp() -> void:
	draw_circle(Vector2(0.0, -128.0), 7.5, INK)
	draw_circle(Vector2(0.0, -128.0), 5.8, GOLD)
	draw_circle(Vector2(0.0, -128.0), 2.2, CYAN)


func _limb(a: Vector2, b: Vector2, outline: Color, outer_width: float, fill: Color, inner_width: float) -> void:
	draw_line(a, b, outline, outer_width, true)
	draw_line(a, b, fill, inner_width, true)
	draw_circle(a, outer_width * 0.48, outline)
	draw_circle(a, inner_width * 0.48, fill)


func _poly(points: PackedVector2Array, fill: Color, outline: Color, width: float) -> void:
	if points.size() < 3:
		return
	draw_colored_polygon(points, fill)
	var closed := PackedVector2Array(points)
	closed.append(points[0])
	draw_polyline(closed, outline, width, true)
