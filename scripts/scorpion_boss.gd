extends CharacterBody2D

signal health_changed(current_hp: int, maximum_hp: int)
signal phase_changed(next_phase: int)
signal tail_disabled
signal defeated(boss: CharacterBody2D)
signal retreated(boss: CharacterBody2D)

enum State {
	INTRO,
	APPROACH,
	TELEGRAPH_SWEEP,
	SWEEP,
	TELEGRAPH_STAB,
	STAB,
	TELEGRAPH_LEAP,
	LEAP,
	TELEGRAPH_DASH,
	DASH,
	TELEGRAPH_COMBO,
	COMBO,
	TELEGRAPH_BARRAGE,
	BARRAGE,
	RECOVERY,
	STAGGER,
	DEFEATED,
	RETREAT
}

const ComicPopupScript := preload("res://scripts/comic_popup.gd")
const HitBurstScript := preload("res://scripts/hit_burst.gd")
const ScorpionProjectileScript := preload("res://scripts/scorpion_projectile.gd")

const MAX_HP := 1200
const GRAVITY := 1950.0
const PHASE_SPEEDS := [180.0, 238.0, 296.0]
const TAIL_SEGMENTS := 9
const INK := Color(0.008, 0.014, 0.021)
const ARMOR_DARK := Color(0.055, 0.19, 0.16)
const ARMOR_BASE := Color(0.12, 0.47, 0.34)
const ARMOR_LIGHT := Color(0.36, 0.82, 0.55)
const ARMOR_GLOW := Color(0.72, 1.0, 0.62)
const PURPLE := Color(0.25, 0.075, 0.25)
const METAL := Color(0.32, 0.38, 0.40)

var hp := MAX_HP
var max_hp := MAX_HP
var score_value := 2500
var is_dead := false
var target_player: CharacterBody2D = null
var main_scene: Node = null
var state: State = State.INTRO
var facing := -1
var phase := 1

var _state_timer := 1.35
var _attack_index := 0
var _attack_target_x := 0.0
var _attack_facing := 1
var _anim_time := 0.0
var _body_bob := 0.0
var _tail_sway := 0.0
var _tail_disabled_timer := 0.0
var _web_timer := 0.0
var _exposed_timer := 0.0
var _hit_flash := 0.0
var _stagger_timer := 0.0
var _death_timer := 0.0
var _leap_has_left_ground := false
var _landing_pulse := 0.0
var _tail_recoil := 0.0
var _attack_landed := false
var _dash_speed := 0.0
var _combo_step := 0
var _combo_clock := 0.0
var _barrage_clock := 0.0
var _barrage_shots_remaining := 0
var _hunt_mode := false
var _hunt_timer := 0.0

func _ready() -> void:
	z_index = 19
	add_to_group("enemies")
	emit_signal("health_changed", hp, max_hp)
	queue_redraw()

func start_hunt_mode(duration: float = 22.0, hunt_hp: int = 520) -> void:
	_hunt_mode = true
	_hunt_timer = maxf(8.0, duration)
	max_hp = maxi(240, hunt_hp)
	hp = max_hp
	phase = 1
	state = State.INTRO
	_state_timer = 0.65
	health_changed.emit(hp, max_hp)
	queue_redraw()

func get_phase() -> int:
	return phase

func get_tail_segment_count() -> int:
	return TAIL_SEGMENTS

func _process(delta: float) -> void:
	_anim_time += delta
	if _hunt_mode and not is_dead and state != State.RETREAT:
		_hunt_timer -= delta
		if _hunt_timer <= 0.0:
			_retreat_from_hunt()
	var body_rate := 2.5
	var body_amplitude := 1.2
	if state == State.APPROACH or state == State.DASH:
		body_rate = 17.0 if state == State.DASH else 8.8
		body_amplitude = 4.2 if state == State.DASH else 2.8
	elif state == State.COMBO:
		body_rate = 13.0
		body_amplitude = 2.8
	_body_bob = sin(_anim_time * body_rate) * body_amplitude
	_tail_sway = sin(_anim_time * 2.8) * 0.12
	_web_timer = maxf(0.0, _web_timer - delta)
	_exposed_timer = maxf(0.0, _exposed_timer - delta)
	_hit_flash = maxf(0.0, _hit_flash - delta)
	_tail_disabled_timer = maxf(0.0, _tail_disabled_timer - delta)
	_landing_pulse = maxf(0.0, _landing_pulse - delta)
	_tail_recoil = move_toward(_tail_recoil, 0.0, delta * 2.8)

	if state == State.DEFEATED:
		_death_timer += delta
		modulate.a = clampf(1.0 - _death_timer / 4.5, 0.0, 1.0)
		if _death_timer >= 4.5:
			queue_free()
	elif state == State.RETREAT:
		_death_timer += delta
		modulate.a = clampf(1.0 - _death_timer / 1.7, 0.0, 1.0)
		if _death_timer >= 1.7:
			queue_free()
	queue_redraw()

func _physics_process(delta: float) -> void:
	if state == State.DEFEATED:
		velocity.x = move_toward(velocity.x, 0.0, 1000.0 * delta)
		if not is_on_floor():
			velocity.y += GRAVITY * delta
		move_and_slide()
		return
	if state == State.RETREAT:
		if not is_on_floor():
			velocity.y += GRAVITY * delta
		move_and_slide()
		return

	if not is_instance_valid(target_player) or target_player.is_dead:
		velocity.x = move_toward(velocity.x, 0.0, 1000.0 * delta)
		if not is_on_floor():
			velocity.y += GRAVITY * delta
		move_and_slide()
		return

	var dx := target_player.global_position.x - global_position.x
	if absf(dx) > 9.0 and state not in [State.SWEEP, State.STAB, State.LEAP, State.DASH, State.COMBO, State.BARRAGE]:
		facing = 1 if dx > 0.0 else -1

	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0.0

	if _tail_disabled_timer > 0.0 or _web_timer > 0.0:
		velocity.x = move_toward(velocity.x, 0.0, 1400.0 * delta)

	match state:
		State.INTRO:
			velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = State.APPROACH
		State.APPROACH:
			_approach_player(delta, dx)
		State.TELEGRAPH_SWEEP, State.TELEGRAPH_STAB, State.TELEGRAPH_LEAP, State.TELEGRAPH_DASH, State.TELEGRAPH_COMBO, State.TELEGRAPH_BARRAGE:
			velocity.x = move_toward(velocity.x, 0.0, 1900.0 * delta)
			_state_timer -= delta
			if _state_timer <= 0.0:
				_resolve_telegraph()
		State.SWEEP, State.STAB:
			_state_timer -= delta
			velocity.x = move_toward(velocity.x, 0.0, 1800.0 * delta)
			if _state_timer <= 0.0:
				_enter_recovery()
		State.DASH:
			_state_timer -= delta
			velocity.x = move_toward(velocity.x, float(_attack_facing) * _dash_speed, 4200.0 * delta)
			if not _attack_landed and is_instance_valid(target_player):
				var dash_gap := absf(target_player.global_position.x - global_position.x)
				var dash_height := absf(target_player.global_position.y - global_position.y)
				if dash_gap <= 96.0 and dash_height <= 150.0:
					_attack_landed = true
					_damage_player(27 if phase == 1 else (33 if phase == 2 else 39), Vector2(float(_attack_facing) * 650.0, -350.0))
			if _state_timer <= 0.0:
				_damage_arena()
				_enter_recovery()
		State.COMBO:
			_combo_clock -= delta
			velocity.x = move_toward(velocity.x, float(_attack_facing) * 54.0, 420.0 * delta)
			if _combo_clock <= 0.0:
				if _combo_step < 3:
					_combo_step += 1
					_perform_tail_combo_strike()
					_combo_clock = 0.27 if phase == 2 else 0.19
				else:
					_enter_recovery()
		State.BARRAGE:
			_barrage_clock -= delta
			_state_timer -= delta
			velocity.x = move_toward(velocity.x, 0.0, 1800.0 * delta)
			if _barrage_shots_remaining > 0 and _barrage_clock <= 0.0:
				_fire_stinger()
				_barrage_shots_remaining -= 1
				_barrage_clock = 0.28 if phase == 2 else 0.19
			if _state_timer <= 0.0 and _barrage_shots_remaining <= 0:
				_enter_recovery()
		State.LEAP:
			if is_on_floor() and _leap_has_left_ground:
				_resolve_leap_landing()
			elif not is_on_floor():
				_leap_has_left_ground = true
		State.RECOVERY:
			velocity.x = move_toward(velocity.x, 0.0, 1800.0 * delta)
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = State.APPROACH
		State.STAGGER:
			velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)
			_stagger_timer -= delta
			if _stagger_timer <= 0.0:
				_enter_recovery()
		State.DEFEATED:
			velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)

	move_and_slide()

func _approach_player(delta: float, dx: float) -> void:
	if _tail_disabled_timer > 0.0:
		return
	var distance := absf(dx)
	if distance > 226.0:
		var speed: float = PHASE_SPEEDS[phase - 1]
		if _web_timer > 0.0:
			speed *= 0.42
		velocity.x = move_toward(velocity.x, signf(dx) * speed, 820.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 1300.0 * delta)
		if _web_timer <= 0.0:
			_begin_next_attack()

func _begin_next_attack() -> void:
	if is_dead or not is_instance_valid(target_player):
		return
	_attack_target_x = target_player.global_position.x
	_attack_facing = facing
	_attack_landed = false
	var choices: Array[State] = [State.TELEGRAPH_SWEEP, State.TELEGRAPH_STAB, State.TELEGRAPH_DASH]
	if phase >= 2:
		choices.append(State.TELEGRAPH_LEAP)
		choices.append(State.TELEGRAPH_COMBO)
		choices.append(State.TELEGRAPH_SWEEP)
	if phase >= 3:
		choices.append(State.TELEGRAPH_BARRAGE)
		choices.append(State.TELEGRAPH_DASH)
		choices.append(State.TELEGRAPH_COMBO)
	state = choices[_attack_index % choices.size()]
	_attack_index += 1
	match state:
		State.TELEGRAPH_SWEEP:
			_state_timer = 0.82 if phase == 1 else (0.68 if phase == 2 else 0.52)
		State.TELEGRAPH_STAB:
			_state_timer = 0.91 if phase == 1 else (0.73 if phase == 2 else 0.56)
		State.TELEGRAPH_LEAP:
			_state_timer = 0.92 if phase == 2 else 0.72
		State.TELEGRAPH_DASH:
			_state_timer = 0.72 if phase == 1 else (0.56 if phase == 2 else 0.43)
		State.TELEGRAPH_COMBO:
			_state_timer = 0.72 if phase == 2 else 0.54
		State.TELEGRAPH_BARRAGE:
			_state_timer = 0.76
	_tail_recoil = 0.0

func _resolve_telegraph() -> void:
	if _tail_disabled_timer > 0.0 or _web_timer > 0.0:
		_enter_recovery()
		return
	match state:
		State.TELEGRAPH_SWEEP:
			state = State.SWEEP
			_state_timer = 0.32 if phase < 3 else 0.38
			_damage_tail_sweep()
			_damage_arena()
		State.TELEGRAPH_STAB:
			state = State.STAB
			_state_timer = 0.24
			_damage_tail_stab()
			_damage_arena()
		State.TELEGRAPH_LEAP:
			state = State.LEAP
			_leap_has_left_ground = false
			velocity.x = float(_attack_facing) * (460.0 if phase == 2 else 590.0)
			velocity.y = -770.0 if phase == 2 else -900.0
			SoundFX.play_sfx("heavy", 0.03)
		State.TELEGRAPH_DASH:
			state = State.DASH
			_dash_speed = [680.0, 850.0, 1030.0][phase - 1]
			_state_timer = 0.42 if phase == 1 else (0.48 if phase == 2 else 0.54)
			velocity.x = float(_attack_facing) * _dash_speed
			velocity.y = -55.0
			SoundFX.play_sfx("wind_rush", 0.03)
		State.TELEGRAPH_COMBO:
			state = State.COMBO
			_combo_step = 0
			_combo_clock = 0.08
			velocity.x = float(_attack_facing) * 65.0
			SoundFX.play_sfx("heavy", 0.025)
		State.TELEGRAPH_BARRAGE:
			state = State.BARRAGE
			_barrage_shots_remaining = 2 if phase == 2 else 4
			_barrage_clock = 0.10
			_state_timer = 1.12 if phase == 3 else 0.82
			velocity.x = 0.0
			SoundFX.play_sfx("metal_clang", 0.025)

func _damage_tail_sweep() -> void:
	if not is_instance_valid(target_player) or target_player.is_dead:
		return
	var distance_x := absf(target_player.global_position.x - global_position.x)
	var vertical_gap := absf(target_player.global_position.y - global_position.y)
	var reach := 286.0 if phase < 3 else 342.0
	var player_is_airborne := target_player.has_method("is_on_floor") and not target_player.is_on_floor()
	if distance_x <= reach and vertical_gap <= 138.0 and not player_is_airborne:
		_damage_player(22 if phase == 1 else (27 if phase == 2 else 32), Vector2(float(_attack_facing) * 510.0, -330.0))
	_tail_recoil = 1.0

func _damage_tail_stab() -> void:
	if not is_instance_valid(target_player) or target_player.is_dead:
		return
	var delta_x := (target_player.global_position.x - global_position.x) * float(_attack_facing)
	var vertical_gap := absf(target_player.global_position.y - global_position.y)
	var reach := 405.0 if phase < 3 else 485.0
	if delta_x >= 65.0 and delta_x <= reach and vertical_gap <= 176.0:
		_damage_player(26 if phase == 1 else (32 if phase == 2 else 38), Vector2(float(_attack_facing) * 610.0, -390.0))
	_tail_recoil = 0.86

func _resolve_leap_landing() -> void:
	if _attack_landed:
		return
	_attack_landed = true
	state = State.RECOVERY
	_state_timer = 1.12 if phase == 2 else 0.86
	velocity = Vector2.ZERO
	_landing_pulse = 0.82
	SoundFX.play_sfx("boom", 0.02)
	if is_instance_valid(main_scene) and main_scene.has_method("scorpion_damage_environment"):
		main_scene.call("scorpion_damage_environment", global_position.x)
	if is_instance_valid(target_player) and not target_player.is_dead:
		var distance := absf(target_player.global_position.x - global_position.x)
		var airborne := target_player.has_method("is_on_floor") and not target_player.is_on_floor()
		if distance <= 116.0 and not airborne:
			_damage_player(24 if phase == 2 else 29, Vector2(signf(target_player.global_position.x - global_position.x) * 470.0, -470.0))
	_spawn_ground_shockwave(_attack_facing)
	if phase >= 3:
		_spawn_ground_shockwave(-_attack_facing)
	var popup := _make_popup(global_position + Vector2(0.0, -230.0), "GROUND BREAKER!", Color(1.0, 0.52, 0.18), false, 0.70)
	get_parent().add_child(popup)


func _perform_tail_combo_strike() -> void:
	_tail_recoil = 0.96
	if not is_instance_valid(target_player) or target_player.is_dead:
		return
	var delta_x := (target_player.global_position.x - global_position.x) * float(_attack_facing)
	var vertical_gap := absf(target_player.global_position.y - global_position.y)
	var airborne := target_player.has_method("is_on_floor") and not target_player.is_on_floor()
	var reach := 286.0 if phase == 2 else 340.0
	if delta_x >= 22.0 and delta_x <= reach and vertical_gap <= 156.0 and not airborne:
		var damage := 13 if _combo_step == 1 else (15 if _combo_step == 2 else 19)
		_damage_player(damage, Vector2(float(_attack_facing) * (290.0 + float(_combo_step) * 45.0), -230.0))
	if _combo_step == 3:
		_damage_arena()
		SoundFX.play_sfx("heavy", 0.025)


func _fire_stinger() -> void:
	if not is_instance_valid(target_player) or target_player.is_dead:
		return
	var shot_total := 2 if phase == 2 else 4
	var shot_index := shot_total - _barrage_shots_remaining
	var fan_offset := 0.0
	if shot_total == 2:
		fan_offset = -42.0 if shot_index == 0 else 42.0
	else:
		fan_offset = float(shot_index - 1) * 72.0
	var start := global_position + Vector2(float(_attack_facing) * 22.0, -207.0)
	var aim := target_player.global_position + Vector2(fan_offset, -48.0)
	var projectile = ScorpionProjectileScript.new()
	projectile.setup_stinger(start, aim, target_player, 12 if phase == 2 else 15, main_scene)
	get_parent().add_child(projectile)
	_tail_recoil = 0.72
	SoundFX.play_sfx("web_snap", 0.018)


func _spawn_ground_shockwave(direction: int) -> void:
	if not is_instance_valid(target_player):
		return
	var projectile = ScorpionProjectileScript.new()
	projectile.setup_shockwave(global_position + Vector2(float(direction) * 42.0, -7.0), direction, 470.0 + float(phase) * 55.0, target_player, 17 if phase == 2 else 21, main_scene)
	get_parent().add_child(projectile)

func _damage_arena() -> void:
	if is_instance_valid(main_scene) and main_scene.has_method("damage_boss_environment"):
		main_scene.call("damage_boss_environment", _attack_target_x, 1.4)
	elif is_instance_valid(main_scene) and main_scene.has_method("scorpion_damage_environment"):
		main_scene.call("scorpion_damage_environment", _attack_target_x)

func _damage_player(amount: int, knockback: Vector2) -> void:
	if not is_instance_valid(target_player) or target_player.is_dead:
		return
	target_player.take_damage(amount, knockback)
	if is_instance_valid(main_scene) and main_scene.has_method("add_shake"):
		main_scene.add_shake(10.0 if amount >= 32 else 7.0)
	SoundFX.play_sfx("heavy" if amount >= 32 else "boom", 0.03)

func _enter_recovery() -> void:
	state = State.RECOVERY
	_state_timer = (1.18 if phase == 1 else (0.94 if phase == 2 else 0.76))
	_exposed_timer = _state_timer
	velocity.x = 0.0
	_barrage_shots_remaining = 0
	_tail_recoil = maxf(_tail_recoil, 0.32)

func apply_web(duration: float, _symbiote: bool = false) -> void:
	if is_dead:
		return
	_web_timer = maxf(_web_timer, duration)
	_exposed_timer = maxf(_exposed_timer, duration * 0.85)
	_tail_disabled_timer = maxf(_tail_disabled_timer, minf(3.2, duration * 1.8))
	if state in [
		State.TELEGRAPH_SWEEP, State.TELEGRAPH_STAB, State.TELEGRAPH_LEAP,
		State.TELEGRAPH_DASH, State.TELEGRAPH_COMBO, State.TELEGRAPH_BARRAGE,
		State.SWEEP, State.STAB, State.LEAP, State.DASH, State.COMBO, State.BARRAGE
	]:
		state = State.STAGGER
		_stagger_timer = 0.58
		_barrage_shots_remaining = 0
		velocity = Vector2(-float(facing) * 205.0, -125.0)
		tail_disabled.emit()
		SoundFX.play_sfx("metal_clang", 0.02)
	elif state == State.APPROACH:
		velocity.x *= 0.22
	queue_redraw()

func is_webbed() -> bool:
	return _web_timer > 0.0 or _tail_disabled_timer > 0.0

func is_winding_up() -> bool:
	return state in [
		State.TELEGRAPH_SWEEP, State.TELEGRAPH_STAB, State.TELEGRAPH_LEAP,
		State.TELEGRAPH_DASH, State.TELEGRAPH_COMBO, State.TELEGRAPH_BARRAGE
	]

func take_hit(damage: int, knockback: Vector2, heavy: bool = false) -> void:
	if is_dead or damage <= 0:
		return
	var vulnerable := _exposed_timer > 0.0 or _web_timer > 0.0 or _tail_disabled_timer > 0.0 or state == State.RECOVERY
	var multiplier := 1.44 if vulnerable else 0.58
	if heavy:
		multiplier *= 1.10
	if _tail_disabled_timer > 0.0:
		multiplier *= 1.18
	damage = CombatEvolution.modify_incoming_damage(self, damage)
	var actual_damage := maxi(1, int(round(float(damage) * multiplier)))
	hp = maxi(0, hp - actual_damage)
	CombatEvolution.register_hit(self, actual_damage, heavy)
	_hit_flash = 0.18
	velocity.x = knockback.x * 0.15
	if not vulnerable and heavy:
		state = State.STAGGER
		_stagger_timer = 0.24
		_tail_recoil = 0.65
	emit_signal("health_changed", hp, max_hp)
	SoundFX.play_sfx("hurt", 0.025)
	var burst := HitBurstScript.new()
	burst.setup(global_position + Vector2(0.0, -105.0), Color(0.70, 1.0, 0.65) if vulnerable else Color(0.82, 0.55, 0.26), 48.0 if heavy else 32.0)
	get_parent().add_child(burst)

	var hp_ratio := float(hp) / float(max_hp)
	if _hunt_mode and hp_ratio <= 0.42:
		_retreat_from_hunt()
		return
	if phase == 1 and hp_ratio <= 0.67:
		_change_phase(2)
	elif phase == 2 and hp_ratio <= 0.34:
		_change_phase(3)
	if hp <= 0:
		_defeat()

func enter_combat_stagger(duration: float) -> void:
	if is_dead:
		return
	state = State.STAGGER
	_stagger_timer = duration
	_state_timer = duration
	velocity = Vector2.ZERO
	_barrage_shots_remaining = 0
	_tail_recoil = maxf(_tail_recoil, 0.8)
	queue_redraw()


func _change_phase(next_phase: int) -> void:
	phase = next_phase
	state = State.STAGGER
	_stagger_timer = 1.06 if next_phase == 2 else 0.92
	_state_timer = _stagger_timer
	velocity = Vector2.ZERO
	_combo_step = 0
	_barrage_shots_remaining = 0
	_tail_disabled_timer = 0.0
	_web_timer = 0.0
	_exposed_timer = 0.0
	emit_signal("phase_changed", phase)
	var message := "YOU'RE STARTING TO ANNOY ME!" if phase == 2 else "NO MORE GAMES!"
	var popup := _make_popup(global_position + Vector2(0.0, -240.0), message, Color(0.62, 1.0, 0.56), true, 1.05)
	get_parent().add_child(popup)
	SoundFX.play_sfx("heavy", 0.02)

func _defeat() -> void:
	if is_dead:
		return
	if _hunt_mode:
		_retreat_from_hunt()
		return
	is_dead = true
	state = State.DEFEATED
	velocity = Vector2(0.0, -210.0)
	_death_timer = 0.0
	emit_signal("health_changed", 0, max_hp)
	var popup := _make_popup(global_position + Vector2(0.0, -250.0), "SCORPION DOWN!", Color(0.68, 1.0, 0.58), false, 1.25)
	get_parent().add_child(popup)
	SoundFX.play_sfx("boom", 0.0)
	defeated.emit(self)

func _retreat_from_hunt() -> void:
	if is_dead or not _hunt_mode:
		return
	is_dead = true
	state = State.RETREAT
	_death_timer = 0.0
	velocity = Vector2(-float(facing) * 410.0, -535.0)
	var popup := _make_popup(global_position + Vector2(0.0, -250.0), "WE'LL FINISH THIS LATER!", Color(1.0, 0.58, 0.30), true, 1.0)
	get_parent().add_child(popup)
	retreated.emit(self)
	SoundFX.play_sfx("heavy", 0.0)


func _make_popup(pos: Vector2, message: String, color: Color, speech: bool, duration: float) -> Node:
	var popup := ComicPopupScript.new()
	popup.setup(pos, message, color, speech, duration)
	return popup

func _draw() -> void:
	var bob := _body_bob
	var flash := _hit_flash > 0.0
	var suit := Color.WHITE if flash else ARMOR_BASE
	var suit_shadow := Color(0.55, 0.62, 0.58) if flash else ARMOR_DARK
	var suit_highlight := Color.WHITE if flash else ARMOR_LIGHT
	var phase_glow := Color(0.74, 1.0, 0.55, 0.36 + 0.24 * sin(_anim_time * 8.0))
	if phase == 3:
		phase_glow = Color(1.0, 0.32, 0.12, 0.38 + 0.28 * sin(_anim_time * 12.0))
	var lean := 0.0
	if state == State.TELEGRAPH_DASH:
		lean = 0.12
	elif state == State.DASH:
		lean = -0.14
	elif state == State.LEAP:
		lean = -0.06
	draw_set_transform(Vector2.ZERO, lean, Vector2(float(facing), 1.0))

	_draw_tail(bob, suit_shadow, suit, suit_highlight, phase_glow)

	var stride := 0.0
	if state == State.APPROACH and absf(velocity.x) > 10.0:
		stride = sin(_anim_time * (10.0 if phase == 1 else 13.0)) * 11.0
	elif state == State.DASH:
		stride = sin(_anim_time * 27.0) * 17.0
	elif state == State.COMBO:
		stride = sin(_anim_time * 19.0) * 10.0
	var leg_left_hip := Vector2(-15.0, -73.0 + bob)
	var leg_right_hip := Vector2(15.0, -73.0 + bob)
	var knee_left := Vector2(-20.0 - stride, -37.0 + bob)
	var knee_right := Vector2(20.0 + stride, -39.0 + bob)
	var foot_left := Vector2(-23.0 - stride * 1.5, -5.0)
	var foot_right := Vector2(23.0 + stride * 1.5, -5.0)
	if state in [State.LEAP, State.DASH]:
		knee_left += Vector2(-9.0, -10.0)
		knee_right += Vector2(12.0, -16.0)
		foot_left += Vector2(-12.0, -18.0)
		foot_right += Vector2(18.0, -26.0)
	elif state == State.COMBO:
		knee_left += Vector2(-4.0, -6.0)
		knee_right += Vector2(8.0, -4.0)
	_draw_limb(leg_left_hip, knee_left, suit_shadow, INK, 18.0)
	_draw_limb(knee_left, foot_left, suit, INK, 15.0)
	_draw_limb(leg_right_hip, knee_right, suit, INK, 18.0)
	_draw_limb(knee_right, foot_right, suit_highlight, INK, 15.0)
	_draw_boot(foot_left, INK, suit_shadow)
	_draw_boot(foot_right, INK, suit)

	var torso := PackedVector2Array([
		Vector2(-29.0, -108.0 + bob), Vector2(-21.0, -132.0 + bob),
		Vector2(-11.0, -145.0 + bob), Vector2(13.0, -145.0 + bob),
		Vector2(25.0, -132.0 + bob), Vector2(31.0, -102.0 + bob),
		Vector2(26.0, -75.0 + bob), Vector2(14.0, -68.0 + bob),
		Vector2(-17.0, -68.0 + bob), Vector2(-28.0, -80.0 + bob)
	])
	draw_polygon(torso, PackedColorArray([suit]))
	draw_polyline(PackedVector2Array([torso[0], torso[1], torso[2], torso[3], torso[4], torso[5], torso[6], torso[7], torso[8], torso[9], torso[0]]), INK, 4.8)
	draw_polygon(PackedVector2Array([
		Vector2(-22.0, -128.0 + bob), Vector2(-9.0, -139.0 + bob),
		Vector2(1.0, -108.0 + bob), Vector2(-13.0, -88.0 + bob)
	]), PackedColorArray([suit_shadow]))
	draw_polygon(PackedVector2Array([
		Vector2(22.0, -128.0 + bob), Vector2(10.0, -139.0 + bob),
		Vector2(1.0, -108.0 + bob), Vector2(14.0, -88.0 + bob)
	]), PackedColorArray([suit_highlight]))
	draw_line(Vector2(-20.0, -98.0 + bob), Vector2(20.0, -98.0 + bob), INK, 3.0)
	draw_line(Vector2(-15.0, -91.0 + bob), Vector2(15.0, -91.0 + bob), suit_highlight, 2.2)

	# Purple neck and abdominal armor separate the human anatomy from the exoskeleton.
	draw_polygon(PackedVector2Array([
		Vector2(-11.0, -147.0 + bob), Vector2(11.0, -147.0 + bob),
		Vector2(12.0, -133.0 + bob), Vector2(-12.0, -133.0 + bob)
	]), PackedColorArray([PURPLE]))
	for plate in range(3):
		var plate_y := -86.0 + float(plate) * 9.0 + bob
		draw_line(Vector2(-17.0, plate_y), Vector2(17.0, plate_y + 2.0), suit_shadow, 2.2)
		draw_arc(Vector2(0.0, plate_y + 3.0), 17.0, PI * 0.08, PI * 0.92, 12, INK, 1.5)

	# Shoulder guards, forearm plates and a segmented mechanical gauntlet.
	var arm_swing := sin(_anim_time * 10.0) * 8.0 if state == State.APPROACH else 0.0
	var back_shoulder := Vector2(-26.0, -128.0 + bob)
	var front_shoulder := Vector2(26.0, -128.0 + bob)
	var back_elbow := back_shoulder + Vector2(-12.0, 25.0 + arm_swing)
	var back_hand := back_elbow + Vector2(-5.0, 18.0)
	var front_elbow := front_shoulder + Vector2(12.0, 25.0 - arm_swing)
	var front_hand := front_elbow + Vector2(9.0, 18.0)
	if state in [State.TELEGRAPH_DASH, State.TELEGRAPH_BARRAGE]:
		back_elbow = back_shoulder + Vector2(-20.0, 13.0)
		back_hand = back_elbow + Vector2(-10.0, -3.0)
		front_elbow = front_shoulder + Vector2(18.0, 7.0)
		front_hand = front_elbow + Vector2(25.0, -12.0)
	elif state == State.DASH:
		back_elbow = back_shoulder + Vector2(-4.0, 29.0)
		back_hand = back_elbow + Vector2(-17.0, 8.0)
		front_elbow = front_shoulder + Vector2(24.0, 10.0)
		front_hand = front_elbow + Vector2(31.0, -12.0)
	elif state == State.COMBO:
		var combo_reach := 18.0 + float(_combo_step) * 5.0
		front_elbow = front_shoulder + Vector2(combo_reach, 9.0)
		front_hand = front_elbow + Vector2(22.0, -9.0)
	_draw_limb(back_shoulder, back_elbow, PURPLE, INK, 15.0)
	_draw_limb(back_elbow, back_hand, suit_shadow, INK, 12.0)
	_draw_limb(front_shoulder, front_elbow, suit, INK, 16.0)
	_draw_limb(front_elbow, front_hand, suit_highlight, INK, 12.0)
	draw_circle(back_hand, 7.0, INK)
	draw_circle(front_hand, 7.0, INK)

	var head := Vector2(0.0, -166.0 + bob)
	_draw_oval(head, 19.0, 22.0, PURPLE, INK, 3.7)
	draw_polygon(PackedVector2Array([
		head + Vector2(-18.0, -4.0), head + Vector2(-13.0, -19.0),
		head + Vector2(0.0, -25.0), head + Vector2(15.0, -15.0),
		head + Vector2(19.0, 3.0), head + Vector2(8.0, 11.0),
		head + Vector2(-12.0, 10.0)
	]), PackedColorArray([suit_shadow]))
	draw_polyline(PackedVector2Array([
		head + Vector2(-18.0, -4.0), head + Vector2(-13.0, -19.0),
		head + Vector2(0.0, -25.0), head + Vector2(15.0, -15.0),
		head + Vector2(19.0, 3.0), head + Vector2(8.0, 11.0),
		head + Vector2(-12.0, 10.0), head + Vector2(-18.0, -4.0)
	]), INK, 3.5)
	draw_polygon(PackedVector2Array([
		head + Vector2(-13.0, -2.0), head + Vector2(-2.0, -7.0),
		head + Vector2(0.0, -1.0), head + Vector2(-12.0, 4.0)
	]), PackedColorArray([Color(0.94, 0.25, 0.16)]))
	draw_polygon(PackedVector2Array([
		head + Vector2(3.0, -7.0), head + Vector2(15.0, -2.0),
		head + Vector2(13.0, 4.0), head + Vector2(2.0, -1.0)
	]), PackedColorArray([Color(0.94, 0.25, 0.16)]))
	draw_line(head + Vector2(-8.0, 14.0), head + Vector2(8.0, 14.0), ARMOR_LIGHT, 2.2)
	draw_line(head + Vector2(-4.0, 17.0), head + Vector2(4.0, 17.0), INK, 1.6)

	if _web_timer > 0.0 or _tail_disabled_timer > 0.0:
		for web_line in range(5):
			var web_y := -142.0 + float(web_line) * 13.0
			draw_line(Vector2(-30.0, web_y), Vector2(30.0, web_y + 7.0), Color(0.02, 0.04, 0.05), 5.2)
			draw_line(Vector2(-30.0, web_y), Vector2(30.0, web_y + 7.0), Color(0.94, 0.98, 1.0), 2.3)
	if is_winding_up():
		var warn_alpha := 0.58 + 0.30 * sin(_anim_time * 15.0)
		draw_circle(Vector2(0.0, -207.0), 11.0, Color(1.0, 0.20, 0.10, warn_alpha))
		draw_arc(Vector2(0.0, -207.0), 18.0, 0.0, TAU, 22, Color(1.0, 0.35, 0.19, warn_alpha), 3.0)
		if state == State.TELEGRAPH_DASH:
			draw_line(Vector2(28.0, -18.0), Vector2(340.0, -18.0), Color(1.0, 0.20, 0.10, warn_alpha), 5.0)
			draw_line(Vector2(28.0, -7.0), Vector2(340.0, -7.0), Color(1.0, 0.55, 0.18, warn_alpha * 0.75), 2.0)
		elif state == State.TELEGRAPH_COMBO:
			draw_arc(Vector2(44.0, -110.0), 158.0, -1.2, 1.2, 24, Color(1.0, 0.28, 0.12, warn_alpha), 6.0)
		elif state == State.TELEGRAPH_BARRAGE:
			draw_arc(Vector2(0.0, -240.0), 74.0, PI, TAU, 24, Color(1.0, 0.42, 0.12, warn_alpha), 4.0)
	if state == State.DASH:
		for trail in range(3):
			var trail_y := -92.0 + float(trail) * 24.0
			draw_line(Vector2(-float(_attack_facing) * 28.0, trail_y), Vector2(-float(_attack_facing) * (92.0 + float(trail) * 22.0), trail_y + 7.0), Color(0.95, 1.0, 0.85, 0.44 - float(trail) * 0.10), 3.0)
	if state == State.COMBO:
		var slash_alpha := 0.55 + 0.30 * sin(_anim_time * 24.0)
		draw_arc(Vector2(48.0, -110.0), 108.0 + float(_combo_step) * 18.0, -1.1, 1.1, 24, Color(1.0, 0.58, 0.22, slash_alpha), 5.0)
	if _landing_pulse > 0.0:
		var pulse_progress := 1.0 - _landing_pulse / 0.72
		draw_arc(Vector2(0.0, -2.0), 40.0 + pulse_progress * 180.0, 0.0, TAU, 36, Color(0.80, 1.0, 0.60, 0.85 * (1.0 - pulse_progress)), 5.0)
	if not is_dead:
		var ratio := float(hp) / float(max_hp)
		draw_rect(Rect2(-35.0, -221.0, 70.0, 8.0), INK, true)
		draw_rect(Rect2(-33.0, -219.0, 66.0 * ratio, 4.0), Color(0.60, 1.0, 0.43), true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_tail(bob: float, dark: Color, base: Color, highlight: Color, glow: Color) -> void:
	var root := Vector2(-7.0, -121.0 + bob)
	var end_point := Vector2(-76.0 + sin(_anim_time * 2.2) * 18.0, -224.0 + sin(_anim_time * 3.4) * 12.0)
	var control_a := Vector2(-88.0, -218.0 + bob)
	var control_b := Vector2(-106.0, -255.0 + bob)
	match state:
		State.TELEGRAPH_SWEEP:
			end_point = Vector2(168.0, -222.0)
			control_a = Vector2(-18.0, -246.0)
			control_b = Vector2(112.0, -278.0)
		State.SWEEP:
			var progress := 1.0 - _state_timer / (0.32 if phase < 3 else 0.38)
			end_point = Vector2(305.0, -72.0 + progress * 24.0)
			control_a = Vector2(68.0, -278.0)
			control_b = Vector2(252.0, -228.0)
		State.TELEGRAPH_STAB:
			end_point = Vector2(184.0, -246.0)
			control_a = Vector2(25.0, -222.0)
			control_b = Vector2(112.0, -292.0)
		State.STAB:
			end_point = Vector2(clampf(absf(_attack_target_x - global_position.x), 128.0, 475.0), -103.0)
			control_a = Vector2(88.0, -273.0)
			control_b = Vector2(end_point.x * 0.72, -235.0)
		State.TELEGRAPH_LEAP:
			end_point = Vector2(104.0, -286.0)
			control_a = Vector2(-8.0, -252.0)
			control_b = Vector2(88.0, -320.0)
		State.LEAP:
			end_point = Vector2(-34.0, -265.0)
			control_a = Vector2(-90.0, -245.0)
			control_b = Vector2(-110.0, -310.0)
		State.TELEGRAPH_DASH:
			end_point = Vector2(-132.0, -230.0)
			control_a = Vector2(-104.0, -175.0)
			control_b = Vector2(-158.0, -250.0)
		State.DASH:
			end_point = Vector2(238.0, -132.0)
			control_a = Vector2(28.0, -246.0)
			control_b = Vector2(208.0, -220.0)
		State.TELEGRAPH_COMBO:
			end_point = Vector2(52.0, -310.0)
			control_a = Vector2(-92.0, -256.0)
			control_b = Vector2(26.0, -330.0)
		State.COMBO:
			end_point = Vector2(180.0 + float(_combo_step) * 34.0, -212.0 + float(_combo_step) * 56.0)
			control_a = Vector2(36.0, -270.0)
			control_b = Vector2(146.0, -258.0 + float(_combo_step) * 24.0)
		State.TELEGRAPH_BARRAGE:
			end_point = Vector2(-36.0, -342.0)
			control_a = Vector2(-102.0, -252.0)
			control_b = Vector2(34.0, -372.0)
		State.BARRAGE:
			end_point = Vector2(18.0, -362.0 + sin(_anim_time * 9.0) * 10.0)
			control_a = Vector2(-68.0, -272.0)
			control_b = Vector2(42.0, -392.0)
		State.RECOVERY, State.STAGGER:
			end_point = Vector2(-110.0, -168.0 + _tail_recoil * 26.0)
			control_a = Vector2(-72.0, -217.0)
			control_b = Vector2(-128.0, -214.0)
	if _tail_disabled_timer > 0.0:
		end_point.y += 52.0
		end_point.x -= 20.0
		control_b.y += 48.0

	var points := PackedVector2Array()
	for i in range(TAIL_SEGMENTS + 1):
		var t := float(i) / float(TAIL_SEGMENTS)
		var omt := 1.0 - t
		var point := root * (omt * omt * omt)
		point += control_a * (3.0 * omt * omt * t)
		point += control_b * (3.0 * omt * t * t)
		point += end_point * (t * t * t)
		point += Vector2(0.0, sin(_anim_time * 5.2 - t * 5.0) * 4.2 * (1.0 - t * 0.3))
		points.append(point)

	for i in range(TAIL_SEGMENTS):
		var t := float(i) / float(TAIL_SEGMENTS)
		var width := lerpf(23.0, 11.0, t)
		var a := points[i]
		var b := points[i + 1]
		var center := a.lerp(b, 0.5)
		draw_line(a, b, INK, width + 7.0, true)
		draw_line(a, b, dark, width + 3.0, true)
		draw_line(a, b, base if i % 2 == 0 else highlight.darkened(0.18), width, true)
		draw_line(a.lerp(b, 0.25) + Vector2(0.0, -2.0), a.lerp(b, 0.78) + Vector2(0.0, -2.0), highlight, maxf(2.0, width * 0.16), true)
		draw_circle(center, width * 0.25, INK)
		draw_circle(center, width * 0.13, METAL.lightened(0.16))
		if i % 2 == 0:
			draw_line(center + Vector2(-width * 0.2, -width * 0.35), center + Vector2(width * 0.2, -width * 0.35), glow, 2.0)

	var tip := points[TAIL_SEGMENTS]
	var tangent := (tip - points[TAIL_SEGMENTS - 1]).normalized()
	var normal := Vector2(-tangent.y, tangent.x)
	var stinger := PackedVector2Array([
		tip + tangent * 28.0,
		tip - tangent * 7.0 + normal * 12.0,
		tip - tangent * 6.0 - normal * 12.0
	])
	draw_polygon(stinger, PackedColorArray([Color(0.09, 0.16, 0.13)]))
	draw_polyline(PackedVector2Array([stinger[0], stinger[1], stinger[2], stinger[0]]), INK, 4.0)
	draw_line(tip - tangent * 4.0, tip + tangent * 20.0, ARMOR_GLOW, 3.0)
	draw_circle(tip, 5.0, glow)

func _draw_limb(a: Vector2, b: Vector2, fill: Color, ink: Color, width: float) -> void:
	draw_line(a, b, ink, width + 5.0, true)
	draw_line(a + Vector2(-2.0, -2.0), b + Vector2(-2.0, -2.0), fill.lightened(0.18), width, true)
	draw_line(a, b, fill, width - 2.0, true)

func _draw_boot(foot: Vector2, ink: Color, armor: Color) -> void:
	var boot := PackedVector2Array([
		foot + Vector2(-13.0, -6.0), foot + Vector2(12.0, -7.0),
		foot + Vector2(20.0, 1.0), foot + Vector2(15.0, 7.0),
		foot + Vector2(-13.0, 7.0)
	])
	draw_polygon(boot, PackedColorArray([armor]))
	draw_polyline(PackedVector2Array([boot[0], boot[1], boot[2], boot[3], boot[4], boot[0]]), ink, 3.0)
	draw_line(foot + Vector2(-7.0, -1.0), foot + Vector2(11.0, -1.0), ARMOR_LIGHT, 2.0)

func _draw_oval(center: Vector2, rx: float, ry: float, fill: Color, ink: Color, outline: float) -> void:
	var points := PackedVector2Array()
	for i in range(22):
		var angle := float(i) * TAU / 22.0
		points.append(center + Vector2(cos(angle) * rx, sin(angle) * ry))
	draw_polygon(points, PackedColorArray([fill]))
	points.append(points[0])
	draw_polyline(points, ink, outline)

