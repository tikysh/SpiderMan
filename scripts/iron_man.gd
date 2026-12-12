extends CharacterBody2D

signal stats_changed(hp: int, max_hp: int, combo: int, hype: int, max_hype: int)
signal died

const ComicPopupScript := preload("res://scripts/comic_popup.gd")
const RepulsorBoltScript := preload("res://scripts/repulsor_bolt.gd")
const MicroMissileScript := preload("res://scripts/micro_missile.gd")
const HitBurstScript := preload("res://scripts/hit_burst.gd")

const SPEED := 395.0
const JUMP_VELOCITY := -680.0
const GRAVITY := 1750.0
const MAX_HP := 120
const MAX_HYPE := 100

var hero_id: String = "iron_man"
var hp: int = MAX_HP
var max_hp: int = MAX_HP
var hype: int = 0
var max_hype: int = MAX_HYPE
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
	"Пятница, запиши это!",
	"Броня 100% титан!",
	"Это стоило миллион!",
	"Классика от Старка!",
]


func _ready() -> void:
	z_index = 15
	add_to_group("player")
	emit_signal("stats_changed", hp, max_hp, _hit_combo_count, hype, max_hype)
	queue_redraw()


func set_initial_state(hp_ratio: float, start_hype: int) -> void:
	hp = clampi(int(round(float(max_hp) * hp_ratio)), 1, max_hp)
	hype = clampi(start_hype, 0, max_hype)
	emit_signal("stats_changed", hp, max_hp, _hit_combo_count, hype, max_hype)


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

	# Jump & Jetpack Hover/Flight
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	if not is_on_floor() and Input.is_action_pressed("jump"):
		_is_hovering = true
		velocity.y = move_toward(velocity.y, -260.0, 2500.0 * delta)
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
			var move_spd := SPEED * (1.12 if _is_hovering else 1.0)
			velocity.x = move_toward(velocity.x, dir * move_spd, 2600.0 * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, 2200.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)

	# Keep above ceiling bounds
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
	var hit_radius := 84.0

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
		hit_radius = 122.0

	var hit_any := false
	var hit_origin := global_position + Vector2(0.0 if _combo_step == 3 else facing * 54.0, -44.0)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.is_dead:
			continue
		var ec: Vector2 = enemy.global_position + Vector2(0, -40)
		if hit_origin.distance_to(ec) <= hit_radius:
			hit_any = true
			enemy.take_hit(dmg, kb, is_heavy)
			_register_combo_hit(11 if is_heavy else 8)
			var burst := HitBurstScript.new()
			burst.setup(ec, word_color, 48.0 if is_heavy else 32.0)
			get_parent().add_child(burst)
			_spawn_popup(ec + Vector2(randf_range(-16, 16), -30), word, word_color, false, 0.65)

	if hit_any:
		SoundFX.play_sfx("heavy" if is_heavy else "punch")
		if main_scene:
			main_scene.add_shake(shake)
			main_scene.trigger_hit_stop(stop_dur)
		if randf() < 0.35 and _quip_cooldown <= 0.0:
			_say_quip(QUIPS_HIT.pick_random())


func _perform_repulsor() -> void:
	_repulsor_cooldown = 0.34
	SoundFX.play_sfx("repulsor")
	var bolt := RepulsorBoltScript.new()
	var start := global_position + Vector2(facing * 28.0, -54.0)
	bolt.setup(start, Vector2(facing, 0.0), self)
	get_parent().add_child(bolt)
	_spawn_popup(start + Vector2(facing * 24.0, -24.0), "PEW!", Color(0.4, 0.95, 1.0), false, 0.45)


func _perform_jet_dash() -> void:
	_dash_cooldown = 0.78
	_dash_timer = 0.24
	_dash_hit_ids.clear()
	velocity = Vector2(facing * 920.0, -40.0)
	_invuln_timer = 0.28
	SoundFX.play_sfx("heavy", 0.15)
	_spawn_popup(global_position + Vector2(0, -72), "BOOST!", Color(1.0, 0.72, 0.15), false, 0.45)


func _process_jet_dash() -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.is_dead:
			continue
		var id := enemy.get_instance_id()
		if _dash_hit_ids.has(id):
			continue
		var ec: Vector2 = enemy.global_position + Vector2(0, -40)
		if (global_position + Vector2(0, -44)).distance_to(ec) <= 72.0:
			_dash_hit_ids[id] = true
			enemy.take_hit(22, Vector2(facing * 380.0, -250.0), true)
			_register_combo_hit(9)
			var burst := HitBurstScript.new()
			burst.setup(ec, Color(1.0, 0.65, 0.18), 38.0)
			get_parent().add_child(burst)
			_spawn_popup(ec + Vector2(0, -28), "RAM!", Color(1.0, 0.7, 0.15), false, 0.55)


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
		_spawn_popup(global_position + Vector2(0, -82), "GRAVI-YEET!", Color(0.4, 0.95, 1.0), false, 0.55)
		return

	_missile_cooldown = 1.05
	SoundFX.play_sfx("repulsor", 0.15)
	var m := MicroMissileScript.new()
	m.setup(global_position + Vector2(facing * 26.0, -56.0), Vector2(facing, 0.0), self)
	get_parent().add_child(m)
	_spawn_popup(global_position + Vector2(0, -88), "ROCKET!", Color(1.0, 0.55, 0.2), false, 0.5)


func _perform_unibeam() -> void:
	hype = 0
	_unibeam_timer = 0.45
	_invuln_timer = 0.65
	SoundFX.play_sfx("unibeam", 0.02)
	if main_scene:
		main_scene.add_shake(16.0)
		main_scene.trigger_hit_stop(0.08)

	_say_quip("ПЯТНИЦА, ПОЛНЫЙ ЗАРЯД!")
	var beam_y := global_position.y - 52.0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.is_dead:
			continue
		var ec: Vector2 = enemy.global_position + Vector2(0, -40)
		var dx := (ec.x - global_position.x) * float(facing)
		if dx >= -40.0 and dx <= 820.0 and absf(ec.y - beam_y) <= 95.0:
			enemy.take_hit(95, Vector2(float(facing) * 560.0, -340.0), true)
			var burst := HitBurstScript.new()
			burst.setup(ec, Color(0.4, 0.96, 1.0), 62.0)
			get_parent().add_child(burst)
			_register_combo_hit(0)

	emit_signal("stats_changed", hp, max_hp, _hit_combo_count, hype, max_hype)


func on_ranged_hit() -> void:
	_register_combo_hit(9)


func _register_combo_hit(hype_gain: int) -> void:
	_hit_combo_count += 1
	_hit_combo_expire = 2.8
	hype = mini(max_hype, hype + hype_gain)
	emit_signal("stats_changed", hp, max_hp, _hit_combo_count, hype, max_hype)


func take_damage(amount: int, knockback: Vector2) -> void:
	if is_dead or _invuln_timer > 0.0:
		return
	hp = max(0, hp - amount)
	_invuln_timer = 0.55
	velocity = knockback * 0.85
	_hit_combo_count = 0
	SoundFX.play_sfx("hurt")
	emit_signal("stats_changed", hp, max_hp, _hit_combo_count, hype, max_hype)
	_spawn_popup(global_position + Vector2(0, -72), "CLANG!", Color(1.0, 0.35, 0.3), false, 0.6)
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
	_spawn_popup(global_position + Vector2(0, -82), "SHAWARMA / PIZZA! +%d" % amount, Color(0.3, 1.0, 0.45), false, 0.95)


func _say_quip(msg: String) -> void:
	_quip_cooldown = 2.4
	_spawn_popup(global_position + Vector2(0, -140), msg, Color.WHITE, true, 1.35)


func _spawn_popup(pos: Vector2, msg: String, col: Color, speech: bool, dur: float) -> void:
	var p := ComicPopupScript.new()
	p.setup(pos, msg, col, speech, dur)
	get_parent().add_child(p)


func _draw() -> void:
	var f := float(facing)
	var running := absf(velocity.x) > 40.0 and is_on_floor()
	var stride := sin(_anim_time * 14.0) * 14.0 if running else 0.0
	var bob := absf(sin(_anim_time * 14.0)) * -3.5 if running else sin(_anim_time * 3.5) * 2.0
	if not is_on_floor():
		bob = -4.0

	if _unibeam_timer > 0.0:
		var ratio := _unibeam_timer / 0.45
		var start := Vector2(12 * f, -52 + bob)
		var end_x := 820.0 * f
		draw_line(start, Vector2(end_x, -52 + bob), Color(0.2, 0.85, 1.0, 0.45), 68.0 * ratio)
		draw_line(start, Vector2(end_x, -52 + bob), Color(0.85, 0.98, 1.0, 0.95), 32.0 * ratio)

	if _beam_line_timer > 0.0:
		draw_line(Vector2(16 * f, -52), to_local(_beam_target_pos), Color(0.35, 0.95, 1.0), 5.0)

	var red := Color(0.86, 0.14, 0.16)
	var gold := Color(0.98, 0.78, 0.16)
	var cyan := Color(0.4, 0.96, 1.0)
	var outline := Color.BLACK

	# Hover / Dash jet flames
	if _is_hovering or _dash_timer > 0.0:
		var flame_len := 24.0 + sin(_anim_time * 40.0) * 8.0
		draw_circle(Vector2(-8 * f, 4 + flame_len * 0.35), 9.0, Color(1.0, 0.55, 0.12))
		draw_circle(Vector2(8 * f, 4 + flame_len * 0.35), 9.0, Color(1.0, 0.9, 0.25))

	# Legs
	_draw_limb(Vector2(-8 * f, -34 + bob), Vector2((-10 - stride) * f, 0), red, 12.0)
	_draw_limb(Vector2(8 * f, -34 + bob), Vector2((10 + stride) * f, 0), red, 12.0)

	# Armored torso + gold chest plate + glowing Arc Reactor
	var torso := Rect2(-18, -70 + bob, 36, 38)
	draw_rect(torso, red, true)
	draw_rect(Rect2(-12, -66 + bob, 24, 18), gold, true)
	draw_rect(torso, outline, false, 3.5)
	draw_circle(Vector2(2 * f, -56 + bob), 7.5, outline)
	draw_circle(Vector2(2 * f, -56 + bob), 5.0, cyan)

	# Back arm
	_draw_limb(Vector2(-12 * f, -62 + bob), Vector2((-20 + stride * 0.5) * f, -42 + bob), gold, 10.0)

	# Helmet + gold faceplate + glowing cyan eyes
	var head_c := Vector2(2 * f, -86 + bob)
	draw_circle(head_c, 19.0, outline)
	draw_circle(head_c, 16.0, red)
	var plate := Rect2(head_c.x - 2.0 + 4.0 * f - 6.0, head_c.y - 10, 14, 19)
	draw_rect(plate, gold, true)
	draw_rect(plate, outline, false, 2.0)
	draw_rect(Rect2(head_c.x + 2.0 * f, head_c.y - 5, 10.0 * f if f > 0 else -10.0, 4).abs(), cyan, true)

	# Front arm
	if _attack_timer > 0.0:
		var punch_end := Vector2(44 * f, -56 + bob)
		if _combo_step == 3:
			punch_end = Vector2(30 * f, -20 + bob)
		_draw_limb(Vector2(12 * f, -62 + bob), punch_end, red, 11.0)
		draw_circle(punch_end, 10.0, outline)
		draw_circle(punch_end, 7.0, gold)
	else:
		_draw_limb(Vector2(12 * f, -62 + bob), Vector2((22 - stride * 0.5) * f, -44 + bob), red, 10.0)


func _draw_limb(from_p: Vector2, to_p: Vector2, col: Color, width: float) -> void:
	draw_line(from_p, to_p, Color.BLACK, width + 5.0)
	draw_line(from_p, to_p, col, width)
