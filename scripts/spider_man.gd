extends CharacterBody2D

signal stats_changed(hp: int, max_hp: int, combo: int, hype: int, max_hype: int)
signal died

const ComicPopupScript := preload("res://scripts/comic_popup.gd")
const WebProjectileScript := preload("res://scripts/web_projectile.gd")
const HitBurstScript := preload("res://scripts/hit_burst.gd")

const SPEED := 430.0
const JUMP_VELOCITY := -740.0
const GRAVITY := 1950.0
const MAX_HP := 100
const MAX_HYPE := 100

var hero_id: String = "spider_man"
var hp: int = MAX_HP
var max_hp: int = MAX_HP
var hype: int = 0
var max_hype: int = MAX_HYPE
var is_dead: bool = false
var facing: int = 1

var _jumps_left: int = 2
var _combo_step: int = 0
var _combo_reset_timer: float = 0.0
var _attack_timer: float = 0.0
var _attack_cooldown: float = 0.0
var _web_cooldown: float = 0.0
var _zip_cooldown: float = 0.0
var _zip_timer: float = 0.0
var _zip_anchor: Vector2 = Vector2.ZERO
var _pull_cooldown: float = 0.0
var _pull_line_timer: float = 0.0
var _pull_target_pos: Vector2 = Vector2.ZERO
var _invuln_timer: float = 0.0
var _anim_time: float = 0.0
var _hit_combo_count: int = 0
var _hit_combo_expire: float = 0.0
var _quip_cooldown: float = 0.0
var _sense_active: bool = false
var _sense_sfx_cooldown: float = 0.0
var _counter_buff: bool = false
var _ult_timer: float = 0.0
var _ult_web_targets: Array[Vector2] = []

var main_scene: Node = null

const QUIPS_HIT := [
	"Сорян, бро!",
	"Пицца стынет!",
	"Костюм только из стирки!",
	"Привет от соседа!",
]

const QUIPS_WEB := [
	"Посиди подумай!",
	"Бандероль готова!",
	"Муха в паутине!",
	"Без сдачи!",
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
	_check_spider_sense()

	if _zip_timer > 0.0:
		move_and_slide()
		queue_redraw()
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		_jumps_left = 2

	var dir := Input.get_axis("move_left", "move_right")
	if _attack_timer <= 0.0:
		if dir != 0.0:
			facing = 1 if dir > 0.0 else -1
			velocity.x = move_toward(velocity.x, dir * SPEED, 2900.0 * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, 2400.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)

	if Input.is_action_just_pressed("jump") and _jumps_left > 0:
		velocity.y = JUMP_VELOCITY
		_jumps_left -= 1
		if _jumps_left == 0:
			_spawn_popup(global_position + Vector2(0, -10), "FLIP!", Color(0.4, 0.9, 1.0), false, 0.45)

	if Input.is_action_just_pressed("attack") and _attack_cooldown <= 0.0:
		_perform_attack()

	if Input.is_action_just_pressed("web_shot") and _web_cooldown <= 0.0:
		_perform_web_shot()

	if Input.is_action_just_pressed("web_zip") and _zip_cooldown <= 0.0:
		_perform_web_zip()

	if Input.is_action_just_pressed("web_pull") and _pull_cooldown <= 0.0:
		_perform_web_action()

	if Input.is_action_just_pressed("ultimate") and hype >= max_hype:
		_perform_ultimate()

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
	if _web_cooldown > 0.0:
		_web_cooldown -= delta
	if _zip_cooldown > 0.0:
		_zip_cooldown -= delta
	if _zip_timer > 0.0:
		_zip_timer -= delta
	if _pull_cooldown > 0.0:
		_pull_cooldown -= delta
	if _pull_line_timer > 0.0:
		_pull_line_timer -= delta
	if _invuln_timer > 0.0:
		_invuln_timer -= delta
	if _quip_cooldown > 0.0:
		_quip_cooldown -= delta
	if _sense_sfx_cooldown > 0.0:
		_sense_sfx_cooldown -= delta
	if _ult_timer > 0.0:
		_ult_timer -= delta
	if _hit_combo_expire > 0.0:
		_hit_combo_expire -= delta
		if _hit_combo_expire <= 0.0 and _hit_combo_count > 0:
			_hit_combo_count = 0
			emit_signal("stats_changed", hp, max_hp, _hit_combo_count, hype, max_hype)


func _check_spider_sense() -> void:
	var danger := false
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.is_dead:
			continue
		if enemy.has_method("is_winding_up") and enemy.is_winding_up():
			if global_position.distance_to(enemy.global_position) <= 170.0:
				danger = true
				break
	if not danger:
		for node in get_parent().get_children():
			if node.has_method("setup") and node.get("damage") != null and node.get("direction") != null:
				if global_position.distance_to(node.global_position) <= 185.0:
					danger = true
					break
	if danger and not _sense_active and _sense_sfx_cooldown <= 0.0:
		SoundFX.play_sfx("sense", 0.03)
		_sense_sfx_cooldown = 0.85
	_sense_active = danger


func _perform_attack() -> void:
	var in_air := not is_on_floor()
	if not in_air:
		_combo_step = (_combo_step % 3) + 1
	else:
		_combo_step = 2

	_attack_timer = 0.19
	_attack_cooldown = 0.21
	_combo_reset_timer = 0.78
	velocity.x = facing * (220.0 if _combo_step == 3 else 140.0)

	var dmg := 16
	var kb := Vector2(facing * 240.0, -140.0)
	var word := "POW!"
	var word_color := Color(1.0, 0.92, 0.15)
	var shake := 4.5
	var stop_dur := 0.03
	var is_heavy := false

	if in_air:
		dmg = 25
		kb = Vector2(facing * 320.0, -220.0)
		word = "KICK!"
		word_color = Color(0.35, 0.95, 1.0)
		shake = 6.0
	elif _combo_step == 2:
		dmg = 21
		kb = Vector2(facing * 280.0, -170.0)
		word = "BAM!"
		word_color = Color(1.0, 0.65, 0.15)
		shake = 5.5
	elif _combo_step == 3:
		dmg = 35
		kb = Vector2(facing * 430.0, -430.0)
		word = "WHAM!"
		word_color = Color(1.0, 0.25, 0.25)
		shake = 10.0
		stop_dur = 0.065
		is_heavy = true

	if _counter_buff:
		dmg *= 2
		is_heavy = true
		word = "COUNTER!"
		word_color = Color(1.0, 0.95, 0.2)

	var hit_any := false
	var hit_origin := global_position + Vector2(facing * 54.0, -44.0)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.is_dead:
			continue
		var enemy_center: Vector2 = enemy.global_position + Vector2(0, -40)
		if hit_origin.distance_to(enemy_center) <= 84.0:
			hit_any = true
			var final_dmg := dmg
			var final_word := word
			if enemy.is_webbed():
				final_dmg = int(dmg * 1.5)
				final_word = "BONK!"
			enemy.take_hit(final_dmg, kb, is_heavy)
			_register_combo_hit(10 if is_heavy else 7)
			var burst := HitBurstScript.new()
			burst.setup(enemy_center, word_color, 44.0 if is_heavy else 30.0)
			get_parent().add_child(burst)
			_spawn_popup(enemy_center + Vector2(randf_range(-16, 16), -30), final_word, word_color, false, 0.65)
			if in_air:
				velocity.y = -320.0
				_zip_cooldown = 0.0

	if hit_any:
		_counter_buff = false
		SoundFX.play_sfx("heavy" if is_heavy else "punch")
		if main_scene:
			main_scene.add_shake(shake)
			main_scene.trigger_hit_stop(stop_dur)
		if randf() < 0.35 and _quip_cooldown <= 0.0:
			_say_quip(QUIPS_HIT.pick_random())


func _perform_web_shot() -> void:
	_web_cooldown = 0.38
	SoundFX.play_sfx("thwip")
	var proj := WebProjectileScript.new()
	var start := global_position + Vector2(facing * 26.0, -52.0)
	proj.setup(start, Vector2(facing, 0.0), self)
	get_parent().add_child(proj)
	_spawn_popup(start + Vector2(facing * 24.0, -22.0), "THWIP!", Color.WHITE, false, 0.5)


func _perform_web_zip() -> void:
	_zip_cooldown = 0.68
	_zip_timer = 0.2
	_zip_anchor = global_position + Vector2(facing * 280.0, -220.0)
	velocity = Vector2(facing * 880.0, -260.0)
	_invuln_timer = 0.26
	SoundFX.play_sfx("thwip")
	if _sense_active:
		_counter_buff = true
		_add_hype(18)
		if main_scene:
			main_scene.trigger_hit_stop(0.08)
		_spawn_popup(global_position + Vector2(0, -108), "SPIDER-SENSE!", Color(1.0, 0.92, 0.15), false, 0.75)
	else:
		_spawn_popup(global_position + Vector2(0, -68), "ZIP!", Color(0.85, 0.95, 1.0), false, 0.45)


func _perform_web_action() -> void:
	# First look for a nearby throwable prop!
	var best_prop: Node2D = null
	var best_prop_dist := 240.0
	for prop in get_tree().get_nodes_in_group("props"):
		if not is_instance_valid(prop) or prop.is_flying or prop.is_consumed:
			continue
		var d := global_position.distance_to(prop.global_position)
		if d < best_prop_dist:
			best_prop_dist = d
			best_prop = prop

	if best_prop:
		_pull_cooldown = 0.6
		_pull_line_timer = 0.2
		_pull_target_pos = best_prop.global_position + Vector2(0, -24)
		SoundFX.play_sfx("thwip")
		best_prop.launch(float(facing))
		_spawn_popup(global_position + Vector2(0, -82), "YEET!", Color(0.4, 0.95, 1.0), false, 0.55)
		return

	# Otherwise Web-Pull an enemy!
	var best_enemy: Node2D = null
	var best_dist := 540.0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.is_dead:
			continue
		var dx: float = enemy.global_position.x - global_position.x
		if signf(dx) == float(facing) or absf(dx) < 85.0:
			var d := global_position.distance_to(enemy.global_position)
			if d < best_dist and d > 70.0:
				best_dist = d
				best_enemy = enemy

	if best_enemy:
		_pull_cooldown = 0.9
		_pull_line_timer = 0.22
		_pull_target_pos = best_enemy.global_position + Vector2(0, -40)
		SoundFX.play_sfx("thwip")
		var pull_dir := (global_position + Vector2(facing * 54.0, 0.0) - best_enemy.global_position).normalized()
		best_enemy.velocity = Vector2(pull_dir.x * 680.0, -240.0)
		best_enemy.apply_web(1.3)
		_spawn_popup(_pull_target_pos + Vector2(0, -28), "YOINK!", Color(0.9, 0.95, 1.0), false, 0.6)
		if _quip_cooldown <= 0.0:
			_say_quip("Иди сюда, красавчик!")
	else:
		_pull_cooldown = 0.3
		_spawn_popup(global_position + Vector2(0, -80), "Мимо!", Color(0.8, 0.8, 0.8), false, 0.45)


func _perform_ultimate() -> void:
	hype = 0
	_invuln_timer = 0.7
	_ult_timer = 0.42
	_ult_web_targets.clear()
	velocity.y = -460.0
	SoundFX.play_sfx("boom")
	SoundFX.play_sfx("thwip")
	if main_scene:
		main_scene.add_shake(14.0)
		main_scene.trigger_hit_stop(0.08)

	_say_quip("ПАУТИННЫЙ ШТОРМ!")
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.is_dead:
			continue
		var ec: Vector2 = enemy.global_position + Vector2(0, -40)
		if global_position.distance_to(ec) <= 380.0:
			_ult_web_targets.append(ec)
			var push_x := 1.0 if ec.x >= global_position.x else -1.0
			enemy.apply_web(3.0)
			enemy.take_hit(58, Vector2(push_x * 460.0, -380.0), true)
			var burst := HitBurstScript.new()
			burst.setup(ec, Color(0.4, 0.95, 1.0), 54.0)
			get_parent().add_child(burst)
			_register_combo_hit(0)

	emit_signal("stats_changed", hp, max_hp, _hit_combo_count, hype, max_hype)


func on_web_hit(_enemy: Node) -> void:
	_register_combo_hit(6)
	if randf() < 0.45 and _quip_cooldown <= 0.0:
		_say_quip(QUIPS_WEB.pick_random())


func _add_hype(amount: int) -> void:
	hype = mini(max_hype, hype + amount)
	emit_signal("stats_changed", hp, max_hp, _hit_combo_count, hype, max_hype)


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
	velocity = knockback
	_hit_combo_count = 0
	SoundFX.play_sfx("hurt")
	emit_signal("stats_changed", hp, max_hp, _hit_combo_count, hype, max_hype)
	_spawn_popup(global_position + Vector2(0, -72), "OUCH!", Color(1.0, 0.3, 0.3), false, 0.6)
	if main_scene:
		main_scene.add_shake(7.0)
	if hp <= 0:
		is_dead = true
		emit_signal("died")
		_say_quip("Упс... нужна пицца...")


func heal(amount: int) -> void:
	if is_dead:
		return
	hp = mini(max_hp, hp + amount)
	emit_signal("stats_changed", hp, max_hp, _hit_combo_count, hype, max_hype)
	_spawn_popup(global_position + Vector2(0, -82), "PIZZA TIME! +%d" % amount, Color(0.3, 1.0, 0.45), false, 0.95)


func _say_quip(msg: String) -> void:
	_quip_cooldown = 2.4
	_spawn_popup(global_position + Vector2(0, -138), msg, Color.WHITE, true, 1.35)


func _spawn_popup(pos: Vector2, msg: String, col: Color, speech: bool, dur: float) -> void:
	var p := ComicPopupScript.new()
	p.setup(pos, msg, col, speech, dur)
	get_parent().add_child(p)


func _draw() -> void:
	if _ult_timer > 0.0:
		draw_circle(Vector2(0, -50), 140.0 * (_ult_timer / 0.42), Color(1, 1, 1, 0.25))
		for target_pos in _ult_web_targets:
			draw_line(Vector2(0, -55), to_local(target_pos), Color.WHITE, 4.5)

	if _zip_timer > 0.0:
		draw_line(Vector2(facing * 14, -56), to_local(_zip_anchor), Color.WHITE, 4.0)

	if _pull_line_timer > 0.0:
		draw_line(Vector2(facing * 16, -50), to_local(_pull_target_pos), Color.WHITE, 4.0)

	var f := float(facing)
	var running := absf(velocity.x) > 40.0 and is_on_floor()
	var stride := sin(_anim_time * 16.0) * 16.0 if running else 0.0
	var bob := absf(sin(_anim_time * 16.0)) * -4.0 if running else sin(_anim_time * 3.5) * 2.0
	if not is_on_floor():
		bob = -4.0

	var red := Color(0.95, 0.14, 0.2)
	var blue := Color(0.12, 0.4, 0.9)
	var outline := Color.BLACK

	if _counter_buff:
		draw_circle(Vector2(0, -50 + bob), 44.0, Color(1.0, 0.92, 0.2, 0.22))

	_draw_limb(Vector2(-7 * f, -34 + bob), Vector2((-11 - stride) * f, 0), blue, 11.0)
	_draw_limb(Vector2(7 * f, -34 + bob), Vector2((11 + stride) * f, 0), blue, 11.0)

	var torso := Rect2(-16, -68 + bob, 32, 36)
	draw_rect(torso, blue, true)
	draw_rect(Rect2(-11, -68 + bob, 22, 24), red, true)
	draw_rect(torso, outline, false, 3.5)
	draw_circle(Vector2(0, -56 + bob), 3.5, outline)

	_draw_limb(Vector2(-10 * f, -60 + bob), Vector2((-18 + stride * 0.6) * f, -40 + bob), red, 9.0)

	var head_c := Vector2(2 * f, -84 + bob)
	draw_circle(head_c, 19.0, outline)
	draw_circle(head_c, 16.0, red)

	var eye_scale := 0.7 if _attack_timer > 0.0 else 1.0
	var eye_pts := PackedVector2Array([
		head_c + Vector2(2 * f, -4),
		head_c + Vector2(14 * f, -9 * eye_scale),
		head_c + Vector2(13 * f, 3 * eye_scale),
		head_c + Vector2(3 * f, 4),
	])
	draw_polygon(eye_pts, PackedColorArray([Color.WHITE]))
	draw_polyline(PackedVector2Array([eye_pts[0], eye_pts[1], eye_pts[2], eye_pts[3], eye_pts[0]]), outline, 2.5)

	if _attack_timer > 0.0:
		var punch_end := Vector2(42 * f, -56 + bob)
		if _combo_step == 3:
			punch_end = Vector2(32 * f, -82 + bob)
		_draw_limb(Vector2(10 * f, -60 + bob), punch_end, red, 10.0)
		draw_circle(punch_end, 9.0, outline)
		draw_circle(punch_end, 6.5, red)
	else:
		_draw_limb(Vector2(10 * f, -60 + bob), Vector2((20 - stride * 0.6) * f, -42 + bob), red, 9.0)

	# Spider-Sense comic lightning zig-zags
	if _sense_active:
		var z_col := Color(1.0, 0.92, 0.15)
		for side in [-1.0, 1.0]:
			var p0 := head_c + Vector2(side * 22.0, -14.0)
			var p1 := head_c + Vector2(side * 32.0, -24.0)
			var p2 := head_c + Vector2(side * 26.0, -32.0)
			var p3 := head_c + Vector2(side * 38.0, -44.0)
			draw_polyline(PackedVector2Array([p0, p1, p2, p3]), outline, 6.0)
			draw_polyline(PackedVector2Array([p0, p1, p2, p3]), z_col, 3.0)


func _draw_limb(from_p: Vector2, to_p: Vector2, col: Color, width: float) -> void:
	draw_line(from_p, to_p, Color.BLACK, width + 5.0)
	draw_line(from_p, to_p, col, width)
