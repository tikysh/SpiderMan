extends CharacterBody2D

signal health_changed(current_hp: int, maximum_hp: int)
signal defeated(boss: CharacterBody2D)

enum State {
	APPROACH,
	TELEGRAPH_BOLT,
	TELEGRAPH_WAVE,
	TELEGRAPH_CHARGE,
	TELEGRAPH_COMBO,
	TELEGRAPH_BURST,
	BOLT,
	WAVE,
	CHARGE,
	COMBO,
	BURST,
	RECOVERY,
	DEFEATED
}

const MAX_HP := 460
const GRAVITY := 1900.0
const WALK_SPEED := 152.0
const PHASE_TWO_SPEED := 218.0
const PHASE_TWO_RATIO := 0.50
const INK := Color(0.004, 0.006, 0.012)
const SUIT := Color(0.93, 0.76, 0.14)
const SUIT_DARK := Color(0.60, 0.43, 0.05)
const PADDING := Color(0.30, 0.20, 0.07)
const COPPER := Color(0.74, 0.43, 0.16)
const ARC := Color(0.50, 0.92, 1.0)
const DANGER := Color(1.0, 0.26, 0.18)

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

var _state_timer := 1.1
var _attack_index := 0
var _attack_target_x := 0.0
var _attack_facing := -1
var _anim_time := 0.0
var _hit_flash := 0.0
var _phase_two := false
var _phase_three := false
var _shorted_timer := 0.0
var _web_timer := 0.0
var _bolt_timer := 0.0
var _bolt_from_x := 0.0
var _bolt_to_x := 0.0
var _bolt_resolved := false
var _wave_timer := 0.0
var _wave_resolved := false
var _charge_hit := false
var _combo_hits := 0
var _combo_timer := 0.0
var _burst_timer := 0.0
var _burst_resolved := false
var _defeat_timer := 0.0
var _defeat_emitted := false
var _arena_left_x := 130.0
var _arena_right_x := 6950.0


func set_arena_bounds(left_x: float, right_x: float) -> void:
	_arena_left_x = minf(left_x, right_x)
	_arena_right_x = maxf(left_x, right_x)
	global_position.x = clampf(global_position.x, _arena_left_x, _arena_right_x)


func _ready() -> void:
	z_index = 18
	add_to_group("enemies")
	health_changed.emit(hp, max_hp)
	SoundFX.play_story_sfx("charge_up", 0.02, -6.0)
	var arrival := ComicPopupScript.new()
	arrival.setup(global_position + Vector2(0.0, -212.0), "HERMAN SCHULTZ  •  SHOCKER", Color(1.0, 0.86, 0.32), true, 1.15)
	get_parent().add_child(arrival)
	queue_redraw()


func _process(delta: float) -> void:
	_anim_time += delta
	_hit_flash = maxf(0.0, _hit_flash - delta)
	_web_timer = maxf(0.0, _web_timer - delta)
	_shorted_timer = maxf(0.0, _shorted_timer - delta)
	if state == State.DEFEATED:
		_defeat_timer += delta
		modulate.a = clampf(1.0 - maxf(0.0, _defeat_timer - 1.3) / 1.6, 0.0, 1.0)
		if _defeat_timer >= 1.05 and not _defeat_emitted:
			_defeat_emitted = true
			defeated.emit(self)
		if _defeat_timer >= 2.6:
			queue_free()
	queue_redraw()


func _physics_process(delta: float) -> void:
	if state == State.DEFEATED:
		velocity.y += GRAVITY * 0.55 * delta
		velocity.x = move_toward(velocity.x, 0.0, 520.0 * delta)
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
			if distance > 300.0:
				var speed := PHASE_TWO_SPEED * (1.25 if _phase_three else 1.0) if _phase_two else WALK_SPEED
				if _web_timer > 0.0 or _shorted_timer > 0.0:
					speed *= 0.5
				velocity.x = move_toward(velocity.x, signf(dx) * speed, 900.0 * delta)
			else:
				velocity.x = move_toward(velocity.x, 0.0, 1500.0 * delta)
				_begin_next_attack()
		State.TELEGRAPH_BOLT, State.TELEGRAPH_WAVE, State.TELEGRAPH_CHARGE, State.TELEGRAPH_COMBO, State.TELEGRAPH_BURST:
			velocity.x = move_toward(velocity.x, 0.0, 1700.0 * delta)
			_state_timer -= delta
			if _state_timer <= 0.0:
				_resolve_attack()
		State.BOLT:
			velocity.x = move_toward(velocity.x, 0.0, 1600.0 * delta)
			_bolt_timer += delta
			if not _bolt_resolved and _bolt_timer >= 0.20:
				_bolt_resolved = true
				_resolve_bolt_hit()
			if _bolt_timer >= 0.42:
				_enter_recovery()
		State.WAVE:
			velocity.x = move_toward(velocity.x, 0.0, 1600.0 * delta)
			_wave_timer += delta
			if not _wave_resolved and _wave_timer >= 0.18:
				_wave_resolved = true
				_resolve_wave_hit()
			if _wave_timer >= 0.48:
				_enter_recovery()
		State.CHARGE:
			velocity.x = _attack_facing * 760.0
			_state_timer -= delta
			_try_charge_hit()
			if _state_timer <= 0.0:
				_enter_recovery()
		State.COMBO:
			velocity.x = move_toward(velocity.x, 0.0, 1600.0 * delta)
			if _combo_hits > 0:
				_combo_timer -= delta
				if _combo_timer <= 0.0:
					_combo_hits -= 1
					_combo_timer = 0.17
					_combo_strike()
			else:
				_enter_recovery()
		State.BURST:
			velocity.x = move_toward(velocity.x, 0.0, 1600.0 * delta)
			_burst_timer += delta
			if not _burst_resolved and _burst_timer >= 0.16:
				_burst_resolved = true
				_resolve_burst_hit()
			if _burst_timer >= 0.42:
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
	var pattern_count := 5 if _phase_two or _phase_three else 4
	var pattern := _attack_index % pattern_count
	_attack_index += 1
	var fast := _phase_two or _phase_three
	match pattern:
		0:
			state = State.TELEGRAPH_BOLT
			_state_timer = 0.88 if not fast else 0.68
			_bolt_from_x = global_position.x
			_bolt_to_x = _attack_target_x
			SoundFX.play_story_sfx("charge_up", 0.03, -6.0)
		1:
			state = State.TELEGRAPH_WAVE
			_state_timer = 0.96 if not fast else 0.74
			SoundFX.play_story_sfx("charge_up", 0.02, -8.0)
		2:
			state = State.TELEGRAPH_CHARGE
			_state_timer = 0.90 if not fast else 0.70
			SoundFX.play_story_sfx("charge_up", 0.02, -5.0)
		3:
			state = State.TELEGRAPH_COMBO
			_state_timer = 0.80 if not fast else 0.62
			SoundFX.play_story_sfx("charge_up", 0.04, -9.0)
		_:
			state = State.TELEGRAPH_BURST
			_state_timer = 1.02 if not fast else 0.80
			SoundFX.play_story_sfx("charge_up", 0.02, -3.0)


func _resolve_attack() -> void:
	if not is_instance_valid(target_player):
		state = State.APPROACH
		return
	match state:
		State.TELEGRAPH_BOLT:
			state = State.BOLT
			_bolt_timer = 0.0
			_bolt_resolved = false
			_bolt_from_x = global_position.x
			_bolt_to_x = target_player.global_position.x
			SoundFX.play_story_sfx("vibration_shot", 0.04, -3.0)
		State.TELEGRAPH_WAVE:
			state = State.WAVE
			_wave_timer = 0.0
			_wave_resolved = false
			SoundFX.play_story_sfx("shockwave", 0.03, -3.0)
			if is_instance_valid(main_scene) and main_scene.has_method("add_shake"):
				main_scene.add_shake(7.0)
		State.TELEGRAPH_CHARGE:
			state = State.CHARGE
			_state_timer = 0.30
			_charge_hit = false
			velocity.x = _attack_facing * 760.0
			SoundFX.play_story_sfx("gauntlet_hit", 0.03, -6.0)
		State.TELEGRAPH_COMBO:
			state = State.COMBO
			_combo_hits = 3
			_combo_timer = 0.16
			SoundFX.play_story_sfx("gauntlet_hit", 0.06, -8.0)
		State.TELEGRAPH_BURST:
			state = State.BURST
			_burst_timer = 0.0
			_burst_resolved = false
			SoundFX.play_story_sfx("shockwave", 0.02, -1.0)
	if is_instance_valid(main_scene) and main_scene.has_method("add_shake"):
		main_scene.add_shake(5.0)


func _resolve_bolt_hit() -> void:
	if not is_instance_valid(target_player):
		return
	var dy := absf(target_player.global_position.y - global_position.y)
	if absf(target_player.global_position.x - _bolt_to_x) <= 96.0 and dy <= 170.0:
		_damage_player(17 if not _phase_two else 21, Vector2(signf(_bolt_to_x - _bolt_from_x) * 380.0, -240.0))


func _resolve_wave_hit() -> void:
	if not is_instance_valid(target_player):
		return
	var dx := target_player.global_position.x - global_position.x
	var dy := absf(target_player.global_position.y - global_position.y)
	var on_ground := true
	if target_player.has_method("is_on_floor"):
		on_ground = target_player.is_on_floor()
	if absf(dx) <= 440.0 and on_ground and dy <= 120.0:
		_damage_player(20 if not _phase_two else 24, Vector2(signf(dx) * 420.0, -330.0))


func _try_charge_hit() -> void:
	if _charge_hit or not is_instance_valid(target_player):
		return
	var dx := target_player.global_position.x - global_position.x
	var dy := absf(target_player.global_position.y - global_position.y)
	if absf(dx) <= 130.0 and dy <= 160.0:
		_charge_hit = true
		_damage_player(24 if not _phase_two else 28, Vector2(float(_attack_facing) * 520.0, -360.0))


func _combo_strike() -> void:
	if not is_instance_valid(target_player):
		return
	SoundFX.play_story_sfx("gauntlet_hit", 0.06, -7.0)
	var dx := target_player.global_position.x - global_position.x
	var dy := absf(target_player.global_position.y - global_position.y)
	if absf(dx) <= 205.0 and dy <= 160.0:
		_damage_player(10 if not _phase_two else 12, Vector2(float(_attack_facing) * 260.0, -180.0))


func _resolve_burst_hit() -> void:
	if not is_instance_valid(target_player):
		return
	var dx := target_player.global_position.x - global_position.x
	var dy := absf(target_player.global_position.y - global_position.y)
	if absf(dx) <= 255.0 and dy <= 210.0:
		_damage_player(26 if not _phase_two else (38 if _phase_three else 30), Vector2(signf(dx) * 520.0, -430.0))
	# The seismic burst hits the substation even when the player evades its radius.
	if is_instance_valid(main_scene) and main_scene.has_method("damage_boss_environment"):
		main_scene.damage_boss_environment(global_position.x, 1.25)


func _damage_player(amount: int, knockback: Vector2) -> void:
	if not is_instance_valid(target_player) or target_player.is_dead:
		return
	target_player.take_damage(amount, knockback)
	if is_instance_valid(main_scene) and main_scene.has_method("add_shake"):
		main_scene.add_shake(12.0 if amount >= 22 else 8.0)
	SoundFX.play_sfx("heavy", 0.03)


func _enter_recovery() -> void:
	state = State.RECOVERY
	_state_timer = 0.72 if _phase_three else (1.18 if not _phase_two else 0.98)
	_shorted_timer = _state_timer
	SoundFX.play_story_sfx("wind_rush", 0.03, -13.0)
	var open_popup := ComicPopupScript.new()
	open_popup.setup(global_position + Vector2(0.0, -206.0), "ПЕРЕЗАРЯДКА!", Color(1.0, 0.86, 0.30), false, 0.52)
	get_parent().add_child(open_popup)


func apply_web(duration: float, _symbiote: bool = false) -> void:
	if is_dead:
		return
	_web_timer = maxf(_web_timer, duration)
	_shorted_timer = maxf(_shorted_timer, duration * 0.9)
	if state == State.APPROACH:
		velocity.x *= 0.35
	SoundFX.play_sfx("thwip", 0.03)
	queue_redraw()


func is_webbed() -> bool:
	return _web_timer > 0.0 or _shorted_timer > 0.0


func is_winding_up() -> bool:
	return state in [
		State.TELEGRAPH_BOLT,
		State.TELEGRAPH_WAVE,
		State.TELEGRAPH_CHARGE,
		State.TELEGRAPH_COMBO,
		State.TELEGRAPH_BURST,
	]


func take_hit(damage: int, knockback: Vector2, heavy: bool = false) -> void:
	if is_dead or damage <= 0:
		return
	var vulnerable := _shorted_timer > 0.0 or _web_timer > 0.0 or state == State.RECOVERY
	damage = CombatEvolution.modify_incoming_damage(self, damage)
	var multiplier := 1.35 if vulnerable else 0.62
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
	burst.setup(global_position + Vector2(0.0, -96.0), Color(1.0, 0.88, 0.35) if vulnerable else Color(1.0, 0.5, 0.26), 54.0 if heavy else 36.0)
	get_parent().add_child(burst)
	if hp <= 0:
		_begin_defeat()
	elif not _phase_two and hp <= int(float(max_hp) * PHASE_TWO_RATIO):
		_phase_two = true
		_state_timer = 0.5
		SoundFX.play_story_sfx("energy_overload", 0.02, -2.0)
		var overload_popup := ComicPopupScript.new()
		overload_popup.setup(global_position + Vector2(0.0, -238.0), "ПЕРЕГРУЗКА СЕТИ!", Color(1.0, 0.45, 0.24), true, 1.0)
		get_parent().add_child(overload_popup)
	elif _phase_two and not _phase_three and hp <= int(float(max_hp) * 0.22):
		_phase_three = true
		_state_timer = 0.5
		_attack_index = 0
		var surge_popup := ComicPopupScript.new()
		surge_popup.setup(global_position + Vector2(0.0, -244.0), "GRID MELTDOWN!", Color(1.0, 0.48, 0.22), true, 1.15)
		get_parent().add_child(surge_popup)
		if is_instance_valid(main_scene) and main_scene.has_method("damage_boss_environment"):
			main_scene.damage_boss_environment(global_position.x, 1.4)


func enter_combat_stagger(duration: float) -> void:
	if is_dead:
		return
	state = State.RECOVERY
	_state_timer = duration
	_shorted_timer = duration
	velocity = Vector2.ZERO


func _can_telegraph() -> bool:
	return state in [
		State.TELEGRAPH_BOLT,
		State.TELEGRAPH_WAVE,
		State.TELEGRAPH_CHARGE,
		State.TELEGRAPH_COMBO,
		State.TELEGRAPH_BURST,
	]


func _draw() -> void:
	var breath := sin(_anim_time * 3.6) * 1.9
	var slump := clampf(_defeat_timer * 1.6, 0.0, 1.0) if state == State.DEFEATED else 0.0
	draw_set_transform(Vector2(0.0, breath + slump * 20.0), -slump * 0.5, Vector2(float(facing), 1.0))

	# Readable ground telegraphs for every dangerous strike.
	if state == State.TELEGRAPH_BOLT:
		var target_local := (_attack_target_x - global_position.x) * float(facing)
		var charge := clampf(1.0 - _state_timer / 0.9, 0.0, 1.0)
		draw_line(Vector2(58.0, -94.0), Vector2(target_local, -4.0), Color(0.44, 0.92, 1.0, 0.18 + charge * 0.32), 3.0)
		draw_circle(Vector2(target_local, -4.0), 96.0, Color(1.0, 0.24, 0.18, 0.12 + charge * 0.12))
		draw_arc(Vector2(target_local, -4.0), 96.0, 0.0, TAU, 44, Color(1.0, 0.34, 0.24, 0.9), 4.0)
		draw_arc(Vector2(target_local, -4.0), 46.0 + charge * 30.0, 0.0, TAU, 32, Color(0.55, 0.94, 1.0, 0.55), 3.0)
	elif state == State.TELEGRAPH_WAVE:
		var pulse := 0.5 + 0.5 * sin(_anim_time * 18.0)
		draw_rect(Rect2(-440.0, -14.0, 880.0, 18.0), Color(1.0, 0.30, 0.16, 0.14 + pulse * 0.12))
		draw_line(Vector2(-440.0, -4.0), Vector2(440.0, -4.0), Color(1.0, 0.42, 0.24, 0.6 + pulse * 0.3), 4.0)
		for side in [-1.0, 1.0]:
			for ring in range(3):
				var radius := 70.0 + float(ring) * 60.0 + fposmod(_anim_time * 240.0, 60.0)
				draw_arc(Vector2(float(side) * 40.0, -6.0), radius, 0.0, TAU, 36, Color(1.0, 0.38, 0.22, 0.34 - float(ring) * 0.07), 4.0)
	elif state == State.TELEGRAPH_CHARGE:
		var lane := 320.0
		draw_rect(Rect2(10.0, -12.0, lane, 18.0), Color(1.0, 0.26, 0.18, 0.18))
		draw_line(Vector2(10.0, -3.0), Vector2(lane, -3.0), Color(1.0, 0.4, 0.26, 0.86), 4.0)
		for arrow in range(3):
			var ax := 90.0 + float(arrow) * 90.0
			draw_polyline(PackedVector2Array([Vector2(ax, -22.0), Vector2(ax + 26.0, -3.0), Vector2(ax, 16.0)]), Color(1.0, 0.46, 0.3, 0.8), 4.0)
	elif state == State.TELEGRAPH_COMBO:
		var pulse2 := 0.5 + 0.5 * sin(_anim_time * 22.0)
		draw_rect(Rect2(28.0, -136.0, 196.0, 128.0), Color(1.0, 0.62, 0.18, 0.1 + pulse2 * 0.08))
		for strike in range(3):
			var sx := 96.0 + float(strike) * 58.0
			draw_line(Vector2(sx, -128.0), Vector2(sx, -10.0), Color(1.0, 0.72, 0.26, 0.66 + pulse2 * 0.24), 5.0)
	elif state == State.TELEGRAPH_BURST:
		var charge2 := clampf(1.0 - _state_timer / 1.02, 0.0, 1.0)
		draw_circle(Vector2.ZERO, 255.0, Color(1.0, 0.22, 0.16, 0.08 + charge2 * 0.12))
		draw_arc(Vector2.ZERO, 255.0 * (0.55 + charge2 * 0.45), 0.0, TAU, 64, Color(1.0, 0.32, 0.2, 0.86), 5.0)
		for tick in range(12):
			var angle := TAU * float(tick) / 12.0
			draw_line(Vector2(cos(angle), sin(angle)) * 214.0, Vector2(cos(angle), sin(angle)) * 250.0, Color(1.0, 0.5, 0.26, 0.8), 4.0)
	elif state == State.BOLT:
		var flight := clampf(_bolt_timer / 0.20, 0.0, 1.0)
		var world_x := lerpf(_bolt_from_x, _bolt_to_x, flight)
		var local_x := (world_x - global_position.x) * float(facing)
		draw_line(Vector2(local_x - float(facing) * 70.0, -92.0), Vector2(local_x, -92.0), Color(0.5, 0.94, 1.0, 0.5), 10.0)
		draw_circle(Vector2(local_x, -92.0), 22.0, Color(0.5, 0.94, 1.0, 0.34))
		draw_arc(Vector2(local_x, -92.0), 30.0 + sin(_anim_time * 40.0) * 4.0, 0.0, TAU, 28, Color(0.82, 0.98, 1.0, 0.9), 4.0)
	elif state == State.WAVE:
		var front := 90.0 + clampf(_wave_timer / 0.48, 0.0, 1.0) * 360.0
		for side in [-1.0, 1.0]:
			for ring in range(3):
				var radius2 := maxf(30.0, front - float(ring) * 46.0)
				draw_arc(Vector2.ZERO, radius2, PI if side < 0.0 else 0.0, TAU if side < 0.0 else PI, 48, Color(1.0, 0.5, 0.24, 0.7 - float(ring) * 0.18), 5.0)
		draw_rect(Rect2(-front, -16.0, front * 2.0, 14.0), Color(1.0, 0.42, 0.2, 0.22))
	elif state == State.CHARGE:
		for trail in range(4):
			var ty := -112.0 + float(trail) * 28.0
			draw_line(Vector2(-90.0 - float(trail) * 26.0, ty), Vector2(-10.0, ty), Color(0.52, 0.94, 1.0, 0.34 - float(trail) * 0.06), 6.0)
	elif state == State.COMBO:
		var swing := 1.0 - clampf(_combo_timer / 0.17, 0.0, 1.0)
		var reach := 90.0 + swing * 70.0
		draw_arc(Vector2(20.0, -92.0), reach, -0.9, 0.9, 20, Color(1.0, 0.78, 0.3, 0.62), 9.0)
		draw_arc(Vector2(20.0, -92.0), reach + 22.0, -0.7, 0.7, 20, Color(0.55, 0.94, 1.0, 0.5), 4.0)
	elif state == State.BURST:
		var burst_radius := 120.0 + clampf(_burst_timer / 0.42, 0.0, 1.0) * 150.0
		draw_arc(Vector2.ZERO, burst_radius, 0.0, TAU, 56, Color(1.0, 0.5, 0.26, 0.78), 6.0)
		draw_circle(Vector2.ZERO, burst_radius * 0.82, Color(0.55, 0.94, 1.0, 0.1))
	elif state == State.RECOVERY or state == State.DEFEATED:
		# Short-circuit sparks around the gauntlets mark the safe punish window.
		for spark in range(5):
			var spark_x := 48.0 + sin(_anim_time * 34.0 + float(spark) * 1.7) * 22.0
			var spark_y := -70.0 + cos(_anim_time * 27.0 + float(spark) * 2.1) * 26.0
			draw_line(Vector2(48.0, -70.0), Vector2(spark_x, spark_y), Color(0.82, 0.98, 1.0, 0.7), 2.0)

	_draw_shocker_body()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _begin_defeat() -> void:
	if state == State.DEFEATED:
		return
	is_dead = true
	state = State.DEFEATED
	_defeat_timer = 0.0
	_defeat_emitted = false
	velocity = Vector2(-float(facing) * 200.0, -420.0)
	SoundFX.play_story_sfx("energy_overload", 0.02, -1.0)
	if is_instance_valid(main_scene) and main_scene.has_method("add_shake"):
		main_scene.add_shake(18.0)
	var defeat_popup := ComicPopupScript.new()
	defeat_popup.setup(global_position + Vector2(0.0, -244.0), "ПЕРЧАТКИ СГОРЕЛИ!", Color(1.0, 0.88, 0.36), true, 1.05)
	get_parent().add_child(defeat_popup)


func _draw_shocker_body() -> void:
	# Herman Schultz: quilted yellow padding, brown mask and twin vibro-gauntlets.
	var charge := 0.0
	if _can_telegraph():
		charge = clampf(1.0 - _state_timer / 1.0, 0.0, 1.0)
	if state in [State.BOLT, State.CHARGE, State.COMBO, State.BURST, State.WAVE]:
		charge = 1.0
	var stride := sin(_anim_time * 9.0) * 4.6 if state == State.APPROACH else 0.0
	# Boots and padded trousers.
	draw_polygon(PackedVector2Array([Vector2(-34.0, -2.0), Vector2(-8.0, -3.0), Vector2(-6.0, 4.0), Vector2(-36.0, 5.0)]), PackedColorArray([PADDING]))
	draw_polyline(PackedVector2Array([Vector2(-34.0, -2.0), Vector2(-8.0, -3.0), Vector2(-6.0, 4.0), Vector2(-36.0, 5.0), Vector2(-34.0, -2.0)]), INK, 3.0)
	draw_polygon(PackedVector2Array([Vector2(8.0, -3.0), Vector2(34.0, -2.0), Vector2(36.0, 5.0), Vector2(6.0, 4.0)]), PackedColorArray([PADDING]))
	draw_polyline(PackedVector2Array([Vector2(8.0, -3.0), Vector2(34.0, -2.0), Vector2(36.0, 5.0), Vector2(6.0, 4.0), Vector2(8.0, -3.0)]), INK, 3.0)
	_draw_limb(Vector2(-14.0, -58.0), Vector2(-19.0, -30.0 - stride), PADDING, INK, 20.0)
	_draw_limb(Vector2(-19.0, -30.0 - stride), Vector2(-21.0, -5.0), PADDING, INK, 17.0)
	_draw_limb(Vector2(14.0, -58.0), Vector2(19.0, -30.0 + stride), PADDING, INK, 20.0)
	_draw_limb(Vector2(19.0, -30.0 + stride), Vector2(21.0, -5.0), PADDING, INK, 17.0)
	# Utility belt.
	draw_rect(Rect2(-25.0, -67.0, 50.0, 11.0), Color(0.16, 0.11, 0.05))
	draw_rect(Rect2(-25.0, -67.0, 50.0, 11.0), INK, false, 3.0)
	draw_circle(Vector2(0.0, -61.0), 5.0, COPPER)
	# Quilted vest.
	var torso := PackedVector2Array([
		Vector2(-24.0, -104.0), Vector2(24.0, -104.0), Vector2(29.0, -80.0),
		Vector2(25.0, -64.0), Vector2(-25.0, -64.0), Vector2(-29.0, -80.0)
	])
	draw_polygon(torso, PackedColorArray([SUIT]))
	draw_polyline(PackedVector2Array([torso[0], torso[1], torso[2], torso[3], torso[4], torso[5], torso[0]]), INK, 4.0)
	for quilt in range(4):
		var qy := -98.0 + float(quilt) * 10.0
		draw_line(Vector2(-22.0, qy), Vector2(22.0, qy + 6.0), Color(0.62, 0.45, 0.05, 0.7), 2.0)
		draw_line(Vector2(22.0, qy), Vector2(-22.0, qy + 6.0), Color(0.62, 0.45, 0.05, 0.55), 2.0)
	draw_line(Vector2(0.0, -104.0), Vector2(0.0, -64.0), Color(0.40, 0.28, 0.04), 2.5)
	# Shoulder pads and sleeves.
	for side in [-1.0, 1.0]:
		draw_circle(Vector2(side * 30.0, -98.0), 14.0, SUIT_DARK)
		draw_circle(Vector2(side * 30.0, -98.0), 11.5, SUIT)
		draw_arc(Vector2(side * 30.0, -98.0), 14.0, 0.0, TAU, 24, INK, 3.0)
		_draw_limb(Vector2(side * 31.0, -94.0), Vector2(side * 43.0, -78.0), SUIT, INK, 15.0)
		_draw_limb(Vector2(side * 43.0, -78.0), Vector2(side * 47.0, -66.0), SUIT, INK, 14.0)
	# Twin vibro-gauntlets with copper coils and emitters.
	for side in [-1.0, 1.0]:
		var gx: float = float(side) * 48.0
		draw_rect(Rect2(gx - 15.0, -70.0, 30.0, 32.0), COPPER)
		draw_rect(Rect2(gx - 15.0, -70.0, 30.0, 32.0), INK, false, 3.4)
		for coil in range(3):
			var cy := -65.0 + float(coil) * 9.0
			draw_line(Vector2(gx - 15.0, cy), Vector2(gx + 15.0, cy), Color(0.36, 0.20, 0.07), 3.0)
			draw_line(Vector2(gx - 13.0, cy - 2.0), Vector2(gx + 13.0, cy - 2.0), Color(0.95, 0.68, 0.32, 0.7), 1.5)
		draw_circle(Vector2(gx, -38.0), 11.0, Color(0.16, 0.10, 0.04))
		draw_circle(Vector2(gx, -38.0), 7.0, Color(0.06, 0.07, 0.09))
		if charge > 0.05:
			draw_circle(Vector2(gx, -38.0), 10.0 + charge * 12.0, Color(ARC.r, ARC.g, ARC.b, 0.10 + charge * 0.35))
			draw_arc(Vector2(gx, -38.0), 16.0 + charge * 12.0, 0.0, TAU, 26, Color(0.82, 0.98, 1.0, 0.4 + charge * 0.5), 3.0)
			for arc_index in range(3):
				var spark_angle: float = _anim_time * 26.0 + float(arc_index) * 2.1 + float(side)
				draw_line(Vector2(gx, -38.0), Vector2(gx + cos(spark_angle) * 22.0, -38.0 + sin(spark_angle) * 18.0), Color(0.86, 0.99, 1.0, 0.75), 2.0)
	# Mask: quilted cowl with a dark eye band and guarded chin.
	_draw_oval(Vector2(0.0, -119.0), 15.0, 17.0, SUIT, INK, 3.4)
	draw_rect(Rect2(-14.0, -126.0, 28.0, 11.0), Color(0.07, 0.05, 0.04))
	draw_rect(Rect2(-11.0, -123.0, 9.0, 5.0), Color(0.88, 0.98, 1.0))
	draw_rect(Rect2(2.0, -123.0, 9.0, 5.0), Color(0.88, 0.98, 1.0))
	draw_rect(Rect2(-9.0, -110.0, 18.0, 8.0), PADDING)
	draw_line(Vector2(-9.0, -106.0), Vector2(9.0, -106.0), INK, 2.0)
	for seam in range(3):
		draw_line(Vector2(-8.0 + float(seam) * 8.0, -134.0), Vector2(-8.0 + float(seam) * 8.0, -126.0), Color(0.62, 0.45, 0.05, 0.8), 2.0)
	if _hit_flash > 0.0:
		draw_circle(Vector2(0.0, -92.0), 44.0, Color(1.0, 0.95, 0.72, clampf(_hit_flash * 3.0, 0.0, 0.5)))


func _draw_limb(a: Vector2, b: Vector2, fill: Color, ink: Color, width: float) -> void:
	draw_line(a, b, ink, width + 4.0)
	draw_line(a, b, fill, width)
	draw_line(a + Vector2(-1.0, -1.6), b + Vector2(-1.0, -1.6), fill.lightened(0.22), maxf(1.0, width * 0.13))


func _draw_oval(center: Vector2, rx: float, ry: float, fill: Color, ink: Color, outline: float) -> void:
	var points := PackedVector2Array()
	for i in range(32):
		var angle := float(i) * TAU / 32.0
		points.append(center + Vector2(cos(angle) * rx, sin(angle) * ry))
	draw_polygon(points, PackedColorArray([fill]))
	if outline > 0.0:
		points.append(points[0])
		draw_polyline(points, ink, outline)
