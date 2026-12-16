extends CharacterBody2D

signal stats_changed(hp: int, max_hp: int, combo: int, hype: int, max_hype: int)
signal focus_changed(focus: int, max_focus: int, boost_time: float)
signal died
signal combat_action_performed(action_id: String, step: int, confirmed: bool)

const ComicPopupScript := preload("res://scripts/comic_popup.gd")
const RepulsorBoltScript := preload("res://scripts/repulsor_bolt.gd")
const MicroMissileScript := preload("res://scripts/micro_missile.gd")
const HitBurstScript := preload("res://scripts/hit_burst.gd")

const SPEED := 400.0
const JUMP_VELOCITY := -685.0
const GRAVITY := 1750.0
const MAX_HP := 120
const MAX_HYPE := 100
const MAX_FOCUS := 100
const FOCUS_HEAL_AMOUNT := 40
const FOCUS_BOOST_DURATION := 12.0

var hero_id: String = "iron_man"
var hp: int = MAX_HP
var max_hp: int = MAX_HP
var hype: int = 0
var max_hype: int = MAX_HYPE
var focus: int = 0
var max_focus: int = MAX_FOCUS
var focus_boost_timer: float = 0.0
var _counter_buff: bool = false
var is_dead: bool = false
var facing: int = 1

var _is_hovering: bool = false
var _combo_step: int = 0
var _combo_reset_timer: float = 0.0
var _attack_timer: float = 0.0
var _attack_cooldown: float = 0.0
var _repulsor_cooldown: float = 0.0
var _dash_cooldown: float = 0.0
var _dash_timer: float = 0.0
var _dash_hit_ids: Dictionary = {}
var _missile_cooldown: float = 0.0
var _beam_line_timer: float = 0.0
var _beam_target_pos: Vector2 = Vector2.ZERO
var _unibeam_timer: float = 0.0
var _invuln_timer: float = 0.0
var _anim_time: float = 0.0
var _hit_combo_count: int = 0
var _hit_combo_expire: float = 0.0
var _quip_cooldown: float = 0.0

var main_scene: Node = null

const QUIPS_HIT := [
	"Пятница, запиши это. И выставь счёт.",
	"Броня цела. Самолюбие противника — нет.",
	"Это стоило миллион. Надеюсь, у тебя есть страховка.",
	"Классика от Старка. Автограф позже.",
	"Я бы сказал «держи», но ты уже поймал.",
	"В следующий раз попробуй переговоры. Или нет.",
	"Пятница, оцени выступление. Только честно.",
	"Это был тест системы. Система довольна.",
	"Модернизация номер один: не стоять напротив меня.",
	"У меня реактор, а у тебя — плохой день.",
	"Пожалуйста, не трогай броню. Она дороже твоей машины.",
	"И это без режима повышенной мощности.",
]

const QUIPS_DASH := [
	"Сверхзвуковой сервис!",
	"Пятница, отметь: чистое попадание.",
	"Турбо-доставка. Подпись не требуется.",
	"Осторожно, горячий металл!",
	"Проверка тормозов завершена. Твои — нет.",
	"Старк Тех: теперь с ускоренной доставкой.",
]


func _ready() -> void:
	z_index = 15
	add_to_group("player")
	emit_signal("stats_changed", hp, max_hp, _hit_combo_count, hype, max_hype)
	queue_redraw()


func set_initial_state(hp_ratio: float, start_hype: int, start_focus: int = 0) -> void:
	hp = clampi(int(round(float(max_hp) * hp_ratio)), 1, max_hp)
	hype = clampi(start_hype, 0, max_hype)
	focus = clampi(start_focus, 0, max_focus)
	emit_signal("stats_changed", hp, max_hp, _hit_combo_count, hype, max_hype)
	focus_changed.emit(focus, max_focus, focus_boost_timer)


func _physics_process(delta: float) -> void:
	if _invuln_timer > 0.0 and int(_invuln_timer * 20.0) % 2 == 0:
		modulate.a = 0.45
	else:
		modulate.a = 1.0

	if is_dead:
		velocity.y += GRAVITY * delta
		move_and_slide()
		queue_redraw()
		return

	_anim_time += delta
	_update_timers(delta)
	if Input.is_action_just_pressed("focus_heal"):
		_spend_focus_for_heal()
	if Input.is_action_just_pressed("focus_boost"):
		_spend_focus_for_boost()

	if _unibeam_timer > 0.0:
		velocity = Vector2.ZERO
		move_and_slide()
		queue_redraw()
		return

	if _dash_timer > 0.0:
		_process_jet_dash()
		move_and_slide()
		queue_redraw()
		return

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	if not is_on_floor() and Input.is_action_pressed("jump"):
		_is_hovering = true
		var hover_target := -340.0 if GameProgress.has_skill("stark_reactor_output") else -260.0
		velocity.y = move_toward(velocity.y, hover_target, (2900.0 if GameProgress.has_skill("stark_reactor_output") else 2500.0) * delta)
	elif not is_on_floor() and Input.is_action_pressed("move_down"):
		_is_hovering = false
		velocity.y += GRAVITY * 1.45 * delta
	else:
		_is_hovering = false
		if not is_on_floor():
			velocity.y += GRAVITY * delta

	var dir := Input.get_axis("move_left", "move_right")
	if _attack_timer <= 0.0:
		if dir != 0.0:
			facing = 1 if dir > 0.0 else -1
			var move_spd := SPEED * (1.24 if _is_hovering and GameProgress.has_skill("stark_reactor_output") else (1.12 if _is_hovering else 1.0))
			velocity.x = move_toward(velocity.x, dir * move_spd, 2600.0 * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, 2200.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)

	if global_position.y < 130.0:
		global_position.y = 130.0
		velocity.y = maxf(0.0, velocity.y)

	if Input.is_action_just_pressed("attack") and _attack_cooldown <= 0.0:
		_perform_attack()

	if Input.is_action_just_pressed("web_shot") and _repulsor_cooldown <= 0.0:
		_perform_repulsor()

	if Input.is_action_just_pressed("web_zip") and _dash_cooldown <= 0.0:
		_perform_jet_dash()

	if Input.is_action_just_pressed("web_pull") and _missile_cooldown <= 0.0:
		_perform_gravi_or_missile()

	if Input.is_action_just_pressed("ultimate") and hype >= max_hype:
		_perform_unibeam()

	move_and_slide()
	queue_redraw()


func _update_timers(delta: float) -> void:
	if _attack_timer > 0.0:
		_attack_timer -= delta
	if _attack_cooldown > 0.0:
		_attack_cooldown -= delta
	if _combo_reset_timer > 0.0:
		_combo_reset_timer -= delta
		if _combo_reset_timer <= 0.0:
			_combo_step = 0
	if _repulsor_cooldown > 0.0:
		_repulsor_cooldown -= delta
	if _dash_cooldown > 0.0:
		_dash_cooldown -= delta
	if _dash_timer > 0.0:
		_dash_timer -= delta
	if _missile_cooldown > 0.0:
		_missile_cooldown -= delta
	if _beam_line_timer > 0.0:
		_beam_line_timer -= delta
	if _unibeam_timer > 0.0:
		_unibeam_timer -= delta
	if _invuln_timer > 0.0:
		_invuln_timer -= delta
	if focus_boost_timer > 0.0:
		focus_boost_timer = maxf(0.0, focus_boost_timer - delta)
		focus_changed.emit(focus, max_focus, focus_boost_timer)
	if _quip_cooldown > 0.0:
		_quip_cooldown -= delta
	if _hit_combo_expire > 0.0:
		_hit_combo_expire -= delta
		if _hit_combo_expire <= 0.0 and _hit_combo_count > 0:
			_hit_combo_count = 0
			emit_signal("stats_changed", hp, max_hp, _hit_combo_count, hype, max_hype)


func _perform_attack() -> void:
	_combo_step = (_combo_step % 3) + 1
	_attack_timer = 0.21
	_attack_cooldown = 0.25
	_combo_reset_timer = 0.8
	velocity.x = facing * (240.0 if _combo_step == 3 else 150.0)

	var dmg := 18
	var kb := Vector2(facing * 260.0, -140.0)
	var word := "CLANG!"
	var word_color := Color(1.0, 0.88, 0.2)
	var shake := 5.0
	var stop_dur := 0.035
	var is_heavy := false
	var hit_radius := 88.0

	if _combo_step == 2:
		dmg = 24
		kb = Vector2(facing * 320.0, -190.0)
		word = "ZAP!"
		word_color = Color(0.35, 0.95, 1.0)
		shake = 6.5
	elif _combo_step == 3:
		dmg = 40
		kb = Vector2(facing * 450.0, -390.0)
		word = "SMASH!"
		word_color = Color(1.0, 0.35, 0.18)
		shake = 11.0
		stop_dur = 0.065
		is_heavy = true
		hit_radius = 128.0

	dmg = int(round(float(dmg) * get_focus_damage_multiplier()))
	if _counter_buff:
		dmg = int(round(float(dmg) * 2.0))
		is_heavy = true
		word = "PERFECT COUNTER!"
		_counter_buff = false
	var hit_any := false
	var hit_origin := global_position + Vector2(0.0 if _combo_step == 3 else facing * 56.0, -48.0)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.is_dead:
			continue
		var ec: Vector2 = enemy.global_position + Vector2(0, -46)
		if hit_origin.distance_to(ec) <= hit_radius:
			hit_any = true
			enemy.take_hit(dmg, kb, is_heavy)
			_register_combo_hit(11 if is_heavy else 8)
			var burst := HitBurstScript.new()
			burst.setup(ec, word_color, 48.0 if is_heavy else 32.0)
			get_parent().add_child(burst)
			_spawn_popup(ec + Vector2(randf_range(-16, 16), -32), word, word_color, false, 0.65)

	if hit_any:
		SoundFX.play_sfx("heavy" if is_heavy else "punch")
		if main_scene:
			main_scene.add_shake(shake)
			main_scene.trigger_hit_stop(stop_dur)
		SoundFX.boost_music(1.0 if is_heavy else 0.68, 3.0 if _hit_combo_count >= 6 else 2.2)
		if randf() < 0.34 and _quip_cooldown <= 0.0:
			_say_quip(QUIPS_HIT.pick_random())

	combat_action_performed.emit("ground_attack", _combo_step, hit_any)


func _perform_repulsor() -> void:
	_repulsor_cooldown = 0.23 if GameProgress.has_skill("stark_repulsor_focus") else 0.34
	SoundFX.play_sfx("repulsor")
	var bolt := RepulsorBoltScript.new()
	var start := global_position + Vector2(facing * 30.0, -60.0)
	bolt.setup(start, Vector2(facing, 0.0), self)
	get_parent().add_child(bolt)
	_spawn_popup(start + Vector2(facing * 24.0, -24.0), "PEW!", Color(0.4, 0.95, 1.0), false, 0.45)


func _perform_jet_dash() -> void:
	var perfect_dodge := CombatEvolution.is_perfect_dodge_window(self)
	if perfect_dodge:
		_add_focus(18)
		_counter_buff = true
		CombatEvolution.trigger_perfect_dodge(self)
		SoundFX.boost_music(1.0, 4.2)
		if _quip_cooldown <= 0.0 and randf() < 0.72:
			_say_quip(QUIPS_DASH.pick_random())
	_dash_cooldown = 0.62 if GameProgress.has_skill("stark_thruster_dash") else 0.78
	_dash_timer = 0.24
	_dash_hit_ids.clear()
	velocity = Vector2(facing * 920.0, -40.0)
	_invuln_timer = 0.28
	SoundFX.play_sfx("heavy", 0.15)
	SoundFX.boost_music(0.82, 2.8)
	_spawn_popup(global_position + Vector2(0, -82), "BOOST!", Color(1.0, 0.72, 0.15), false, 0.45)


func _process_jet_dash() -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.is_dead:
			continue
		var id := enemy.get_instance_id()
		if _dash_hit_ids.has(id):
			continue
		var ec: Vector2 = enemy.global_position + Vector2(0, -46)
		if (global_position + Vector2(0, -48)).distance_to(ec) <= 76.0:
			_dash_hit_ids[id] = true
			var dash_damage := 30.0 if GameProgress.has_skill("stark_thruster_dash") else 22.0
			dash_damage *= get_focus_damage_multiplier()
			enemy.take_hit(int(round(dash_damage)), Vector2(facing * 430.0, -280.0), true)
			SoundFX.boost_music(1.0, 3.2)
			combat_action_performed.emit("jet_dash_hit", 1, true)
			_register_combo_hit(9)
			var burst := HitBurstScript.new()
			burst.setup(ec, Color(1.0, 0.65, 0.18), 38.0)
			get_parent().add_child(burst)
			_spawn_popup(ec + Vector2(0, -30), "RAM!", Color(1.0, 0.7, 0.15), false, 0.55)


func _perform_gravi_or_missile() -> void:
	var best_prop: Node2D = null
	var best_prop_dist := 250.0
	for prop in get_tree().get_nodes_in_group("props"):
		if not is_instance_valid(prop) or prop.is_flying or prop.is_consumed:
			continue
		var d := global_position.distance_to(prop.global_position)
		if d < best_prop_dist:
			best_prop_dist = d
			best_prop = prop

	if best_prop:
		_missile_cooldown = 0.65
		_beam_line_timer = 0.2
		_beam_target_pos = best_prop.global_position + Vector2(0, -24)
		SoundFX.play_sfx("repulsor")
		best_prop.launch(float(facing))
		_spawn_popup(global_position + Vector2(0, -88), "GRAVI-YEET!", Color(0.4, 0.95, 1.0), false, 0.55)
		return

	_missile_cooldown = 0.82 if GameProgress.has_skill("stark_missile_payload") else 1.05
	SoundFX.play_sfx("repulsor", 0.15)
	var m := MicroMissileScript.new()
	m.setup(global_position + Vector2(facing * 26.0, -60.0), Vector2(facing, 0.0), self)
	get_parent().add_child(m)
	_spawn_popup(global_position + Vector2(0, -96), "ROCKET!", Color(1.0, 0.55, 0.2), false, 0.5)


func _perform_unibeam() -> void:
	hype = 0
	_unibeam_timer = 0.45
	_invuln_timer = 0.65
	SoundFX.play_sfx("unibeam", 0.02)
	if main_scene:
		main_scene.add_shake(16.0)
		main_scene.trigger_hit_stop(0.08)

	_say_quip("ПЯТНИЦА, ПОЛНЫЙ ЗАРЯД!")
	var beam_y := global_position.y - 58.0
	var beam_hit := false
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.is_dead:
			continue
		var ec: Vector2 = enemy.global_position + Vector2(0, -46)
		var dx := (ec.x - global_position.x) * float(facing)
		var beam_range := 980.0 if GameProgress.has_skill("stark_unibeam_core") else 820.0
		var beam_width := 145.0 if GameProgress.has_skill("stark_unibeam_core") else 105.0
		var beam_damage := 145.0 if GameProgress.has_skill("stark_unibeam_core") else 95.0
		beam_damage *= get_focus_damage_multiplier()
		if dx >= -40.0 and dx <= beam_range and absf(ec.y - beam_y) <= beam_width:
			enemy.take_hit(int(round(beam_damage)), Vector2(float(facing) * 560.0, -340.0), true)
			beam_hit = true
			var burst := HitBurstScript.new()
			burst.setup(ec, Color(0.4, 0.96, 1.0), 62.0)
			get_parent().add_child(burst)
			_register_combo_hit(0)

	combat_action_performed.emit("unibeam_hit", 1, beam_hit)
	if beam_hit:
		SoundFX.boost_music(1.0, 5.0)
	emit_signal("stats_changed", hp, max_hp, _hit_combo_count, hype, max_hype)


func on_ranged_hit(action_id: String = "ranged_hit") -> void:
	combat_action_performed.emit(action_id, 1, true)
	_register_combo_hit(9)


func _register_combo_hit(hype_gain: int) -> void:
	_hit_combo_count += 1
	_hit_combo_expire = 2.8
	hype = mini(max_hype, hype + hype_gain)
	_add_focus(7 if hype_gain <= 8 else 9)
	if _hit_combo_count > 0 and _hit_combo_count % 3 == 0:
		_add_focus(4)
	emit_signal("stats_changed", hp, max_hp, _hit_combo_count, hype, max_hype)


func _add_focus(amount: int) -> void:
	if amount <= 0:
		return
	var adjusted_gain := int(round(float(amount) * (1.25 if GameProgress.has_skill("fighter_focus") else 1.0)))
	focus = mini(max_focus, focus + adjusted_gain)
	focus_changed.emit(focus, max_focus, focus_boost_timer)


func get_focus_damage_multiplier() -> float:
	return 1.20 if focus_boost_timer > 0.0 else 1.0


func _spend_focus_for_heal() -> void:
	if focus < max_focus or hp >= max_hp or is_dead:
		return
	var restored := mini(FOCUS_HEAL_AMOUNT, max_hp - hp)
	focus = 0
	heal(restored)
	focus_changed.emit(focus, max_focus, focus_boost_timer)
	_spawn_popup(global_position + Vector2(0.0, -154.0), "SECOND WIND! +%d HP" % restored, Color(0.35, 1.0, 0.65), false, 0.9)
	SoundFX.play_sfx("pizza")


func _spend_focus_for_boost() -> void:
	if focus < max_focus or focus_boost_timer > 0.0 or is_dead:
		return
	focus = 0
	focus_boost_timer = FOCUS_BOOST_DURATION
	focus_changed.emit(focus, max_focus, focus_boost_timer)
	_spawn_popup(global_position + Vector2(0.0, -154.0), "FOCUS SURGE!  +20% DAMAGE", Color(0.35, 0.94, 1.0), false, 1.05)
	SoundFX.play_sfx("symbiote")


func take_damage(amount: int, knockback: Vector2) -> void:
	if is_dead or _invuln_timer > 0.0:
		return
	hp = max(0, hp - amount)
	_invuln_timer = 0.55
	velocity = knockback * 0.85
	_hit_combo_count = 0
	SoundFX.play_sfx("hurt")
	emit_signal("stats_changed", hp, max_hp, _hit_combo_count, hype, max_hype)
	_spawn_popup(global_position + Vector2(0, -82), "CLANG!", Color(1.0, 0.35, 0.3), false, 0.6)
	if main_scene:
		main_scene.add_shake(7.0)
	if hp <= 0:
		is_dead = true
		emit_signal("died")
		_say_quip("Батарейка села...")


func heal(amount: int) -> void:
	if is_dead:
		return
	hp = mini(max_hp, hp + amount)
	emit_signal("stats_changed", hp, max_hp, _hit_combo_count, hype, max_hype)
	_spawn_popup(global_position + Vector2(0, -90), "SHAWARMA! +%d" % amount, Color(0.3, 1.0, 0.45), false, 0.95)


func _say_quip(msg: String) -> void:
	_quip_cooldown = 2.4
	_spawn_popup(global_position + Vector2(0, -148), msg, Color.WHITE, true, 1.35)


func _spawn_popup(pos: Vector2, msg: String, col: Color, speech: bool, dur: float) -> void:
	var p := ComicPopupScript.new()
	p.setup(pos, msg, col, speech, dur)
	get_parent().add_child(p)


func _draw() -> void:
	var f := float(facing)
	var airborne := not is_on_floor()
	var running := absf(velocity.x) > 40.0 and not airborne
	var phase := _anim_time * 13.5
	var stride := sin(phase) if running else 0.0
	var bob := -absf(sin(phase)) * 3.5 if running else sin(_anim_time * 3.2) * 1.8
	var lean := (5.5 * f) if (_is_hovering or _dash_timer > 0.0 or running) else (1.5 * f)

	if _unibeam_timer > 0.0:
		var ratio := _unibeam_timer / 0.45
		var start := Vector2(lean + 12.0 * f, -60.0 + bob)
		var end_x := (980.0 if GameProgress.has_skill("stark_unibeam_core") else 820.0) * f
		draw_line(start, Vector2(end_x, -60.0 + bob), Color(0.2, 0.85, 1.0, 0.45), 68.0 * ratio)
		draw_line(start, Vector2(end_x, -60.0 + bob), Color(0.85, 0.98, 1.0, 0.95), 32.0 * ratio)

	if _beam_line_timer > 0.0:
		draw_line(Vector2(lean + 16.0 * f, -58.0), to_local(_beam_target_pos), Color(0.35, 0.95, 1.0), 4.0)

	# Ultimate Iron Man palette (Crimson + Silver-White + Gold accents)
	var red := Color(0.8, 0.14, 0.17)
	var red_dark := Color(0.48, 0.07, 0.1)
	var silver := Color(0.84, 0.87, 0.91)
	var gold := Color(0.95, 0.77, 0.22)
	var cyan := Color(0.55, 0.96, 1.0)
	var ink := Color(0.07, 0.07, 0.1)

	var hip := Vector2(0.0, -39.0 + bob)
	var sh_y := -76.0 + bob
	var shoulder_f := Vector2(lean + 8.0 * f, sh_y)
	var shoulder_b := Vector2(lean - 8.0 * f, sh_y + 1.0)

	# Jet flames when hovering/dashing
	if _is_hovering or _dash_timer > 0.0:
		var fl := 24.0 + sin(_anim_time * 40.0) * 8.0
		draw_circle(Vector2(-7.0 * f, 4.0 + fl * 0.35), 8.5, Color(1.0, 0.55, 0.12, 0.85))
		draw_circle(Vector2(7.0 * f, 4.0 + fl * 0.35), 7.5, Color(1.0, 0.92, 0.4, 0.95))

	# Back Leg
	var b_knee := Vector2((-6.0 - stride * 11.0) * f, -19.0 + bob)
	var b_foot := Vector2((-9.0 - stride * 18.0) * f, -1.0)
	if airborne:
		b_knee = Vector2(-8.0 * f, -19.0)
		b_foot = Vector2(-12.0 * f, -2.0)
	_draw_segment(hip + Vector2(-4 * f, 0), b_knee, red_dark, ink, 11.0)
	_draw_segment(b_knee, b_foot, red_dark, ink, 9.5)
	_draw_boot(b_foot, f, red_dark, ink)

	# Back Arm
	var b_elbow := shoulder_b + Vector2((-9.0 + stride * 7.0) * f, 12.0)
	var b_hand := b_elbow + Vector2((-4.0 + stride * 8.0) * f, 11.0)
	_draw_segment(shoulder_b, b_elbow, red_dark, ink, 8.5)
	_draw_segment(b_elbow, b_hand, silver, ink, 7.5)

	# Armored Tapered Torso
	var torso_pts := PackedVector2Array([
		Vector2(lean - 15.0, sh_y - 4.0),
		Vector2(lean + 15.0, sh_y - 4.0),
		Vector2(9.5, hip.y + 2.0),
		Vector2(-9.5, hip.y + 2.0),
	])
	draw_polygon(torso_pts, PackedColorArray([red]))
	var chest_plate := PackedVector2Array([
		Vector2(lean - 11.0, sh_y - 1.0),
		Vector2(lean + 12.0, sh_y - 1.0),
		Vector2(8.0, sh_y + 18.0),
		Vector2(-8.0, sh_y + 18.0),
	])
	draw_polygon(chest_plate, PackedColorArray([gold]))
	draw_polyline(PackedVector2Array([torso_pts[0], torso_pts[1], torso_pts[2], torso_pts[3], torso_pts[0]]), ink, 2.0)

	# Arc Reactor glow
	var arc := Vector2(lean + 3.0 * f, sh_y + 10.0)
	draw_circle(arc, 9.0, Color(0.35, 0.92, 1.0, 0.35))
	draw_circle(arc, 5.8, ink)
	draw_circle(arc, 4.2, cyan)
	draw_circle(arc, 2.0, Color.WHITE)

	# Front Leg
	var f_knee := Vector2((7.0 + stride * 12.0) * f, -19.0 + bob)
	var f_foot := Vector2((10.0 + stride * 18.0) * f, -1.0)
	if airborne:
		f_knee = Vector2(12.0 * f, -26.0)
		f_foot = Vector2(8.0 * f, -8.0)
	_draw_segment(hip + Vector2(4 * f, 0), f_knee, gold, ink, 11.5)
	_draw_segment(f_knee, f_foot, red, ink, 9.8)
	_draw_boot(f_foot, f, red, ink)

	# Angular Iron Man Helmet (crimson + silver/gold faceplate + glowing eye slit)
	var head_c := Vector2(lean + 3.0 * f, sh_y - 17.0)
	_draw_oval(head_c, 13.0, 15.0, red, ink)
	var plate := PackedVector2Array([
		head_c + Vector2(1.0 * f, -10.0),
		head_c + Vector2(12.0 * f, -7.0),
		head_c + Vector2(11.0 * f, 9.0),
		head_c + Vector2(1.0 * f, 11.0),
	])
	draw_polygon(plate, PackedColorArray([silver]))
	draw_polyline(PackedVector2Array([plate[0], plate[1], plate[2], plate[3], plate[0]]), ink, 1.8)
	draw_line(head_c + Vector2(4.0 * f, -3.0), head_c + Vector2(11.0 * f, -4.0), cyan, 3.0)

	# Shoulder Pauldron + Front Arm
	draw_circle(shoulder_f, 7.5, ink)
	draw_circle(shoulder_f, 5.6, silver)
	var f_elbow := shoulder_f + Vector2((9.0 - stride * 7.0) * f, 12.0)
	var f_hand := f_elbow + Vector2((10.0 - stride * 7.0) * f, 4.0)
	if _attack_timer > 0.0:
		if _combo_step == 3:
			f_elbow = shoulder_f + Vector2(16.0 * f, 6.0)
			f_hand = f_elbow + Vector2(14.0 * f, 26.0)
		else:
			f_elbow = shoulder_f + Vector2(18.0 * f, 2.0)
			f_hand = f_elbow + Vector2(22.0 * f, -1.0)
	_draw_segment(shoulder_f, f_elbow, gold, ink, 9.0)
	_draw_segment(f_elbow, f_hand, red, ink, 8.0)
	draw_circle(f_hand, 5.5, ink)
	draw_circle(f_hand, 3.8, gold)


func _draw_segment(a: Vector2, b: Vector2, col: Color, ink: Color, width: float) -> void:
	draw_line(a, b, ink, width + 3.4)
	draw_line(a, b, col, width)


func _draw_boot(ankle: Vector2, f: float, col: Color, ink: Color) -> void:
	var pts := PackedVector2Array([
		ankle + Vector2(-4.5 * f, -3.0),
		ankle + Vector2(10.0 * f, 1.0),
		ankle + Vector2(11.5 * f, 4.0),
		ankle + Vector2(-5.5 * f, 4.0),
	])
	draw_polygon(pts, PackedColorArray([col]))
	draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]]), ink, 1.8)


func _draw_oval(c: Vector2, rx: float, ry: float, fill: Color, ink: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(18):
		var a := float(i) * TAU / 18.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	draw_polygon(pts, PackedColorArray([fill]))
	var ring := PackedVector2Array()
	for p in pts:
		ring.append(p)
	ring.append(pts[0])
	draw_polyline(ring, ink, 2.0)
