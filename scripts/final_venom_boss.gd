extends RefCounted
class_name FinalVenomBossController

signal health_changed(current_hp: int, maximum_hp: int)
signal phase_changed(phase: int)
signal transformation_started
signal transformation_finished
signal player_hit(damage: int, knockback: Vector2)

enum State {
	APPROACH,
	TELEGRAPH_SWIPE,
	SWIPE,
	TELEGRAPH_TENDRIL,
	TENDRIL,
	TELEGRAPH_SLAM,
	SLAM,
	TELEGRAPH_LUNGE,
	LUNGE,
	TELEGRAPH_COMBO,
	COMBO,
	RECOVERY,
	TRANSFORMING,
	PHASE_THREE
}

const MAX_HP := 900
const INK := Color(0.002, 0.004, 0.011)
const BODY := Color(0.008, 0.014, 0.025)
const BODY_MID := Color(0.025, 0.040, 0.060)
const BODY_LIGHT := Color(0.090, 0.120, 0.155)
const EDGE := Color(0.22, 0.28, 0.34)
const WEB_WHITE := Color(0.95, 0.97, 1.0)
const WARNING := Color(1.0, 0.20, 0.16)

var hp := MAX_HP
var max_hp := MAX_HP
var phase := 1
var state: State = State.APPROACH

var _boss_x := 930.0
var _facing := -1
var _player_x := 300.0
var _player_y := 560.0
var _player_dodging := false
var _player_jumping := false
var _state_timer := 0.8
var _attack_index := 0
var _attack_target_x := 300.0
var _attack_facing := -1
var _web_timer := 0.0
var _exposed_timer := 0.0
var _hit_flash := 0.0
var _anim_time := 0.0
var _tendril_wave := 0.0
var _scale := 1.0
var _transform_progress := 0.0
var _combo_hit_index := 0
var _last_hit_was_heavy := false
var _mask_blink_timer := 0.0
var _mask_blink_cooldown := 2.4
var _mask_expression_timer := 0.0
var _mask_expression := "neutral"


func reset() -> void:
	hp = MAX_HP
	max_hp = MAX_HP
	phase = 1
	state = State.APPROACH
	_boss_x = 930.0
	_facing = -1
	_state_timer = 0.8
	_attack_index = 0
	_web_timer = 0.0
	_exposed_timer = 0.0
	_hit_flash = 0.0
	_anim_time = 0.0
	_tendril_wave = 0.0
	_scale = 1.0
	_transform_progress = 0.0
	_combo_hit_index = 0
	health_changed.emit(hp, max_hp)


func set_player_context(player_x: float, player_y: float, dodging: bool, jumping: bool) -> void:
	_player_x = player_x
	_player_y = player_y
	_player_dodging = dodging
	_player_jumping = jumping
	if absf(_player_x - _boss_x) > 5.0 and state not in [State.TRANSFORMING, State.PHASE_THREE]:
		_facing = 1 if _player_x > _boss_x else -1


func update(delta: float) -> void:
	_anim_time += delta
	_tendril_wave += delta
	_web_timer = maxf(0.0, _web_timer - delta)
	_exposed_timer = maxf(0.0, _exposed_timer - delta)
	_hit_flash = maxf(0.0, _hit_flash - delta)
	_mask_blink_cooldown = maxf(0.0, _mask_blink_cooldown - delta)
	if _mask_blink_cooldown <= 0.0 and _mask_blink_timer <= 0.0:
		_mask_blink_timer = 0.13
		_mask_blink_cooldown = randf_range(2.5, 4.4)
	_mask_blink_timer = maxf(0.0, _mask_blink_timer - delta)
	_mask_expression_timer = maxf(0.0, _mask_expression_timer - delta)
	if _mask_expression_timer <= 0.0:
		if phase == 3:
			_mask_expression = "squint"
		elif hp <= int(float(max_hp) * 0.22):
			_mask_expression = "fear"
		elif state in [State.TELEGRAPH_SWIPE, State.TELEGRAPH_TENDRIL, State.TELEGRAPH_SLAM, State.TELEGRAPH_LUNGE, State.TELEGRAPH_COMBO, State.SWIPE, State.TENDRIL, State.SLAM, State.LUNGE, State.COMBO]:
			_mask_expression = "squint"
		else:
			_mask_expression = "neutral"

	match state:
		State.APPROACH:
			var gap := _player_x - _boss_x
			var speed := 112.0 if phase == 1 else 168.0
			if absf(gap) > 248.0:
				_boss_x = move_toward(_boss_x, _player_x - float(_facing) * 212.0, speed * delta)
			else:
				_boss_x = move_toward(_boss_x, _player_x - float(_facing) * 210.0, speed * delta * 0.22)
				_begin_next_attack()
		State.TELEGRAPH_SWIPE, State.TELEGRAPH_TENDRIL, State.TELEGRAPH_SLAM, State.TELEGRAPH_LUNGE, State.TELEGRAPH_COMBO:
			_state_timer -= delta
			if _state_timer <= 0.0:
				_resolve_telegraph()
		State.SWIPE, State.TENDRIL, State.SLAM, State.LUNGE, State.COMBO:
			_state_timer -= delta
			if state == State.LUNGE:
				_boss_x = move_toward(_boss_x, _attack_target_x - float(_attack_facing) * 92.0, 920.0 * delta)
			if state == State.COMBO and _state_timer <= 0.12 and _combo_hit_index == 1:
				_combo_hit_index = 2
				_emit_attack_if_hit(20, 360.0, -235.0, 225.0, 130.0)
			if _state_timer <= 0.0:
				_enter_recovery()
		State.RECOVERY:
			_state_timer -= delta
			_boss_x = move_toward(_boss_x, _player_x - float(_facing) * 220.0, 270.0 * delta)
			if _state_timer <= 0.0:
				state = State.APPROACH
		State.TRANSFORMING:
			_transform_progress = minf(1.0, _transform_progress + delta / 4.25)
			var eased := _transform_progress * _transform_progress * (3.0 - 2.0 * _transform_progress)
			_scale = lerpf(1.0, 1.56, eased)
			if _transform_progress >= 1.0:
				phase = 3
				state = State.PHASE_THREE
				phase_changed.emit(3)
				transformation_finished.emit()
		State.PHASE_THREE:
			_scale = 1.56 + sin(_anim_time * 1.8) * 0.018


func can_be_hit() -> bool:
	return state == State.RECOVERY or _exposed_timer > 0.0 or _web_timer > 0.0


func apply_web(duration: float = 1.05) -> void:
	if state in [State.TRANSFORMING, State.PHASE_THREE]:
		return
	_web_timer = maxf(_web_timer, duration)
	_exposed_timer = maxf(_exposed_timer, duration * 0.82)
	if state == State.APPROACH:
		state = State.RECOVERY
		_state_timer = 0.52
	SoundFX.play_story_sfx("thwip", 0.025, -7.0)


func take_player_hit(damage: int, heavy: bool = false, combat_target: Node2D = null) -> bool:
	if hp <= 0 or state in [State.TRANSFORMING, State.PHASE_THREE] or damage <= 0:
		return false
	var vulnerable := can_be_hit()
	if not vulnerable:
		_hit_flash = 0.07
		SoundFX.play_story_sfx("metal_clang", 0.025, -13.0)
		return false
	if is_instance_valid(combat_target):
		damage = CombatEvolution.modify_incoming_damage(combat_target, damage)
	var multiplier := 1.42 if _exposed_timer > 0.0 or _web_timer > 0.0 else 1.0
	if heavy:
		multiplier *= 1.18
	var actual_damage := maxi(1, int(round(float(damage) * multiplier)))
	hp = maxi(0, hp - actual_damage)
	if is_instance_valid(combat_target):
		CombatEvolution.register_hit(combat_target, actual_damage, heavy)
	_hit_flash = 0.20
	_last_hit_was_heavy = heavy
	health_changed.emit(hp, max_hp)
	SoundFX.play_story_sfx("comic_impact", 0.025, -3.0)
	if hp <= int(float(max_hp) * 0.665) and phase == 1:
		_begin_phase_two()
	elif hp <= int(float(max_hp) * 0.275) and phase == 2:
		_begin_transformation()
	return true


func enter_combat_stagger(duration: float) -> void:
	if state in [State.TRANSFORMING, State.PHASE_THREE] or hp <= 0:
		return
	state = State.RECOVERY
	_state_timer = duration
	_exposed_timer = duration
	_attack_index = 0


func force_hit_for_test(damage: int) -> void:
	if state not in [State.TRANSFORMING, State.PHASE_THREE]:
		_exposed_timer = 2.0
		take_player_hit(damage, true)


func _begin_phase_two() -> void:
	phase = 2
	state = State.RECOVERY
	_state_timer = 1.05
	_exposed_timer = 0.85
	_attack_index = 0
	phase_changed.emit(2)
	SoundFX.play_story_sfx("venom_roar", 0.025, -1.5)


func _begin_transformation() -> void:
	state = State.TRANSFORMING
	_transform_progress = 0.0
	_state_timer = 4.25
	_scale = 1.0
	_exposed_timer = 0.0
	_web_timer = 0.0
	transformation_started.emit()
	SoundFX.play_story_sfx("venom_roar", 0.025, -0.5)
	SoundFX.play_story_sfx("metal_crash", 0.02, -10.0)


func _begin_next_attack() -> void:
	_attack_target_x = _player_x
	_attack_facing = _facing
	var pattern := _attack_index % 5
	_attack_index += 1
	if pattern == 0:
		state = State.TELEGRAPH_SWIPE
		_state_timer = 0.82 if phase == 1 else 0.62
	elif pattern == 1:
		state = State.TELEGRAPH_TENDRIL
		_state_timer = 0.98 if phase == 1 else 0.72
	elif pattern == 2:
		state = State.TELEGRAPH_SLAM
		_state_timer = 1.08 if phase == 1 else 0.78
	elif pattern == 3:
		state = State.TELEGRAPH_LUNGE
		_state_timer = 0.92 if phase == 1 else 0.66
	else:
		state = State.TELEGRAPH_COMBO
		_state_timer = 1.00 if phase == 1 else 0.72
	_combo_hit_index = 0
	SoundFX.play_story_sfx("sense", 0.025, -10.0)
	if state == State.TELEGRAPH_TENDRIL:
		SoundFX.play_story_sfx("symbiote", 0.025, -8.0)
	elif state == State.TELEGRAPH_SLAM:
		SoundFX.play_story_sfx("metal_crash", 0.025, -13.0)
	elif state == State.TELEGRAPH_LUNGE:
		SoundFX.play_story_sfx("wind_rush", 0.025, -9.0)


func _resolve_telegraph() -> void:
	match state:
		State.TELEGRAPH_SWIPE:
			state = State.SWIPE
			_state_timer = 0.30
			_emit_attack_if_hit(18 if phase == 1 else 22, 430.0, -290.0, 315.0, 145.0)
		State.TELEGRAPH_TENDRIL:
			state = State.TENDRIL
			_state_timer = 0.38
			_emit_attack_if_hit(17 if phase == 1 else 21, 390.0, -350.0, 555.0, 205.0)
		State.TELEGRAPH_SLAM:
			state = State.SLAM
			_state_timer = 0.42
			if absf(_player_x - _attack_target_x) <= 165.0 and absf(_player_y - 560.0) <= 190.0 and not _player_jumping and not _player_dodging:
				player_hit.emit(23 if phase == 1 else 27, Vector2(float(_attack_facing) * 390.0, -420.0))
		State.TELEGRAPH_LUNGE:
			state = State.LUNGE
			_state_timer = 0.34
			_boss_x = _attack_target_x - float(_attack_facing) * 460.0
			_emit_attack_if_hit(20 if phase == 1 else 25, 560.0, -260.0, 150.0, 150.0)
		State.TELEGRAPH_COMBO:
			state = State.COMBO
			_state_timer = 0.62
			_combo_hit_index = 1
			_emit_attack_if_hit(16 if phase == 1 else 20, 360.0, -230.0, 260.0, 140.0)


func _emit_attack_if_hit(damage: int, knockback_x: float, knockback_y: float, range_x: float, range_y: float) -> void:
	if absf(_player_x - _boss_x) <= range_x and absf(_player_y - 560.0) <= range_y and not _player_dodging:
		player_hit.emit(damage, Vector2(float(_attack_facing) * knockback_x, knockback_y))
		SoundFX.play_story_sfx("comic_impact", 0.02, -5.0)


func _enter_recovery() -> void:
	state = State.RECOVERY
	_state_timer = 1.18 if phase == 1 else 0.96
	_exposed_timer = maxf(_exposed_timer, _state_timer)
	SoundFX.play_story_sfx("wind_rush", 0.02, -13.0)


func set_mask_expression(expression: String, duration: float = 0.7) -> void:
	_mask_expression = expression if expression in ["neutral", "squint", "fear"] else "neutral"
	_mask_expression_timer = maxf(0.0, duration)


func draw_into(canvas: CanvasItem, world_origin: Vector2 = Vector2.ZERO) -> void:
	var breathing := sin(_anim_time * 3.2) * 1.8
	var bob := sin(_anim_time * 2.4) * 1.3
	var lean := 0.0
	if state == State.SWIPE:
		lean = -0.16 * float(_attack_facing)
	elif state == State.LUNGE:
		lean = -0.25 * float(_attack_facing)
	elif state == State.SLAM:
		lean = 0.10
	var facing_scale := -_scale if _facing < 0 else _scale
	canvas.draw_set_transform(Vector2(_boss_x - world_origin.x, 560.0 - world_origin.y + bob + breathing), lean, Vector2(facing_scale, _scale))
	_draw_telegraph(canvas)
	if state == State.PHASE_THREE:
		_draw_final_mass(canvas)
	_draw_body(canvas)
	_draw_back_tendrils(canvas)
	if _web_timer > 0.0:
		for i in range(5):
			var x := -62.0 + float(i) * 30.0
			canvas.draw_line(Vector2(x, -166.0), Vector2(x + 28.0, -64.0), Color(0.83, 0.93, 1.0, 0.58), 2.6)
	if _hit_flash > 0.0:
		canvas.draw_circle(Vector2(0.0, -146.0), 42.0, Color(0.80, 0.91, 1.0, clampf(_hit_flash * 3.0, 0.0, 0.46)))
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_telegraph(canvas: CanvasItem) -> void:
	var pulse := 0.5 + 0.5 * sin(_anim_time * 12.0)
	if state == State.TELEGRAPH_SWIPE:
		canvas.draw_arc(Vector2(float(_attack_facing) * 110.0, -98.0), 218.0, -0.75, 0.82, 36, Color(1.0, 0.19, 0.13, 0.34 + pulse * 0.25), 13.0)
		canvas.draw_line(Vector2(float(_attack_facing) * 26.0, -158.0), Vector2(float(_attack_facing) * 298.0, -32.0), Color(1.0, 0.33, 0.24, 0.76), 3.0)
	elif state == State.TELEGRAPH_TENDRIL:
		canvas.draw_line(Vector2(float(_attack_facing) * 30.0, -120.0), Vector2(float(_attack_facing) * 545.0, -130.0), Color(1.0, 0.19, 0.14, 0.22 + pulse * 0.19), 19.0)
		canvas.draw_line(Vector2(float(_attack_facing) * 30.0, -120.0), Vector2(float(_attack_facing) * 545.0, -130.0), Color(1.0, 0.33, 0.25, 0.82), 3.2)
	elif state == State.TELEGRAPH_SLAM:
		canvas.draw_circle(Vector2((_attack_target_x - _boss_x) * float(_facing), -4.0), 168.0, Color(1.0, 0.13, 0.10, 0.14 + pulse * 0.08))
		canvas.draw_arc(Vector2((_attack_target_x - _boss_x) * float(_facing), -4.0), 168.0, 0.0, TAU, 48, Color(1.0, 0.28, 0.19, 0.8), 4.0)
	elif state == State.TELEGRAPH_LUNGE:
		canvas.draw_line(Vector2(-float(_attack_facing) * 44.0, -10.0), Vector2(float(_attack_facing) * 550.0, -10.0), Color(1.0, 0.18, 0.13, 0.14 + pulse * 0.12), 28.0)
		canvas.draw_line(Vector2(-float(_attack_facing) * 30.0, -7.0), Vector2(float(_attack_facing) * 540.0, -7.0), Color(1.0, 0.38, 0.25, 0.8), 2.6)
	elif state == State.TELEGRAPH_COMBO:
		for i in range(3):
			var x := float(_attack_facing) * (112.0 + float(i) * 76.0)
			canvas.draw_arc(Vector2(x, -96.0), 84.0 + pulse * 8.0, -0.7, 0.9, 20, Color(1.0, 0.22, 0.16, 0.35 + pulse * 0.20), 8.0)


func _draw_body(canvas: CanvasItem) -> void:
	var stride := sin(_anim_time * 9.0) * 5.0 if state == State.APPROACH else 0.0
	var arm_reach := 0.0
	if state in [State.SWIPE, State.TENDRIL, State.COMBO]:
		arm_reach = 23.0
	if state == State.LUNGE:
		arm_reach = 38.0

	# Legs: wide stance, separate knee and boot planes, with hard inked contours.
	_draw_limb(canvas, Vector2(-23.0, -64.0 - stride), Vector2(-34.0, -32.0), BODY, 29.0)
	_draw_limb(canvas, Vector2(-34.0, -32.0), Vector2(-41.0, -3.0), BODY_MID, 23.0)
	_draw_limb(canvas, Vector2(23.0, -64.0 + stride), Vector2(34.0, -32.0), BODY, 29.0)
	_draw_limb(canvas, Vector2(34.0, -32.0), Vector2(41.0, -3.0), BODY_MID, 23.0)
	var left_boot := PackedVector2Array([Vector2(-56.0, -4.0), Vector2(-27.0, -10.0), Vector2(-14.0, -2.0), Vector2(-57.0, 3.0)])
	canvas.draw_polygon(left_boot, PackedColorArray([BODY]))
	canvas.draw_polyline(PackedVector2Array([left_boot[0], left_boot[1], left_boot[2], left_boot[3], left_boot[0]]), INK, 4.0)
	var right_boot := PackedVector2Array([Vector2(27.0, -10.0), Vector2(56.0, -4.0), Vector2(57.0, 3.0), Vector2(14.0, -2.0)])
	canvas.draw_polygon(right_boot, PackedColorArray([BODY]))
	canvas.draw_polyline(PackedVector2Array([right_boot[0], right_boot[1], right_boot[2], right_boot[3], right_boot[0]]), INK, 4.0)

	# Torso silhouette and muscle planes.
	var torso := PackedVector2Array([
		Vector2(-52.0, -147.0), Vector2(-38.0, -170.0), Vector2(-18.0, -179.0),
		Vector2(18.0, -179.0), Vector2(38.0, -170.0), Vector2(52.0, -147.0),
		Vector2(61.0, -111.0), Vector2(43.0, -77.0), Vector2(23.0, -63.0),
		Vector2(-23.0, -63.0), Vector2(-43.0, -77.0), Vector2(-61.0, -111.0)
	])
	canvas.draw_polygon(torso, PackedColorArray([BODY]))
	canvas.draw_polyline(PackedVector2Array([torso[0], torso[1], torso[2], torso[3], torso[4], torso[5], torso[6], torso[7], torso[8], torso[9], torso[10], torso[11], torso[0]]), INK, 5.0)
	var left_pec := PackedVector2Array([Vector2(-49.0, -148.0), Vector2(-12.0, -163.0), Vector2(-5.0, -129.0), Vector2(-30.0, -119.0), Vector2(-58.0, -130.0)])
	canvas.draw_polygon(left_pec, PackedColorArray([BODY_LIGHT]))
	var right_pec := PackedVector2Array([Vector2(49.0, -148.0), Vector2(12.0, -163.0), Vector2(5.0, -129.0), Vector2(30.0, -119.0), Vector2(58.0, -130.0)])
	canvas.draw_polygon(right_pec, PackedColorArray([BODY_LIGHT]))
	for rib in range(4):
		var y := -111.0 + float(rib) * 9.0
		canvas.draw_line(Vector2(-33.0, y), Vector2(-9.0, y + 5.0), Color(0.12, 0.17, 0.23), 2.0)
		canvas.draw_line(Vector2(33.0, y), Vector2(9.0, y + 5.0), Color(0.12, 0.17, 0.23), 2.0)
	canvas.draw_line(Vector2(-6.0, -151.0), Vector2(0.0, -74.0), Color(0.16, 0.21, 0.28), 2.0)
	# White spider emblem across the chest.
	var paths := [
		PackedVector2Array([Vector2(0.0, -158.0), Vector2(-14.0, -149.0), Vector2(-31.0, -151.0), Vector2(-52.0, -163.0)]),
		PackedVector2Array([Vector2(0.0, -158.0), Vector2(14.0, -149.0), Vector2(31.0, -151.0), Vector2(52.0, -163.0)]),
		PackedVector2Array([Vector2(-5.0, -139.0), Vector2(-20.0, -128.0), Vector2(-40.0, -130.0), Vector2(-52.0, -143.0)]),
		PackedVector2Array([Vector2(5.0, -139.0), Vector2(20.0, -128.0), Vector2(40.0, -130.0), Vector2(52.0, -143.0)]),
		PackedVector2Array([Vector2(-4.0, -137.0), Vector2(-17.0, -117.0), Vector2(-39.0, -103.0), Vector2(-44.0, -85.0)]),
		PackedVector2Array([Vector2(4.0, -137.0), Vector2(17.0, -117.0), Vector2(39.0, -103.0), Vector2(44.0, -85.0)])
	]
	for path in paths:
		canvas.draw_polyline(path, INK, 8.2)
		canvas.draw_polyline(path, WEB_WHITE, 4.1)

	# Heavy arms and claws.
	for side in [-1.0, 1.0]:
		var shoulder := Vector2(side * 52.0, -145.0)
		var elbow := Vector2(side * (76.0 + arm_reach * 0.2), -111.0 + sin(_anim_time * 4.2 + side) * 2.0)
		var wrist := Vector2(side * (84.0 + arm_reach), -68.0)
		_draw_limb(canvas, shoulder, elbow, BODY, 36.0)
		_draw_limb(canvas, elbow, wrist, BODY_MID, 29.0)
		canvas.draw_line(shoulder + Vector2(-side * 3.0, -7.0), elbow + Vector2(-side * 4.0, -6.0), BODY_LIGHT, 4.0)
		for claw in range(4):
			var root := wrist + Vector2((float(claw) - 1.5) * 8.0, 0.0)
			var tip := root + Vector2(side * 5.0, 18.0 + float(claw % 2) * 6.0)
			_draw_limb(canvas, root, tip, BODY, 7.0)

	# Head: angular brow, white eye patches, jaw and uneven teeth.
	_draw_oval(canvas, Vector2(0.0, -197.0), 31.0, 34.0, BODY, INK, 4.5)
	var eye_left := PackedVector2Array([Vector2(-29.0, -203.0), Vector2(-13.0, -219.0), Vector2(-2.0, -213.0), Vector2(-7.0, -193.0), Vector2(-25.0, -187.0)])
	var eye_right := PackedVector2Array([Vector2(29.0, -203.0), Vector2(13.0, -219.0), Vector2(2.0, -213.0), Vector2(7.0, -193.0), Vector2(25.0, -187.0)])
	var eye_open := 1.0
	if _mask_expression == "squint":
		eye_open = 0.62
	elif _mask_expression == "fear":
		eye_open = 1.24
	if _mask_blink_timer > 0.0:
		eye_open = lerpf(eye_open, 0.055, clampf(_mask_blink_timer / 0.13, 0.0, 1.0))
	eye_left = _shape_mask_eye(eye_left, Vector2(-15.0, -203.0), eye_open)
	eye_right = _shape_mask_eye(eye_right, Vector2(15.0, -203.0), eye_open)
	canvas.draw_polygon(eye_left, PackedColorArray([WEB_WHITE]))
	canvas.draw_polygon(eye_right, PackedColorArray([WEB_WHITE]))
	canvas.draw_polyline(PackedVector2Array([eye_left[0], eye_left[1], eye_left[2]]), EDGE, 2.0)
	canvas.draw_polyline(PackedVector2Array([eye_right[0], eye_right[1], eye_right[2]]), EDGE, 2.0)
	canvas.draw_polyline(PackedVector2Array([eye_left[0], eye_left[1], eye_left[2], eye_left[3], eye_left[4], eye_left[0]]), INK, 2.2)
	canvas.draw_polyline(PackedVector2Array([eye_right[0], eye_right[1], eye_right[2], eye_right[3], eye_right[4], eye_right[0]]), INK, 2.2)
	if _mask_blink_timer > 0.0:
		canvas.draw_line(Vector2(-28.0, -202.0), Vector2(-3.0, -202.0), INK, 4.0)
		canvas.draw_line(Vector2(28.0, -202.0), Vector2(3.0, -202.0), INK, 4.0)
	var jaw_drop := 12.0 + sin(_anim_time * 3.6) * 2.5
	var mouth := PackedVector2Array([Vector2(-23.0, -187.0), Vector2(-13.0, -180.0), Vector2(0.0, -181.0), Vector2(13.0, -180.0), Vector2(23.0, -187.0), Vector2(19.0, -158.0 - jaw_drop * 0.1), Vector2(8.0, -153.0 - jaw_drop * 0.1), Vector2(-7.0, -154.0 - jaw_drop * 0.1), Vector2(-19.0, -161.0 - jaw_drop * 0.1)])
	canvas.draw_polygon(mouth, PackedColorArray([Color(0.001, 0.001, 0.004)]))
	canvas.draw_polyline(PackedVector2Array([mouth[0], mouth[1], mouth[2], mouth[3], mouth[4], mouth[5], mouth[6], mouth[7], mouth[8], mouth[0]]), INK, 3.3)
	for tooth in range(8):
		var tx := -17.0 + float(tooth) * 4.7
		canvas.draw_polygon(PackedVector2Array([Vector2(tx, -185.0), Vector2(tx + 3.2, -184.0), Vector2(tx + 1.4, -174.0)]), PackedColorArray([Color(0.97, 0.98, 0.94)]))
	for tooth in range(7):
		var tx := -15.0 + float(tooth) * 4.8
		canvas.draw_polygon(PackedVector2Array([Vector2(tx, -158.0 - jaw_drop * 0.1), Vector2(tx + 3.5, -159.0 - jaw_drop * 0.1), Vector2(tx + 1.7, -168.0)]), PackedColorArray([Color(0.89, 0.92, 0.88)]))
	# Wet surface highlights and small scar-like grooves.
	for row in range(5):
		var y := -163.0 + float(row) * 12.0
		canvas.draw_line(Vector2(-43.0 + float(row) * 1.4, y), Vector2(41.0 - float(row) * 1.2, y + 3.5), Color(0.10, 0.15, 0.21, 0.76), 1.5)


func _draw_back_tendrils(canvas: CanvasItem) -> void:
	for side in [-1.0, 1.0]:
		for i in range(3):
			var wave := sin(_tendril_wave * (2.1 + float(i) * 0.36) + float(i) * 1.6 + side) * (12.0 + float(i) * 4.0)
			var root := Vector2(side * (42.0 + float(i) * 5.0), -151.0 + float(i) * 13.0)
			var reach := 125.0 + float(i) * 40.0 + (70.0 if phase == 2 else 0.0)
			var end := root + Vector2(side * reach, -72.0 - wave)
			var points := PackedVector2Array([
				root,
				root + Vector2(side * 28.0, -32.0),
				root + Vector2(side * (reach * 0.42), -78.0 + wave * 0.2),
				root + Vector2(side * (reach * 0.74), -44.0 - wave),
				end
			])
			var width := 16.0 - float(i) * 1.8
			canvas.draw_polyline(points, INK, width + 5.0)
			canvas.draw_polyline(points, BODY_LIGHT, width * 0.42)
			canvas.draw_polyline(PackedVector2Array([points[1], points[2], points[3], points[4]]), EDGE, 1.8)


func _draw_final_mass(canvas: CanvasItem) -> void:
	# The final form grows around the intact humanoid core; it never stretches
	# individual limbs or changes the character's original anatomy.
	var pulse := sin(_anim_time * 2.3) * 9.0
	for layer in range(3):
		var radius := 112.0 + float(layer) * 34.0 + pulse * (0.25 + float(layer) * 0.12)
		canvas.draw_arc(Vector2(0.0, -92.0), radius, 0.0, TAU, 72, Color(0.015, 0.024, 0.038, 0.84 - float(layer) * 0.16), 27.0 - float(layer) * 4.0)
	for i in range(9):
		var side := -1.0 if i % 2 == 0 else 1.0
		var wave := sin(_tendril_wave * (1.45 + float(i % 4) * 0.28) + float(i) * 1.17) * (25.0 + float(i % 3) * 9.0)
		var root := Vector2(side * (34.0 + float(i % 3) * 10.0), -142.0 + float(i % 4) * 23.0)
		var reach := 290.0 + float(i % 4) * 116.0
		var rise := -235.0 + float(i % 3) * 122.0
		var points := PackedVector2Array([
			root,
			root + Vector2(side * 82.0, -76.0 + wave * 0.18),
			root + Vector2(side * (reach * 0.38), rise - wave * 0.3),
			root + Vector2(side * (reach * 0.72), rise + wave),
			root + Vector2(side * reach, rise * 0.52 + wave * 0.4)
		])
		var thickness := 26.0 + float(i % 3) * 9.0
		canvas.draw_polyline(points, INK, thickness + 9.0)
		canvas.draw_polyline(points, BODY, thickness)
		canvas.draw_polyline(PackedVector2Array([points[1], points[2], points[3], points[4]]), BODY_LIGHT, 4.0)
		for node in range(3):
			var p := points[node + 1]
			canvas.draw_circle(p, 7.0 + float(i % 2) * 2.0, BODY_MID)
	# Root-like mass clings to the broken arena and reaches past both screen edges.
	for side in [-1.0, 1.0]:
		for row in range(3):
			var root := Vector2(side * (64.0 + float(row) * 13.0), -66.0 + float(row) * 31.0)
			var tip := Vector2(side * (650.0 + float(row) * 46.0), -110.0 + float(row) * 120.0 + sin(_anim_time * 1.7 + float(row)) * 30.0)
			var curve := PackedVector2Array([
				root,
				root + Vector2(side * 170.0, -38.0 + float(row) * 25.0),
				root + Vector2(side * 350.0, -22.0 + float(row) * 64.0),
				tip
			])
			canvas.draw_polyline(curve, INK, 45.0 - float(row) * 3.0)
			canvas.draw_polyline(curve, BODY, 34.0 - float(row) * 3.0)
			canvas.draw_polyline(PackedVector2Array([curve[1], curve[2], curve[3]]), BODY_LIGHT, 3.0)


func _draw_limb(canvas: CanvasItem, a: Vector2, b: Vector2, fill: Color, width: float) -> void:
	canvas.draw_line(a, b, INK, width + 5.0)
	canvas.draw_line(a, b, fill, width)
	canvas.draw_line(a + Vector2(-1.5, -2.0), b + Vector2(-1.5, -2.0), fill.lightened(0.22), maxf(1.0, width * 0.12))


func _draw_oval(canvas: CanvasItem, center: Vector2, rx: float, ry: float, fill: Color, ink: Color, outline: float) -> void:
	var points := PackedVector2Array()
	for i in range(36):
		var angle := float(i) * TAU / 36.0
		points.append(center + Vector2(cos(angle) * rx, sin(angle) * ry))
	canvas.draw_polygon(points, PackedColorArray([fill]))
	if outline > 0.0:
		points.append(points[0])
		canvas.draw_polyline(points, ink, outline)


func _shape_mask_eye(points: PackedVector2Array, center: Vector2, openness: float) -> PackedVector2Array:
	var adjusted := PackedVector2Array()
	for point in points:
		var width_scale := 1.10 if _mask_expression == "fear" else 1.0
		adjusted.append(Vector2(center.x + (point.x - center.x) * width_scale, center.y + (point.y - center.y) * openness))
	return adjusted
