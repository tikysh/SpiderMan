extends CharacterBody2D

signal health_changed(current_hp: int, maximum_hp: int)
signal escaped(boss: CharacterBody2D)

enum State {
	APPROACH,
	TELEGRAPH_SWIPE,
	TELEGRAPH_TENDRIL,
	TELEGRAPH_SLAM,
	TELEGRAPH_ECHO,
	SWIPE,
	TENDRIL,
	SLAM,
	ECHO,
	RECOVERY,
	RETREAT
}

const MAX_HP := 440
const GRAVITY := 1900.0
const WALK_SPEED := 172.0
const PHASE_TWO_SPEED := 224.0
const INK := Color(0.001, 0.003, 0.009)
const BODY := Color(0.008, 0.014, 0.026)
const BODY_LIGHT := Color(0.055, 0.078, 0.108)
const WEB_WHITE := Color(0.93, 0.96, 1.0)

const ComicPopupScript := preload("res://scripts/comic_popup.gd")
const HitBurstScript := preload("res://scripts/hit_burst.gd")

var hp: int = MAX_HP
var max_hp: int = MAX_HP
var score_value: int = 0
var is_dead: bool = false
var target_player: CharacterBody2D
var main_scene: Node
var state: State = State.APPROACH
var facing := -1

var _state_timer := 1.25
var _attack_index := 0
var _attack_target_x := 0.0
var _attack_facing := -1
var _web_timer := 0.0
var _exposed_timer := 0.0
var _anim_time := 0.0
var _hit_flash := 0.0
var _phase_two := false
var _phase_three := false
var _echo_variant := false
var _retreat_timer := 0.0
var _escape_emitted := false
var _tendril_wave := 0.0
var _mask_blink_timer := 0.0
var _mask_blink_cooldown := 2.6
var _mask_expression := "neutral"
var _arena_left_x := 130.0
var _arena_right_x := 6950.0


func set_arena_bounds(left_x: float, right_x: float) -> void:
	_arena_left_x = minf(left_x, right_x)
	_arena_right_x = maxf(left_x, right_x)
	global_position.x = clampf(global_position.x, _arena_left_x, _arena_right_x)


func configure_echo_variant() -> void:
	_echo_variant = true
	max_hp = 520
	hp = max_hp
	_attack_index = 3


func _ready() -> void:
	z_index = 18
	add_to_group("enemies")
	health_changed.emit(hp, max_hp)
	SoundFX.play_story_sfx("venom_roar", 0.02, -5.0)
	var arrival := ComicPopupScript.new()
	arrival.setup(global_position + Vector2(0.0, -236.0), "WE ARE VENOM!", Color(0.93, 0.96, 1.0), true, 1.15)
	get_parent().add_child(arrival)
	queue_redraw()


func _process(delta: float) -> void:
	_anim_time += delta
	_tendril_wave += delta
	_web_timer = maxf(0.0, _web_timer - delta)
	_exposed_timer = maxf(0.0, _exposed_timer - delta)
	_hit_flash = maxf(0.0, _hit_flash - delta)
	_mask_blink_cooldown = maxf(0.0, _mask_blink_cooldown - delta)
	if _mask_blink_cooldown <= 0.0 and _mask_blink_timer <= 0.0:
		_mask_blink_timer = 0.14
		_mask_blink_cooldown = randf_range(2.5, 4.5)
	_mask_blink_timer = maxf(0.0, _mask_blink_timer - delta)
	if hp <= int(float(max_hp) * 0.23):
		_mask_expression = "fear"
	elif state in [State.TELEGRAPH_SWIPE, State.TELEGRAPH_TENDRIL, State.TELEGRAPH_SLAM, State.TELEGRAPH_ECHO, State.SWIPE, State.TENDRIL, State.SLAM, State.ECHO]:
		_mask_expression = "squint"
	else:
		_mask_expression = "neutral"
	if state == State.RETREAT:
		_retreat_timer += delta
		modulate.a = clampf(1.0 - maxf(0.0, _retreat_timer - 0.72) / 1.8, 0.0, 1.0)
		if _retreat_timer >= 1.25 and not _escape_emitted:
			_escape_emitted = true
			escaped.emit(self)
		if _retreat_timer >= 2.6:
			queue_free()
	queue_redraw()


func _physics_process(delta: float) -> void:
	if state == State.RETREAT:
		velocity.x = move_toward(velocity.x, -float(facing) * 390.0, 720.0 * delta)
		velocity.y += GRAVITY * 0.52 * delta
		move_and_slide()
		return
	if not is_instance_valid(target_player) or target_player.is_dead:
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
		if not is_on_floor():
			velocity.y += GRAVITY * delta
		move_and_slide()
		return

	var dx := target_player.global_position.x - global_position.x
	if absf(dx) > 8.0:
		facing = 1 if dx > 0.0 else -1
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0.0

	match state:
		State.APPROACH:
			var distance := absf(dx)
			if distance > 182.0:
				var speed := PHASE_TWO_SPEED * (1.22 if _phase_three else 1.0) if _phase_two else WALK_SPEED
				if _web_timer > 0.0:
					speed *= 0.55
				velocity.x = move_toward(velocity.x, signf(dx) * speed, 900.0 * delta)
			else:
				velocity.x = move_toward(velocity.x, 0.0, 1500.0 * delta)
				_begin_next_attack()
		State.TELEGRAPH_SWIPE, State.TELEGRAPH_TENDRIL, State.TELEGRAPH_SLAM, State.TELEGRAPH_ECHO:
			velocity.x = move_toward(velocity.x, 0.0, 1600.0 * delta)
			_state_timer -= delta
			if _state_timer <= 0.0:
				_resolve_attack()
		State.SWIPE, State.TENDRIL, State.SLAM, State.ECHO:
			velocity.x = move_toward(velocity.x, 0.0, 1400.0 * delta)
			_state_timer -= delta
			if _state_timer <= 0.0:
				_enter_recovery()
		State.RECOVERY:
			velocity.x = move_toward(velocity.x, 0.0, 1600.0 * delta)
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = State.APPROACH
	move_and_slide()
	global_position.x = clampf(global_position.x, _arena_left_x, _arena_right_x)


func _begin_next_attack() -> void:
	_attack_target_x = target_player.global_position.x
	_attack_facing = facing
	var pattern_count := 4 if _echo_variant else 3
	var pattern := _attack_index % pattern_count
	_attack_index += 1
	if pattern == 0:
		state = State.TELEGRAPH_SWIPE
		_state_timer = 0.54 if _phase_three else (0.88 if not _phase_two else 0.68)
	elif pattern == 1:
		state = State.TELEGRAPH_TENDRIL
		_state_timer = 0.62 if _phase_three else (1.02 if not _phase_two else 0.78)
	elif pattern == 2:
		state = State.TELEGRAPH_SLAM
		_state_timer = 0.66 if _phase_three else (1.12 if not _phase_two else 0.82)
	else:
		state = State.TELEGRAPH_ECHO
		_state_timer = 0.64 if _phase_three else (1.08 if not _phase_two else 0.84)
	SoundFX.play_story_sfx("sense", 0.03, -12.0)
	if state == State.TELEGRAPH_TENDRIL:
		SoundFX.play_story_sfx("symbiote", 0.02, -10.0)
	elif state == State.TELEGRAPH_SLAM:
		SoundFX.play_story_sfx("metal_crash", 0.03, -16.0)
	elif state == State.TELEGRAPH_ECHO:
		SoundFX.play_story_sfx("resonance", 0.03, -4.0)


func _resolve_attack() -> void:
	if not is_instance_valid(target_player):
		state = State.APPROACH
		return
	var dx := target_player.global_position.x - global_position.x
	var dy := absf(target_player.global_position.y - global_position.y)
	match state:
		State.TELEGRAPH_SWIPE:
			state = State.SWIPE
			_state_timer = 0.34
			if absf(dx) <= 318.0 and dy <= 155.0:
				_damage_player(17 if not _phase_two else 21, Vector2(float(_attack_facing) * 430.0, -300.0))
		State.TELEGRAPH_TENDRIL:
			state = State.TENDRIL
			_state_timer = 0.40
			if absf(dx) <= 520.0 and dy <= 210.0:
				_damage_player(16 if not _phase_two else 19, Vector2(float(_attack_facing) * 360.0, -400.0))
		State.TELEGRAPH_SLAM:
			state = State.SLAM
			_state_timer = 0.40
			if absf(target_player.global_position.x - _attack_target_x) <= 152.0 and dy <= 190.0:
				var push := signf(target_player.global_position.x - _attack_target_x)
				if is_zero_approx(push):
					push = float(_attack_facing)
				_damage_player(23 if not _phase_two else (34 if _phase_three else 27), Vector2(push * 390.0, -420.0))
			if is_instance_valid(main_scene) and main_scene.has_method("damage_boss_environment"):
				main_scene.damage_boss_environment(global_position.x, 1.25)
		State.TELEGRAPH_ECHO:
			state = State.ECHO
			_state_timer = 0.48
			if absf(dx) <= 650.0 and dy <= 145.0:
				_damage_player(18 if not _phase_two else 23, Vector2(float(_attack_facing) * 520.0, -320.0))
	SoundFX.play_story_sfx("comic_impact", 0.03, -6.0)


func _damage_player(amount: int, knockback: Vector2) -> void:
	if not is_instance_valid(target_player) or target_player.is_dead:
		return
	target_player.take_damage(amount, knockback)
	if is_instance_valid(main_scene) and main_scene.has_method("add_shake"):
		main_scene.add_shake(12.0 if amount >= 22 else 8.0)
	SoundFX.play_sfx("heavy", 0.03)


func _enter_recovery() -> void:
	state = State.RECOVERY
	_state_timer = 0.78 if _phase_three else (1.28 if not _phase_two else 1.08)
	_exposed_timer = _state_timer
	SoundFX.play_story_sfx("wind_rush", 0.03, -13.0)
	var open_popup := ComicPopupScript.new()
	open_popup.setup(global_position + Vector2(0.0, -214.0), "OPEN!", Color(0.55, 1.0, 0.82), false, 0.52)
	get_parent().add_child(open_popup)


func apply_web(duration: float, _symbiote: bool = false) -> void:
	if is_dead:
		return
	_web_timer = maxf(_web_timer, duration)
	_exposed_timer = maxf(_exposed_timer, duration * 0.9)
	if state == State.APPROACH:
		velocity.x *= 0.35
	SoundFX.play_sfx("thwip", 0.03)
	queue_redraw()


func is_webbed() -> bool:
	return _web_timer > 0.0


func is_winding_up() -> bool:
	return state in [State.TELEGRAPH_SWIPE, State.TELEGRAPH_TENDRIL, State.TELEGRAPH_SLAM, State.TELEGRAPH_ECHO]


func take_hit(damage: int, knockback: Vector2, heavy: bool = false) -> void:
	if is_dead or damage <= 0:
		return
	var vulnerable := _exposed_timer > 0.0 or _web_timer > 0.0 or state == State.RECOVERY
	damage = CombatEvolution.modify_incoming_damage(self, damage)
	var multiplier := 1.38 if vulnerable else 0.58
	if heavy:
		multiplier *= 1.12
	var actual_damage := maxi(1, int(round(float(damage) * multiplier)))
	hp = maxi(0, hp - actual_damage)
	CombatEvolution.register_hit(self, actual_damage, heavy)
	_hit_flash = 0.18
	velocity.x = knockback.x * 0.16
	health_changed.emit(hp, max_hp)
	SoundFX.play_story_sfx("comic_impact", 0.02, -3.0)
	var burst := HitBurstScript.new()
	burst.setup(global_position + Vector2(0.0, -102.0), Color(0.48, 0.84, 1.0) if vulnerable else Color(1.0, 0.46, 0.26), 54.0 if heavy else 36.0)
	get_parent().add_child(burst)
	if hp <= 0:
		_begin_retreat()
	elif not _phase_two and hp <= int(float(max_hp) * 0.52):
		_phase_two = true
		_state_timer = 0.58
		SoundFX.play_story_sfx("venom_roar", 0.02, -2.0)
		var rage_popup := ComicPopupScript.new()
		rage_popup.setup(global_position + Vector2(0.0, -246.0), "YOU MADE US ANGRY!", Color(1.0, 0.28, 0.24), true, 1.0)
		get_parent().add_child(rage_popup)
	elif _phase_two and not _phase_three and hp <= int(float(max_hp) * 0.24):
		_phase_three = true
		_state_timer = 0.42
		var final_rage := ComicPopupScript.new()
		final_rage.setup(global_position + Vector2(0.0, -252.0), "SYMBIOTE FRENZY!", Color(0.58, 1.0, 0.47), true, 1.15)
		get_parent().add_child(final_rage)
		if is_instance_valid(main_scene) and main_scene.has_method("damage_boss_environment"):
			main_scene.damage_boss_environment(global_position.x, 1.5)


func enter_combat_stagger(duration: float) -> void:
	if is_dead:
		return
	state = State.RECOVERY
	_state_timer = duration
	_exposed_timer = duration
	velocity = Vector2.ZERO


func _begin_retreat() -> void:
	if state == State.RETREAT:
		return
	is_dead = true
	state = State.RETREAT
	_retreat_timer = 0.0
	velocity = Vector2(-float(facing) * 360.0, -520.0)
	SoundFX.play_story_sfx("venom_roar", 0.02, -1.0)
	if is_instance_valid(main_scene) and main_scene.has_method("add_shake"):
		main_scene.add_shake(18.0)
	var escape_popup := ComicPopupScript.new()
	escape_popup.setup(global_position + Vector2(0.0, -260.0), "THIS ISN'T OVER!", Color(0.92, 0.95, 1.0), true, 1.0)
	get_parent().add_child(escape_popup)


func _draw() -> void:
	var breath := sin(_anim_time * 4.0) * 2.1
	var stride := sin(_anim_time * 8.2) * 5.2 if state == State.APPROACH else 0.0
	var arm_swing := sin(_anim_time * 6.0) * 0.04
	draw_set_transform(Vector2(0.0, breath), arm_swing, Vector2(float(facing), 1.0))

	# Ground telegraphs and the boss itself use clear, graphic language.
	if state == State.TELEGRAPH_SWIPE:
		draw_polygon(PackedVector2Array([Vector2(-12.0, -10.0), Vector2(288.0, -10.0), Vector2(260.0, 8.0), Vector2(-12.0, 8.0)]), PackedColorArray([Color(0.95, 0.12, 0.16, 0.24)]))
		draw_line(Vector2(0.0, -12.0), Vector2(288.0, -12.0), Color(1.0, 0.25, 0.19), 4.0)
	elif state == State.TELEGRAPH_TENDRIL:
		draw_line(Vector2(24.0, -116.0), Vector2(510.0, -116.0), Color(0.98, 0.18, 0.16, 0.30), 18.0)
		draw_line(Vector2(24.0, -116.0), Vector2(510.0, -116.0), Color(1.0, 0.34, 0.22, 0.85), 3.0)
	elif state == State.TELEGRAPH_SLAM:
		var marker_x := (_attack_target_x - global_position.x) * float(facing)
		draw_circle(Vector2(marker_x, -4.0), 152.0, Color(1.0, 0.13, 0.11, 0.16))
		draw_arc(Vector2(marker_x, -4.0), 152.0, 0.0, TAU, 48, Color(1.0, 0.3, 0.2, 0.92), 4.0)
	elif state == State.TELEGRAPH_ECHO:
		var pulse_alpha := 0.18 + 0.10 * sin(_anim_time * 15.0)
		draw_rect(Rect2(-660.0, -12.0, 1320.0, 18.0), Color(0.10, 0.84, 0.98, pulse_alpha))
		draw_line(Vector2(-660.0, -5.0), Vector2(660.0, -5.0), Color(0.26, 0.91, 1.0, 0.82), 4.0)
		draw_arc(Vector2(0.0, -8.0), 190.0, PI, TAU, 48, Color(0.55, 0.94, 1.0, 0.6), 4.0)
	elif state == State.SWIPE:
		var slash := PackedVector2Array([Vector2(18.0, -158.0), Vector2(102.0, -136.0), Vector2(248.0, -96.0), Vector2(310.0, -28.0)])
		draw_polyline(slash, INK, 24.0)
		draw_polyline(slash, Color(0.82, 0.89, 0.97, 0.88), 8.0)
		draw_polyline(PackedVector2Array([slash[1], slash[2], slash[3]]), Color(1.0, 0.30, 0.24, 0.92), 3.0)
	elif state == State.TENDRIL:
		var tendril_root := Vector2(29.0, -112.0)
		var pulse := sin(_tendril_wave * 23.0) * 13.0
		var tendril_tip := Vector2(500.0, -118.0 + pulse)
		var strike_curve := PackedVector2Array([tendril_root, Vector2(150.0, -145.0 + pulse * 0.25), Vector2(338.0, -86.0 - pulse), tendril_tip])
		draw_polyline(strike_curve, INK, 27.0)
		draw_polyline(strike_curve, BODY_LIGHT, 8.0)
		draw_line(strike_curve[1], strike_curve[3], Color(0.18, 0.22, 0.29), 2.0)
	elif state == State.SLAM:
		var slam_x := (_attack_target_x - global_position.x) * float(facing)
		draw_arc(Vector2(slam_x, -8.0), 174.0 + sin(_anim_time * 32.0) * 7.0, PI, TAU, 38, Color(1.0, 0.30, 0.20, 0.82), 5.0)
		for crack in range(5):
			var start := Vector2(slam_x + float(crack - 2) * 17.0, -10.0)
			var end := start + Vector2(float(crack - 2) * 31.0, 22.0 + float(crack % 2) * 12.0)
			draw_line(start, end, Color(0.93, 0.45, 0.28, 0.78), 3.0)
	elif state == State.ECHO:
		for ring in range(4):
			var radius := 125.0 + float(ring) * 84.0 + fposmod(_anim_time * 540.0, 84.0)
			draw_arc(Vector2(0.0, -8.0), radius, PI, TAU, 52, Color(0.28, 0.89, 1.0, 0.24 - float(ring) * 0.035), 5.0)
		draw_line(Vector2(-620.0, -6.0), Vector2(620.0, -6.0), Color(0.39, 0.94, 1.0, 0.55), 3.0)

	# Two hooked back tendrils move independently and remain attached to the shoulders.
	for side in [-1.0, 1.0]:
		var root := Vector2(side * 28.0, -112.0)
		var sway := sin(_tendril_wave * 3.2 + side) * 13.0
		var tip := root + Vector2(side * (62.0 + sway * 0.25), -64.0 - sway)
		var curve := PackedVector2Array([root, root + Vector2(side * 22.0, -26.0), root + Vector2(side * 48.0, -38.0 - sway), tip])
		draw_polyline(curve, INK, 14.0)
		draw_polyline(curve, BODY_LIGHT, 4.0)
		draw_line(curve[1], curve[3], Color(0.14, 0.18, 0.24, 0.75), 1.5)

	# Broad legs and heavy feet.
	_draw_limb(Vector2(-17.0, -53.0 - stride), Vector2(-26.0, -28.0), BODY, INK, 22.0)
	_draw_limb(Vector2(-26.0, -28.0), Vector2(-28.0, -4.0), BODY, INK, 18.0)
	_draw_limb(Vector2(17.0, -53.0 + stride), Vector2(26.0, -28.0), BODY, INK, 22.0)
	_draw_limb(Vector2(26.0, -28.0), Vector2(28.0, -4.0), BODY, INK, 18.0)
	var feet := PackedVector2Array([Vector2(-43.0, -4.0), Vector2(-16.0, -8.0), Vector2(-10.0, 0.0), Vector2(-44.0, 3.0)])
	draw_polygon(feet, PackedColorArray([BODY]))
	draw_polyline(PackedVector2Array([feet[0], feet[1], feet[2], feet[3], feet[0]]), INK, 3.0)
	var right_foot := PackedVector2Array([Vector2(16.0, -8.0), Vector2(43.0, -4.0), Vector2(44.0, 3.0), Vector2(10.0, 0.0)])
	draw_polygon(right_foot, PackedColorArray([BODY]))
	draw_polyline(PackedVector2Array([right_foot[0], right_foot[1], right_foot[2], right_foot[3], right_foot[0]]), INK, 3.0)

	# Exaggerated trapezius, pectorals and tapering waist.
	var torso := PackedVector2Array([
		Vector2(-39.0, -105.0), Vector2(-29.0, -120.0), Vector2(-13.0, -126.0),
		Vector2(13.0, -126.0), Vector2(29.0, -120.0), Vector2(39.0, -105.0),
		Vector2(44.0, -82.0), Vector2(32.0, -58.0), Vector2(18.0, -48.0),
		Vector2(-18.0, -48.0), Vector2(-32.0, -58.0), Vector2(-44.0, -82.0)
	])
	draw_polygon(torso, PackedColorArray([BODY]))
	draw_polyline(PackedVector2Array([torso[0], torso[1], torso[2], torso[3], torso[4], torso[5], torso[6], torso[7], torso[8], torso[9], torso[10], torso[11], torso[0]]), INK, 4.2)
	draw_polygon(PackedVector2Array([Vector2(-34.0, -102.0), Vector2(-7.0, -113.0), Vector2(-3.0, -91.0), Vector2(-22.0, -84.0), Vector2(-39.0, -88.0)]), PackedColorArray([BODY_LIGHT]))
	draw_polygon(PackedVector2Array([Vector2(34.0, -102.0), Vector2(7.0, -113.0), Vector2(3.0, -91.0), Vector2(22.0, -84.0), Vector2(39.0, -88.0)]), PackedColorArray([BODY_LIGHT]))
	for rib in range(3):
		var y := -78.0 + float(rib) * 9.0
		draw_line(Vector2(-24.0, y), Vector2(-7.0, y + 5.0), Color(0.10, 0.15, 0.21), 1.8)
		draw_line(Vector2(24.0, y), Vector2(7.0, y + 5.0), Color(0.10, 0.15, 0.21), 1.8)

	# White spider emblem, clearly readable against the black chest.
	var spider_paths := [
		PackedVector2Array([Vector2(0, -108), Vector2(-10, -101), Vector2(-23, -104), Vector2(-39, -112)]),
		PackedVector2Array([Vector2(0, -108), Vector2(10, -101), Vector2(23, -104), Vector2(39, -112)]),
		PackedVector2Array([Vector2(-3, -96), Vector2(-15, -90), Vector2(-28, -91), Vector2(-39, -102)]),
		PackedVector2Array([Vector2(3, -96), Vector2(15, -90), Vector2(28, -91), Vector2(39, -102)]),
		PackedVector2Array([Vector2(-2, -95), Vector2(-12, -80), Vector2(-25, -73), Vector2(-31, -62)]),
		PackedVector2Array([Vector2(2, -95), Vector2(12, -80), Vector2(25, -73), Vector2(31, -62)])
	]
	for path in spider_paths:
		draw_polyline(path, INK, 7.2)
		draw_polyline(path, WEB_WHITE, 3.8)
	draw_line(Vector2(0.0, -107.0), Vector2(0.0, -64.0), WEB_WHITE, 3.4)
	draw_line(Vector2(-3.0, -78.0), Vector2(-10.0, -68.0), WEB_WHITE, 2.2)
	draw_line(Vector2(3.0, -78.0), Vector2(10.0, -68.0), WEB_WHITE, 2.2)

	# Massive shoulders, thick forearms and individually drawn claws.
	for side in [-1.0, 1.0]:
		var shoulder := Vector2(side * 36.0, -101.0)
		var elbow := Vector2(side * 54.0, -75.0 + sin(_anim_time * 5.0 + side) * 2.5)
		var wrist := Vector2(side * 49.0, -36.0)
		_draw_limb(shoulder, elbow, BODY, INK, 27.0)
		_draw_limb(elbow, wrist, BODY, INK, 22.0)
		draw_line(shoulder + Vector2(-side * 3.0, -4.0), elbow + Vector2(-side * 4.0, -5.0), BODY_LIGHT, 3.0)
		for claw in range(4):
			var root := wrist + Vector2((float(claw) - 1.5) * 5.0, 0.0)
			var tip := root + Vector2(side * 3.0, 13.0 + float(claw % 2) * 4.0)
			_draw_limb(root, tip, BODY, INK, 5.2)
			draw_line(root, tip, BODY_LIGHT, 1.0)

	# Oversized head, blade-shaped eyes, jaw and rows of pointed teeth.
	var head_center := Vector2(0.0, -145.0)
	_draw_oval(head_center, 22.0, 24.0, BODY, INK, 3.8)
	var eye_open := 1.0
	if _mask_expression == "squint":
		eye_open = 0.64
	elif _mask_expression == "fear":
		eye_open = 1.22
	if _mask_blink_timer > 0.0:
		eye_open = lerpf(eye_open, 0.06, clampf(_mask_blink_timer / 0.14, 0.0, 1.0))
	var eye_left := _shape_mask_eye(PackedVector2Array([Vector2(-21.0, -151.0), Vector2(-10.0, -162.0), Vector2(0.0, -157.0), Vector2(-4.0, -145.0), Vector2(-17.0, -141.0)]), Vector2(-13.0, -151.0), eye_open)
	var eye_right := _shape_mask_eye(PackedVector2Array([Vector2(21.0, -151.0), Vector2(10.0, -162.0), Vector2(0.0, -157.0), Vector2(4.0, -145.0), Vector2(17.0, -141.0)]), Vector2(13.0, -151.0), eye_open)
	draw_polygon(eye_left, PackedColorArray([WEB_WHITE]))
	draw_polygon(eye_right, PackedColorArray([WEB_WHITE]))
	draw_polyline(PackedVector2Array([eye_left[0], eye_left[1], eye_left[2], eye_left[3], eye_left[4], eye_left[0]]), INK, 2.0)
	draw_polyline(PackedVector2Array([eye_right[0], eye_right[1], eye_right[2], eye_right[3], eye_right[4], eye_right[0]]), INK, 2.0)
	if _mask_blink_timer > 0.0:
		draw_line(Vector2(-22.0, -150.0), Vector2(-2.0, -150.0), INK, 3.4)
		draw_line(Vector2(22.0, -150.0), Vector2(2.0, -150.0), INK, 3.4)
	draw_polyline(PackedVector2Array([Vector2(-21.0, -151.0), Vector2(-10.0, -162.0), Vector2(0.0, -157.0)]), Color(0.22, 0.28, 0.36), 1.4)
	draw_polyline(PackedVector2Array([Vector2(21.0, -151.0), Vector2(10.0, -162.0), Vector2(0.0, -157.0)]), Color(0.22, 0.28, 0.36), 1.4)
	var jaw_drop := 14.0 + sin(_anim_time * 3.8) * 3.5
	var mouth := PackedVector2Array([Vector2(-15.0, -139.0), Vector2(-8.0, -133.0), Vector2(0.0, -134.0), Vector2(8.0, -133.0), Vector2(15.0, -139.0), Vector2(12.0, -120.0 - jaw_drop * 0.18), Vector2(4.0, -116.0 - jaw_drop * 0.18), Vector2(-5.0, -117.0 - jaw_drop * 0.18), Vector2(-12.0, -122.0 - jaw_drop * 0.18)])
	draw_polygon(mouth, PackedColorArray([Color(0.001, 0.001, 0.004)]))
	draw_polyline(PackedVector2Array([mouth[0], mouth[1], mouth[2], mouth[3], mouth[4], mouth[5], mouth[6], mouth[7], mouth[8], mouth[0]]), INK, 2.8)
	for tooth in range(7):
		var tx := -11.0 + float(tooth) * 3.4
		draw_polygon(PackedVector2Array([Vector2(tx, -137.0), Vector2(tx + 2.6, -136.0), Vector2(tx + 1.3, -128.0)]), PackedColorArray([Color(0.94, 0.95, 0.91)]))
	for tooth in range(6):
		var tx := -9.0 + float(tooth) * 3.5
		draw_polygon(PackedVector2Array([Vector2(tx, -120.0 - jaw_drop * 0.18), Vector2(tx + 2.7, -121.0 - jaw_drop * 0.18), Vector2(tx + 1.3, -127.0)]), PackedColorArray([Color(0.90, 0.92, 0.87)]))
	draw_polygon(PackedVector2Array([Vector2(-7.0, -124.0), Vector2(6.0, -124.0), Vector2(9.0, -117.0), Vector2(2.0, -113.0), Vector2(-5.0, -115.0)]), PackedColorArray([Color(0.60, 0.07, 0.13)]))
	draw_line(Vector2(-3.0, -114.0), Vector2(5.0, -116.0), Color(0.97, 0.22, 0.28), 1.3)

	# Wet highlights and web-like striations keep the surface from reading as a flat silhouette.
	for row in range(5):
		var y := -117.0 + float(row) * 12.0
		draw_line(Vector2(-26.0 + float(row) * 1.2, y), Vector2(23.0 - float(row) * 1.1, y + 3.0), Color(0.14, 0.19, 0.27, 0.76), 1.2)
	if _web_timer > 0.0:
		for i in range(4):
			var x := -34.0 + float(i) * 22.0
			draw_line(Vector2(x, -111.0), Vector2(x + 16.0, -55.0), Color(0.77, 0.84, 0.91, 0.62), 2.0)
	if _hit_flash > 0.0:
		draw_circle(head_center, 30.0, Color(0.80, 0.91, 1.0, clampf(_hit_flash * 3.0, 0.0, 0.55)))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _shape_mask_eye(points: PackedVector2Array, center: Vector2, openness: float) -> PackedVector2Array:
	var adjusted := PackedVector2Array()
	for point in points:
		var width_scale := 1.16 if _mask_expression == "fear" else 1.0
		adjusted.append(Vector2(center.x + (point.x - center.x) * width_scale, center.y + (point.y - center.y) * openness))
	return adjusted


func _draw_limb(a: Vector2, b: Vector2, fill: Color, ink: Color, width: float) -> void:
	draw_line(a, b, ink, width + 4.0)
	draw_line(a, b, fill, width)
	draw_line(a + Vector2(-1.0, -1.8), b + Vector2(-1.0, -1.8), fill.lightened(0.24), maxf(1.0, width * 0.13))


func _draw_oval(center: Vector2, rx: float, ry: float, fill: Color, ink: Color, outline: float) -> void:
	var points := PackedVector2Array()
	for i in range(32):
		var angle := float(i) * TAU / 32.0
		points.append(center + Vector2(cos(angle) * rx, sin(angle) * ry))
	draw_polygon(points, PackedColorArray([fill]))
	if outline > 0.0:
		points.append(points[0])
		draw_polyline(points, ink, outline)
