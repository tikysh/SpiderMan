extends CharacterBody2D

signal stats_changed(hp: int, max_hp: int, combo: int, hype: int, max_hype: int)
signal focus_changed(focus: int, max_focus: int, boost_time: float)
signal rage_changed(rage: int, max_rage: int, dangerous: bool)
signal died
signal combat_action_performed(action_id: String, step: int, confirmed: bool)

const ComicPopupScript := preload("res://scripts/comic_popup.gd")
const WebProjectileScript := preload("res://scripts/web_projectile.gd")
const HitBurstScript := preload("res://scripts/hit_burst.gd")
const GadgetProjectileScript := preload("res://scripts/gadget_projectile.gd")
const SpiderDroneScript := preload("res://scripts/spider_drone.gd")

const SPEED := 440.0
const JUMP_VELOCITY := -745.0
const GRAVITY := 1950.0
const MAX_HP := 100
const MAX_HYPE := 100
const MAX_FOCUS := 100
const FOCUS_HEAL_AMOUNT := 40
const FOCUS_BOOST_DURATION := 12.0
const MAX_SYMBIOTE_RAGE := 100.0

var hero_id: String = "spider_man"
var hp: int = MAX_HP
var max_hp: int = MAX_HP
var hype: int = 0
var max_hype: int = MAX_HYPE
var focus: int = 0
var max_focus: int = MAX_FOCUS
var focus_boost_timer: float = 0.0
var is_dead: bool = false
var facing: int = 1

var _jumps_left: int = 2
var _combo_step: int = 0
var _air_combo_step: int = 0
var _combo_reset_timer: float = 0.0
var _attack_timer: float = 0.0
var _attack_cooldown: float = 0.0
var _web_cooldown: float = 0.0
var _web_press_pending := false
var _web_press_timer := 0.0
var _web_press_swing_attempted := false
var _zip_cooldown: float = 0.0
var _zip_timer: float = 0.0
var _zip_anchor: Vector2 = Vector2.ZERO
var _web_swing_active: bool = false
var _web_swing_anchor: Vector2 = Vector2.ZERO
var _web_swing_length: float = 0.0
var _web_swing_age: float = 0.0
var _swing_trick_used := false
var _pull_cooldown: float = 0.0
var _pull_line_timer: float = 0.0
var _pull_target_pos: Vector2 = Vector2.ZERO
var _gadget_cooldowns: Dictionary = {}
var _dive_slam_pending := false
var _dive_slam_timer := 0.0
var _invuln_timer: float = 0.0
var _anim_time: float = 0.0
var _hit_combo_count: int = 0
var _hit_combo_expire: float = 0.0
var _quip_cooldown: float = 0.0
var _sense_active: bool = false
var _sense_sfx_cooldown: float = 0.0
var _mask_blink_timer: float = 0.0
var _mask_blink_cooldown: float = 2.1
var _mask_expression_timer: float = 0.0
var _mask_expression: String = "neutral"
var _cinematic_injured := false
var menu_showcase_mode: bool = false
var _counter_buff: bool = false
var _ult_timer: float = 0.0
var _ult_web_targets: Array[Vector2] = []

var symbiote_suit: bool = false
var symbiote_rage: float = 0.0
var symbiote_overdrive_timer: float = 0.0
var _last_reported_rage: int = -1
var _last_reported_dangerous: bool = false
var _symbiote_shield_extend: float = 0.0
var _tendril_timer: float = 0.0
var _tendril_cooldown: float = 0.0
var _tendril_start: Vector2 = Vector2.ZERO
var _tendril_target_pos: Vector2 = Vector2.ZERO
var _tendril_target: Node2D = null
var _tendril_hit_applied: bool = false

var main_scene: Node = null

const QUIPS_HIT := [
	"Сорян, бро! Кажется, ты сам напросился.",
	"Пицца стынет, а ты тут задерживаешь доставку!",
	"Костюм только из стирки. Береги его!",
	"Привет от соседа! Жалобы принимаются по почте.",
	"Я бы сказал «без обид», но будет неправдой.",
	"Ты это репетировал? Давай ещё дубль.",
	"У меня есть план. У тебя, похоже, только кулаки.",
	"Не волнуйся, страховка покрывает синяки.",
	"Вот за это я и люблю групповые занятия.",
	"Пожалуйста, не падай на лицо. Хотя поздно.",
	"Я бы дал пять, но ты сейчас занят полётом.",
	"Запишем это как неудачный карьерный выбор.",
]

const QUIPS_WEB := [
	"Посиди, подумай о своём поведении!",
	"Бандероль готова! Доставка в участок.",
	"Муха в паутине. Классика жанра.",
	"Без сдачи! И без права на апелляцию.",
	"Упаковано с заботой и парой слоёв паутины.",
	"Не дёргайся. Это не поможет. Проверено.",
	"Вот тебе бесплатный шарф. Очень липкий.",
	"Паутина — новый уровень личных границ.",
]

const QUIPS_DODGE := [
	"Ой, мимо! Ты целился или просто махал?",
	"Слишком медленно, дружище!",
	"Паучье чутьё: сегодня не мой день умирать.",
	"Спасибо за предупреждение. Очень вежливо!",
	"Красивый замах. Жаль, адрес неправильный.",
	"Я бы увернулся ещё эффектнее, но берегу колени.",
]

const QUIPS_AIR_FINISH := [
	"И приземление — десять из десяти!",
	"Воздушная почта доставлена!",
	"Кто заказал акробатику с бонусом?",
	"Лови! Это был последний этаж!",
	"Полет нормальный. У тебя — уже нет.",
	"Спасибо, Нью-Йорк! Следующий трюк бесплатный.",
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


func set_symbiote_mode(enabled: bool) -> void:
	symbiote_suit = enabled
	if not enabled:
		_web_swing_active = false
		symbiote_overdrive_timer = 0.0
		symbiote_rage = 0.0
	_symbiote_shield_extend = 0.0
	_tendril_timer = 0.0
	_tendril_cooldown = 0.0
	_tendril_target = null
	_emit_rage_changed()
	queue_redraw()


func prepare_for_isolated_world() -> void:
	# Story-world handoffs must never inherit a preview, cinematic or web-traversal lock.
	menu_showcase_mode = false
	_cinematic_injured = false
	_web_swing_active = false
	_web_press_pending = false
	_web_press_timer = 0.0
	_web_press_swing_attempted = false
	_zip_timer = 0.0
	_pull_line_timer = 0.0
	_attack_timer = 0.0
	velocity = Vector2.ZERO
	collision_layer = 2
	collision_mask = 1
	visible = true
	set_process(true)
	set_physics_process(true)
	set_process_input(true)
	queue_redraw()


func configure_menu_showcase() -> void:
	menu_showcase_mode = true
	symbiote_suit = false
	is_dead = false
	hp = max_hp
	velocity = Vector2.ZERO
	facing = 1
	collision_layer = 0
	collision_mask = 0
	_cinematic_injured = false
	_mask_expression = "neutral"
	_mask_expression_timer = 0.0
	_mask_blink_cooldown = 1.7
	set_process_input(false)
	set_physics_process(true)
	queue_redraw()


func _physics_process(delta: float) -> void:
	if menu_showcase_mode:
		_anim_time += delta
		_update_mask_expression(delta)
		velocity = Vector2.ZERO
		queue_redraw()
		return
	if _invuln_timer > 0.0 and int(_invuln_timer * 20.0) % 2 == 0:
		modulate.a = 0.45
	else:
		modulate.a = 1.0

	if _cinematic_injured:
		_anim_time += delta
		_update_timers(delta)
		_update_mask_expression(delta)
		velocity = Vector2.ZERO
		queue_redraw()
		return

	if is_dead:
		velocity.y += GRAVITY * delta
		move_and_slide()
		queue_redraw()
		return

	_anim_time += delta
	_update_timers(delta)
	_update_symbiote_rage(delta)
	_check_spider_sense()
	if Input.is_action_just_pressed("focus_heal"):
		_spend_focus_for_heal()
	if Input.is_action_just_pressed("focus_boost"):
		_spend_focus_for_boost()
	_update_mask_expression(delta)
	if symbiote_suit:
		var shield_wanted := Input.is_action_pressed("symbiote_shield")
		if Input.is_action_just_pressed("symbiote_shield"):
			SoundFX.play_sfx("symbiote",0.04)
		if Input.is_action_just_released("symbiote_shield"):
			SoundFX.play_sfx("web_release",0.04)
		_symbiote_shield_extend = move_toward(_symbiote_shield_extend, 1.0 if shield_wanted else 0.0, delta * 4.8)
		if Input.is_action_just_pressed("symbiote_tendril") and _tendril_cooldown <= 0.0:
			_perform_symbiote_tendril()
	else:
		_symbiote_shield_extend = move_toward(_symbiote_shield_extend, 0.0, delta * 6.0)

	if Input.is_action_just_pressed("act_six_close_door") and is_instance_valid(main_scene) and main_scene.has_method("try_act_six_door_close"):
		main_scene.call("try_act_six_door_close")

	if Input.is_action_just_pressed("web_shot") and _web_cooldown <= 0.0 and not _web_swing_active:
		_web_press_pending = true
		_web_press_timer = 0.0
		_web_press_swing_attempted = false
	if _web_press_pending:
		if Input.is_action_pressed("web_shot"):
			_web_press_timer += delta
			if _web_press_timer >= 0.16 and not _web_press_swing_attempted:
				_web_press_swing_attempted = true
				_web_press_pending = false
				if not _try_attach_web_swing():
					_perform_web_shot()
		elif Input.is_action_just_released("web_shot"):
			_web_press_pending = false
			if not _web_press_swing_attempted:
				_perform_web_shot()

	if _web_swing_active:
		if Input.is_action_just_pressed("attack"):
			_perform_web_swing_trick()
		elif Input.is_action_just_pressed("jump"):
			_release_web_swing(true)
			_jumps_left = 1
		elif Input.is_action_just_pressed("web_zip"):
			_release_web_swing(true)
			_perform_web_zip()
		elif Input.is_action_just_released("web_shot"):
			_release_web_swing(false)
		else:
			_process_web_swing(delta)
		queue_redraw()
		return

	if _zip_timer > 0.0:
		var zip_offset := _zip_anchor - (global_position + Vector2(float(facing) * 18.0, -58.0))
		if zip_offset.length() <= 38.0:
			_zip_timer = 0.0
			velocity *= 0.62
		else:
			velocity = zip_offset.normalized() * (1220.0 if GameProgress.has_skill("acrobat_web_zip") else 1040.0)
			move_and_slide()
			if global_position.distance_to(_zip_anchor) <= 42.0:
				_zip_timer = 0.0
				velocity *= 0.62
		queue_redraw()
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		_jumps_left = 3 if GameProgress.has_skill("acrobat_flow") else 2
		_air_combo_step = 0

	var dir := Input.get_axis("move_left", "move_right")
	if _attack_timer <= 0.0:
		if dir != 0.0:
			facing = 1 if dir > 0.0 else -1
			velocity.x = move_toward(velocity.x, dir * SPEED * (1.14 if symbiote_suit else 1.0), 2900.0 * delta)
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

	if Input.is_action_just_pressed("web_zip") and _zip_cooldown <= 0.0:
		_perform_web_zip()

	if Input.is_action_just_pressed("web_pull") and _pull_cooldown <= 0.0:
		_perform_web_action()

	if Input.is_action_just_pressed("select_1"):
		_select_gadget_slot(0)
	elif Input.is_action_just_pressed("select_2"):
		_select_gadget_slot(1)
	elif Input.is_action_just_pressed("select_3"):
		_select_gadget_slot(2)
	elif Input.is_action_just_pressed("select_4"):
		_select_gadget_slot(3)

	if Input.is_action_just_pressed("gadget_use"):
		_use_selected_gadget()

	if Input.is_action_just_pressed("ultimate") and hype >= max_hype:
		_perform_ultimate()

	move_and_slide()
	if _dive_slam_pending and is_on_floor():
		_resolve_dive_slam()
	queue_redraw()


func _update_timers(delta: float) -> void:
	_tendril_cooldown = maxf(0.0, _tendril_cooldown - delta)
	if _tendril_timer > 0.0:
		if is_instance_valid(_tendril_target) and not _tendril_target.is_dead:
			_tendril_target_pos = _tendril_target.global_position + Vector2(0.0, -52.0)
		var old_progress := 1.0 - _tendril_timer / 0.62
		_tendril_timer = maxf(0.0, _tendril_timer - delta)
		var new_progress := 1.0 - _tendril_timer / 0.62
		if not _tendril_hit_applied and old_progress < 0.46 and new_progress >= 0.46:
			_resolve_symbiote_tendril_hit()
		if _tendril_timer <= 0.0:
			_tendril_target = null
	if _attack_timer > 0.0:
		_attack_timer -= delta
	if _attack_cooldown > 0.0:
		_attack_cooldown -= delta
	if _combo_reset_timer > 0.0:
		_combo_reset_timer -= delta
		if _combo_reset_timer <= 0.0:
			_combo_step = 0
			_air_combo_step = 0
	if _web_cooldown > 0.0:
		_web_cooldown -= delta
	if _zip_cooldown > 0.0:
		_zip_cooldown -= delta
	if _zip_timer > 0.0:
		_zip_timer -= delta
	if _pull_cooldown > 0.0:
		_pull_cooldown -= delta
	for gadget_id in _gadget_cooldowns.keys():
		_gadget_cooldowns[gadget_id] = maxf(0.0, float(_gadget_cooldowns[gadget_id]) - delta)
	if _dive_slam_pending:
		_dive_slam_timer = maxf(0.0, _dive_slam_timer - delta)
		if _dive_slam_timer <= 0.0:
			_dive_slam_pending = false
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
	if focus_boost_timer > 0.0:
		focus_boost_timer = maxf(0.0, focus_boost_timer - delta)
		focus_changed.emit(focus, max_focus, focus_boost_timer)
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
			if global_position.distance_to(enemy.global_position) <= 175.0:
				danger = true
				break
	if not danger:
		for node in get_parent().get_children():
			if node.has_method("setup") and node.get("damage") != null and node.get("direction") != null:
				if global_position.distance_to(node.global_position) <= 190.0:
					danger = true
					break
	if danger and not _sense_active and _sense_sfx_cooldown <= 0.0:
		SoundFX.play_sfx("sense", 0.03)
		_sense_sfx_cooldown = 0.85
	_sense_active = danger


func _perform_attack() -> void:
	if _try_combat_finisher():
		return
	var vertical_input := Input.get_axis("move_up", "move_down")
	var in_air := not is_on_floor()
	if in_air and vertical_input > 0.55:
		_start_dive_slam()
		return
	var launcher := not in_air and vertical_input < -0.55
	if not in_air:
		_air_combo_step = 0
		_combo_step = 1 if launcher else (_combo_step % 3) + 1
	else:
		_air_combo_step = (_air_combo_step % 3) + 1
		_combo_step = _air_combo_step

	_attack_timer = 0.2
	_attack_cooldown = 0.21
	_combo_reset_timer = 0.94 if in_air and GameProgress.has_skill("acrobat_air_combo") else 0.78
	velocity.x = facing * (220.0 if _combo_step == 3 else 140.0)

	var dmg := 16
	var kb := Vector2(facing * 240.0, -140.0)
	var word := "POW!"
	var word_color := Color(1.0, 0.92, 0.15)
	var shake := 4.5
	var stop_dur := 0.03
	var is_heavy := false

	if in_air:
		if _air_combo_step == 1:
			dmg = 21
			kb = Vector2(facing * 290.0, -250.0)
			word = "UPPER!"
			word_color = Color(0.35, 0.95, 1.0)
			shake = 5.5
		elif _air_combo_step == 2:
			dmg = 27
			kb = Vector2(facing * 360.0, -310.0)
			word = "KICK!"
			word_color = Color(0.42, 0.88, 1.0)
			shake = 6.2
		else:
			dmg = 39
			kb = Vector2(facing * 500.0, -470.0)
			word = "SKY-SLAM!"
			word_color = Color(1.0, 0.73, 0.20)
			shake = 9.0
			stop_dur = 0.055
			is_heavy = true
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

	if launcher:
		dmg = 26
		kb = Vector2(facing * 150.0, -600.0)
		word = "LAUNCH!"
		word_color = Color(0.38, 0.94, 1.0)
		shake = 7.4
		stop_dur = 0.048
		is_heavy = true

	if in_air and GameProgress.has_skill("acrobat_air_combo"):
		dmg = int(round(float(dmg) * 1.30))
	if in_air and _air_combo_step == 3 and GameProgress.has_skill("acrobat_aerial_mastery"):
		dmg = int(round(float(dmg) * 1.20))
		kb *= 1.12
	if GameProgress.has_skill("fighter_impact"):
		dmg = int(round(float(dmg) * 1.15))
	if not in_air and _combo_step == 3 and GameProgress.has_skill("fighter_finisher"):
		dmg = int(round(float(dmg) * 1.30))
		kb *= 1.16

	dmg = int(round(float(dmg) * get_focus_damage_multiplier()))
	if symbiote_suit:
		dmg = int(round(float(dmg) * 1.24 * get_symbiote_attack_multiplier()))
		kb *= 1.12

	if _counter_buff:
		dmg = int(round(float(dmg) * (2.5 if GameProgress.has_skill("fighter_counter_mastery") else 2.0)))
		is_heavy = true
		word = "COUNTER!"
		word_color = Color(1.0, 0.95, 0.2)

	var hit_any := false
	var hit_origin := global_position + Vector2(facing * 56.0, -48.0)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.is_dead:
			continue
		var enemy_center: Vector2 = enemy.global_position + Vector2(0, -46)
		if hit_origin.distance_to(enemy_center) <= 88.0:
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
			_spawn_popup(enemy_center + Vector2(randf_range(-16, 16), -32), final_word, word_color, false, 0.65)
			if launcher:
				velocity.y = -365.0
				_jumps_left = 1
				_zip_cooldown = 0.0
			elif in_air:
				velocity.y = -430.0 if _air_combo_step == 3 else -320.0
				_zip_cooldown = 0.0

			if launcher or in_air:
				var pursuit_dx: float = enemy.global_position.x - global_position.x
				if absf(pursuit_dx) > 12.0:
					var pursuit_direction := signf(pursuit_dx)
					facing = int(pursuit_direction)
					velocity.x = clampf(pursuit_dx * 2.25, -430.0, 430.0)

	if hit_any:
		_counter_buff = false
		SoundFX.play_sfx("heavy" if is_heavy else "punch")
		if main_scene:
			main_scene.add_shake(shake)
			main_scene.trigger_hit_stop(stop_dur)
		SoundFX.boost_music(1.0 if is_heavy else 0.68, 3.0 if _hit_combo_count >= 6 else 2.2)
		if _quip_cooldown <= 0.0:
			if in_air and _air_combo_step == 3 and randf() < 0.58:
				_say_quip(QUIPS_AIR_FINISH.pick_random())
			elif randf() < 0.30:
				_say_quip(QUIPS_HIT.pick_random())


	var action_id := "launcher" if launcher else ("air_attack" if in_air else "ground_attack")
	combat_action_performed.emit(action_id, _air_combo_step if in_air else _combo_step, hit_any)


func _try_combat_finisher() -> bool:
	var best_enemy: Node2D = null
	var best_distance := 138.0
	var now := Time.get_ticks_msec()
	for value in get_tree().get_nodes_in_group("enemies"):
		var enemy := value as Node2D
		if not is_instance_valid(enemy) or enemy.is_queued_for_deletion() or bool(enemy.get("is_dead")):
			continue
		if not bool(enemy.get_meta("combat_staggered", false)):
			continue
		if now > int(enemy.get_meta("combat_stagger_until", 0)):
			continue
		var offset := enemy.global_position - global_position
		if offset.x * float(facing) < -24.0 or absf(offset.y) > 128.0:
			continue
		var distance := offset.length()
		if distance < best_distance:
			best_distance = distance
			best_enemy = enemy

	if not is_instance_valid(best_enemy):
		return false

	var max_hp_value: Variant = best_enemy.get("max_hp")
	var enemy_max_hp := int(max_hp_value) if max_hp_value != null else 100
	var is_boss := enemy_max_hp >= 400
	var enemy_role := str(best_enemy.get("combat_role"))
	var damage_ratio := 0.085 if is_boss else (0.38 if enemy_role == "heavy" else 0.55)
	var damage := maxi(18, int(round(float(enemy_max_hp) * damage_ratio)))
	if not is_boss:
		damage = maxi(36, damage)
	damage = int(round(float(damage) * get_focus_damage_multiplier()))
	if symbiote_suit:
		damage = int(round(float(damage) * 1.12 * get_symbiote_attack_multiplier()))

	var away := signf(best_enemy.global_position.x - global_position.x)
	if is_zero_approx(away):
		away = float(facing)
	var impact_pos := best_enemy.global_position + Vector2(0.0, -48.0)
	best_enemy.call("take_hit", damage, Vector2(away * (210.0 if is_boss else 570.0), -145.0 if is_boss else -305.0), not is_boss)
	if is_boss and best_enemy.has_method("apply_web"):
		best_enemy.call("apply_web", 0.18)

	_counter_buff = false
	_combo_step = 3
	_air_combo_step = 0
	_attack_timer = 0.30
	_attack_cooldown = 0.38
	_combo_reset_timer = 0.85
	velocity.x = float(facing) * 250.0
	velocity.y = minf(velocity.y, -90.0)
	_register_combo_hit(15)
	combat_action_performed.emit("combat_finisher", 1, true)

	var burst := HitBurstScript.new()
	burst.setup(impact_pos, Color(1.0, 0.77, 0.24) if not is_boss else Color(0.42, 0.9, 1.0), 62.0)
	get_parent().add_child(burst)
	var title := "BOSS PUNISH!" if is_boss else ("HEAVY TAKEDOWN!" if enemy_role == "heavy" else "WEB FINISHER!")
	_spawn_popup(impact_pos + Vector2(0.0, -42.0), title, Color(1.0, 0.78, 0.22), false, 0.86)
	SoundFX.play_sfx("heavy", 0.04)
	SoundFX.boost_music(0.96, 3.4)
	if is_instance_valid(main_scene):
		if main_scene.has_method("add_shake"):
			main_scene.call("add_shake", 8.5 if not is_boss else 6.0)
		if main_scene.has_method("trigger_hit_stop"):
			main_scene.call("trigger_hit_stop", 0.06)
	return true


func _start_dive_slam() -> void:
	if _dive_slam_pending:
		return
	_attack_timer = 0.30
	_attack_cooldown = 0.54
	_combo_reset_timer = 0.95
	_dive_slam_pending = true
	_dive_slam_timer = 1.15
	velocity.y = maxf(velocity.y, 470.0)
	SoundFX.play_sfx("heavy", 0.05)
	_spawn_popup(global_position + Vector2(0.0, -130.0), "DIVE SLAM!", Color(1.0, 0.72, 0.22), false, 0.62)


func _resolve_dive_slam() -> void:
	if not _dive_slam_pending:
		return
	_dive_slam_pending = false
	var impact := global_position + Vector2(0.0, -14.0)
	var hit_any := false
	const RADIUS := 158.0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or bool(enemy.get("is_dead")):
			continue
		var enemy_center: Vector2 = enemy.global_position + Vector2(0.0, -44.0)
		if impact.distance_to(enemy_center) > RADIUS:
			continue
		hit_any = true
		var damage := 31.0 * get_focus_damage_multiplier()
		if symbiote_suit:
			damage *= 1.12 * get_symbiote_attack_multiplier()
		var away := signf(enemy.global_position.x - global_position.x)
		if is_zero_approx(away):
			away = float(facing)
		if enemy.has_method("take_hit"):
			enemy.take_hit(int(round(damage)), Vector2(away * 300.0, -345.0), true)
		_register_combo_hit(10)
		var burst := HitBurstScript.new()
		burst.setup(enemy_center, Color(1.0, 0.72, 0.22), 44.0)
		get_parent().add_child(burst)
		_spawn_popup(enemy_center + Vector2(0.0, -28.0), "SLAM!", Color(1.0, 0.72, 0.22), false, 0.55)
	if hit_any:
		_add_focus(14)
		_add_hype(15)
		SoundFX.play_sfx("boom", 0.05)
		if is_instance_valid(main_scene):
			main_scene.add_shake(11.0)
			main_scene.trigger_hit_stop(0.065)
	combat_action_performed.emit("dive_slam", 1, hit_any)


func _perform_symbiote_tendril() -> void:
	if not symbiote_suit:
		return
	_tendril_cooldown = 0.95
	_tendril_timer = 0.62
	_tendril_hit_applied = false
	_tendril_start = global_position + Vector2(facing * 4.0, -70.0)
	_tendril_target = null
	var best_dist := 330.0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.is_dead:
			continue
		var delta_to_enemy: Vector2 = enemy.global_position + Vector2(0.0, -52.0) - _tendril_start
		if delta_to_enemy.x * float(facing) < -34.0:
			continue
		var distance := delta_to_enemy.length()
		if distance < best_dist:
			best_dist = distance
			_tendril_target = enemy as Node2D
	if is_instance_valid(_tendril_target):
		_tendril_target_pos = _tendril_target.global_position + Vector2(0.0, -52.0)
	else:
		_tendril_target_pos = _tendril_start + Vector2(facing * 250.0, -24.0)
	SoundFX.play_sfx("symbiote")
	_spawn_popup(global_position + Vector2(0.0, -116.0), "TENDRIL!", Color(0.9, 0.96, 1.0), false, 0.42)
	queue_redraw()


func _resolve_symbiote_tendril_hit() -> void:
	_tendril_hit_applied = true
	if not is_instance_valid(_tendril_target) or _tendril_target.is_dead:
		return
	SoundFX.play_sfx("heavy",0.04)
	var knockback := Vector2(facing * 540.0, -300.0)
	_tendril_target.take_hit(int(round(38.0 * get_focus_damage_multiplier())), knockback, true)
	combat_action_performed.emit("symbiote_tendril", 1, true)
	_add_symbiote_rage(16.0)
	var impact_pos := _tendril_target.global_position + Vector2(0.0, -52.0)
	var burst := HitBurstScript.new()
	burst.setup(impact_pos, Color(0.08, 0.09, 0.12), 52.0)
	get_parent().add_child(burst)
	_spawn_popup(impact_pos + Vector2(0.0, -36.0), "SMASH!", Color(0.92, 0.96, 1.0), false, 0.58)
	if main_scene:
		main_scene.add_shake(8.0)
		main_scene.trigger_hit_stop(0.045)


func _symbiote_tendril_root_local() -> Vector2:
	# The origin is deliberately inside the suit silhouette, between chest and shoulder.
	return Vector2(float(facing) * 4.5, -70.0)


func _draw_symbiote_tendril() -> void:
	if _tendril_timer <= 0.0:
		return
	var progress := 1.0 - _tendril_timer / 0.62
	var reach := 0.0
	if progress < 0.72:
		reach = smoothstep(0.0, 0.72, progress)
	else:
		reach = 1.0 - smoothstep(0.72, 1.0, progress)
	var start := _symbiote_tendril_root_local()
	var target := to_local(_tendril_target_pos)
	var finish := start.lerp(target, reach)
	var side := float(facing)
	var wave := sin(_anim_time * 22.0) * 8.0
	var bend_amount := clampf(absf(finish.x - start.x) * 0.16, 12.0, 46.0)
	var control := (start + finish) * 0.5 + Vector2(side * bend_amount, -23.0 + wave)
	var points := PackedVector2Array()
	for i in range(15):
		var t := float(i) / 14.0
		points.append(start.lerp(control, t).lerp(control.lerp(finish, t), t))

	# A broad first segment overlaps the shoulder so the tendril reads as living tissue,
	# then narrows toward its striking tip instead of appearing as a floating cable.
	draw_circle(start, 11.0, Color(0.003, 0.006, 0.012))
	draw_circle(start, 7.0, Color(0.025, 0.032, 0.046))
	for i in range(points.size() - 1):
		var t := float(i) / float(points.size() - 1)
		var width := lerpf(16.0, 5.5, t)
		draw_line(points[i], points[i + 1], Color(0.002, 0.004, 0.009), width + 3.0)
		draw_line(points[i], points[i + 1], Color(0.025, 0.034, 0.05), width)
		if i < 5:
			draw_line(points[i] + Vector2(0.0, -1.5), points[i + 1] + Vector2(0.0, -1.5), Color(0.16, 0.19, 0.24, 0.72), 1.2)

	var tip := finish
	draw_circle(tip, 4.0, Color(0.003, 0.006, 0.012))
	draw_line(tip, tip + Vector2(side * 12.0, -5.0), Color(0.003, 0.006, 0.012), 4.2)
	draw_line(tip, tip + Vector2(side * 9.0, 6.0), Color(0.003, 0.006, 0.012), 3.4)


func _draw_symbiote_shield() -> void:
	var amount := _symbiote_shield_extend
	if amount <= 0.01:
		return
	var f := float(facing)
	var shield := PackedVector2Array()
	for p in [
		Vector2(14.0, -100.0), Vector2(40.0, -104.0), Vector2(67.0, -88.0),
		Vector2(72.0, -57.0), Vector2(62.0, -25.0), Vector2(34.0, -17.0),
		Vector2(19.0, -43.0), Vector2(9.0, -70.0)
	]:
		shield.append(Vector2(p.x * f * amount, p.y))
	draw_polygon(shield, PackedColorArray([Color(0.006, 0.009, 0.018, 0.96 * amount)]))
	var outline := shield.duplicate()
	outline.append(shield[0])
	draw_polyline(outline, Color(0.32, 0.38, 0.46, 0.92 * amount), 3.2)
	draw_polyline(PackedVector2Array([
		Vector2(21.0 * f * amount, -91.0), Vector2(47.0 * f * amount, -82.0),
		Vector2(55.0 * f * amount, -60.0), Vector2(43.0 * f * amount, -34.0)
	]), Color(0.56, 0.64, 0.72, 0.78 * amount), 2.2)
	for i in range(3):
		var y := -82.0 + float(i) * 19.0
		draw_line(Vector2(24.0 * f * amount, y), Vector2(59.0 * f * amount, y + 7.0), Color(0.26, 0.31, 0.39, 0.8 * amount), 1.5)


func _try_attach_web_swing() -> bool:
	if _web_swing_active or not is_instance_valid(main_scene) or not main_scene.has_method("get_web_swing_anchors"):
		return false
	var anchors: Array = main_scene.get_web_swing_anchors()
	var best_anchor := Vector2.ZERO
	var best_score := INF
	for value in anchors:
		if typeof(value) != TYPE_VECTOR2:
			continue
		var anchor: Vector2 = value
		var offset := anchor - global_position
		if offset.y > -120.0 or offset.x * float(facing) < 105.0:
			continue
		var distance := offset.length()
		if distance < 245.0 or distance > 690.0:
			continue
		var score := distance + absf(offset.x) * 0.07
		if score < best_score:
			best_score = score
			best_anchor = anchor
	if best_score == INF:
		return false

	_web_swing_anchor = best_anchor
	_web_swing_length = clampf(global_position.distance_to(best_anchor), 255.0, 690.0)
	_web_swing_age = 0.0
	_swing_trick_used = false
	_web_swing_active = true
	_web_cooldown = 0.3
	_invuln_timer = maxf(_invuln_timer, 0.12)
	SoundFX.play_story_sfx("web_swing", 0.08, -6.0)
	_spawn_popup(global_position + Vector2(0.0, -104.0), "THWIP!", Color(0.88, 0.94, 1.0), false, 0.42)
	return true


func _process_web_swing(delta: float) -> void:
	_web_swing_age += delta
	var direction := Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		facing = 1 if direction > 0.0 else -1
	var radial := (global_position - _web_swing_anchor).normalized()
	var tangent := Vector2(-radial.y, radial.x)
	if tangent.x * direction < 0.0:
		tangent = -tangent
	velocity.y += GRAVITY * 0.88 * delta
	if not is_zero_approx(direction):
		velocity += tangent * (1180.0 * absf(direction) * delta)
	velocity.x = clampf(velocity.x, -1050.0, 1050.0)
	velocity.y = clampf(velocity.y, -1200.0, 1250.0)
	velocity *= 1.0 - minf(0.035, delta * 0.18)
	move_and_slide()

	var rope_vector := global_position - _web_swing_anchor
	var rope_distance := rope_vector.length()
	if rope_distance > _web_swing_length:
		var rope_direction := rope_vector.normalized()
		global_position = _web_swing_anchor + rope_direction * _web_swing_length
		var radial_speed := velocity.dot(rope_direction)
		if radial_speed > 0.0:
			velocity -= rope_direction * radial_speed
	if is_on_floor() and _web_swing_age > 0.18:
		_release_web_swing(false)


func _perform_web_swing_trick() -> void:
	if not _web_swing_active or _swing_trick_used:
		return
	_swing_trick_used = true
	var radial := (global_position - _web_swing_anchor).normalized()
	var tangent := Vector2(-radial.y, radial.x)
	if tangent.x * float(facing) < 0.0:
		tangent = -tangent
	var speed_factor := clampf(velocity.length() / 900.0, 0.45, 1.0)
	velocity += tangent * (110.0 * speed_factor) + Vector2(0.0, -78.0 * speed_factor)
	_add_focus(4)
	_add_hype(4)
	SoundFX.play_story_sfx("wind_rush", 0.04, -5.0)
	SoundFX.boost_music(0.88, 3.8)
	var trick_word := "SPECTACULAR FLIP!" if speed_factor >= 0.82 else "WEB-FLIP!"
	_spawn_popup(global_position + Vector2(0.0, -142.0), trick_word, Color(0.42, 0.92, 1.0), false, 0.72)
	var burst := HitBurstScript.new()
	burst.setup(global_position + Vector2(0.0, -50.0), Color(0.32, 0.88, 1.0), 34.0)
	get_parent().add_child(burst)
	if is_instance_valid(main_scene):
		main_scene.add_shake(1.8)
		main_scene.trigger_hit_stop(0.025)
	combat_action_performed.emit("web_swing_trick", 1, true)


func _release_web_swing(boost: bool) -> void:
	if not _web_swing_active:
		return
	var radial := (global_position - _web_swing_anchor).normalized()
	var tangent := Vector2(-radial.y, radial.x)
	if tangent.x * float(facing) < 0.0:
		tangent = -tangent
	var swing_boost := 310.0 if GameProgress.has_skill("acrobat_sling_master") else 235.0
	velocity += tangent * (swing_boost if boost else 72.0)
	if boost:
		velocity.x += float(facing) * (205.0 if GameProgress.has_skill("acrobat_sling_master") else 155.0)
		velocity.y -= 230.0 if GameProgress.has_skill("acrobat_sling_master") else 190.0
	_web_swing_active = false
	_web_swing_age = 0.0
	_swing_trick_used = false
	_web_cooldown = 0.18
	_invuln_timer = maxf(_invuln_timer, 0.18)
	SoundFX.play_story_sfx("web_release", 0.06, -6.0)


func is_web_swinging() -> bool:
	return _web_swing_active


func _perform_web_shot() -> void:
	var shooter_cooldown := float(GameProgress.get_gadget_stat("web_shooters", "cooldown"))
	if GameProgress.has_skill("inventor_web_snares"):
		shooter_cooldown = minf(shooter_cooldown, 0.22)
	elif GameProgress.has_skill("inventor_rapid_web"):
		shooter_cooldown = minf(shooter_cooldown, 0.27)
	var shooter_level := GameProgress.get_gadget_level("web_shooters")
	_web_cooldown = shooter_cooldown * maxf(0.82, 1.0 - float(shooter_level) * 0.03)
	SoundFX.play_sfx("thwip")
	var proj := WebProjectileScript.new()
	proj.speed = float(GameProgress.get_gadget_stat("web_shooters", "speed"))
	var start := global_position + Vector2(facing * 28.0, -56.0)
	var shot_direction := Vector2(float(facing), 0.0)
	var best_camera: Node2D = null
	var best_distance := 700.0
	for candidate in get_tree().get_nodes_in_group("fisk_cameras"):
		if not candidate is Node2D or not is_instance_valid(candidate):
			continue
		if bool(candidate.get("is_disabled")):
			continue
		var target_point: Vector2 = (candidate as Node2D).global_position + Vector2(0.0, -40.0)
		var offset := target_point - start
		var distance := offset.length()
		if distance > best_distance or distance < 1.0:
			continue
		var direction_to_target := offset / distance
		if direction_to_target.dot(Vector2(float(facing), 0.0)) < 0.28:
			continue
		best_camera = candidate as Node2D
		best_distance = distance
	if is_instance_valid(best_camera):
		shot_direction = (best_camera.global_position + Vector2(0.0, -40.0) - start).normalized()
	proj.setup(start, shot_direction, self)
	get_parent().add_child(proj)
	_spawn_popup(start + shot_direction * 30.0 + Vector2(0.0, -12.0), "THWIP!", Color.WHITE, false, 0.5)


func get_web_shot_duration() -> float:
	return float(GameProgress.get_gadget_stat("web_shooters", "web_duration"))


func _use_selected_gadget() -> void:
	var gadget_id := GameProgress.get_selected_gadget()
	if not GameProgress.is_gadget_owned(gadget_id):
		gadget_id = "web_shooters"
	if float(_gadget_cooldowns.get(gadget_id, 0.0)) > 0.0:
		return
	var cooldown_stat := "burst_cooldown" if gadget_id == "web_shooters" else "cooldown"
	_gadget_cooldowns[gadget_id] = GameProgress.get_gadget_stat(gadget_id, cooldown_stat)
	var level := GameProgress.get_gadget_level(gadget_id)
	var start := global_position + Vector2(float(facing) * 32.0, -66.0)
	match gadget_id:
		"web_shooters":
			_perform_gadget_web_burst(start, level)
			_spawn_popup(global_position + Vector2(0.0, -112.0), "WEB BURST!", Color(0.72, 0.91, 1.0), false, 0.55)
		"web_bomb", "impact_web":
			var projectile := GadgetProjectileScript.new()
			projectile.setup(start, Vector2(float(facing), -0.035).normalized(), self, gadget_id, level)
			get_parent().add_child(projectile)
			SoundFX.play_sfx("thwip")
			_spawn_popup(global_position + Vector2(0.0, -112.0), "WEB BOMB!" if gadget_id == "web_bomb" else "IMPACT WEB!", Color(0.72, 0.91, 1.0), false, 0.58)
		"spider_drone":
			var drone := SpiderDroneScript.new()
			drone.setup(self, level)
			get_parent().add_child(drone)
			SoundFX.play_sfx("repulsor", 0.08)
			_spawn_popup(global_position + Vector2(0.0, -112.0), "DRONE ONLINE!", Color(0.43, 0.88, 1.0), false, 0.62)


func _perform_gadget_web_burst(start: Vector2, level: int) -> void:
	var spread := 0.14 - float(level) * 0.009
	var directions := [
		Vector2(float(facing), -spread).normalized(),
		Vector2(float(facing), 0.0),
		Vector2(float(facing), spread).normalized()
	]
	for index in range(directions.size()):
		var projectile := WebProjectileScript.new()
		projectile.speed = float(GameProgress.get_gadget_stat("web_shooters", "speed"))
		projectile.max_distance = 690.0 + float(level) * 28.0
		projectile.setup(start + Vector2(0.0, float(index - 1) * 5.0), directions[index], self, "gadget_web_burst")
		get_parent().add_child(projectile)


func on_environment_throw_hit(hit_count: int = 1) -> void:
	if hit_count <= 0:
		return
	var style_step := mini(hit_count, 3)
	combat_action_performed.emit("environment_throw", style_step, true)
	_register_combo_hit(7 + mini(hit_count, 3) * 2)


func _select_gadget_slot(slot_index: int) -> bool:
	if slot_index < 0 or slot_index >= GameProgress.GADGET_DEFS.size():
		return false
	var definition: Dictionary = GameProgress.GADGET_DEFS[slot_index]
	var gadget_id := str(definition.get("id", ""))
	if not GameProgress.is_gadget_owned(gadget_id):
		_spawn_popup(global_position + Vector2(0.0, -116.0), "LOCKED  •  %d TOKENS" % GameProgress.get_gadget_purchase_cost(gadget_id), Color(1.0, 0.75, 0.28), false, 0.62)
		return false
	if GameProgress.get_selected_gadget() == gadget_id:
		return true
	if not GameProgress.select_gadget(gadget_id):
		return false
	_spawn_popup(global_position + Vector2(0.0, -116.0), str(definition.get("title", gadget_id)), Color(0.45, 0.91, 1.0), false, 0.52)
	SoundFX.play_sfx("thwip", 0.035)
	return true


func on_gadget_hit(action_id: String, _enemy: Node = null) -> void:
	var style_action := action_id
	match action_id:
		"gadget_web_burst": style_action = "gadget_web_burst"
		"web_bomb": style_action = "gadget_web_bomb"
		"impact_web": style_action = "gadget_impact_web"
		"spider_drone": style_action = "gadget_drone_hit"
		_: return
	combat_action_performed.emit(style_action, 1, true)
	if action_id == "spider_drone":
		_register_combo_hit(2)
		return
	_register_combo_hit(6)
	_add_focus(4)
	_add_hype(4)


func _perform_web_zip() -> void:
	if GameProgress.has_skill("acrobat_sling_master") and not is_on_floor():
		_zip_cooldown = 0.34
	else:
		_zip_cooldown = 0.50 if GameProgress.has_skill("acrobat_web_zip") else 0.68
	var anchor := Vector2.ZERO
	if is_instance_valid(main_scene) and main_scene.has_method("get_web_zip_anchor"):
		anchor = main_scene.get_web_zip_anchor(global_position, facing)
	if anchor == Vector2.ZERO:
		anchor = global_position + Vector2(float(facing) * 450.0, -220.0)
	_zip_anchor = anchor
	_zip_timer = 0.42
	var zip_direction := (_zip_anchor - (global_position + Vector2(float(facing) * 18.0, -58.0))).normalized()
	velocity = zip_direction * (1220.0 if GameProgress.has_skill("acrobat_web_zip") else 1040.0)
	_invuln_timer = 0.24
	SoundFX.play_sfx("thwip")
	var perfect_counter := _sense_active and CombatEvolution.is_perfect_dodge_window(self)
	if perfect_counter:
		_counter_buff = true
		_add_hype(22 if GameProgress.has_skill("fighter_counter_mastery") else 18)
		_add_focus(18)
		CombatEvolution.trigger_perfect_dodge(self)
		SoundFX.boost_music(1.0, 4.2)
		if _quip_cooldown <= 0.0 and randf() < 0.68:
			_say_quip(QUIPS_DODGE.pick_random())
		_spawn_popup(global_position + Vector2(0, -118), "COUNTER WINDOW!", Color(1.0, 0.92, 0.15), false, 0.65)
	else:
		_spawn_popup(global_position + Vector2(0, -76), "ZIP!", Color(0.85, 0.95, 1.0), false, 0.45)
	combat_action_performed.emit("spider_counter", 1, perfect_counter)


func _perform_web_counter() -> bool:
	var best_enemy: Node2D = null
	var best_score := INF
	for value in get_tree().get_nodes_in_group("enemies"):
		var enemy := value as Node2D
		if not is_instance_valid(enemy) or enemy.is_queued_for_deletion() or bool(enemy.get("is_dead")):
			continue
		var offset := enemy.global_position - global_position
		if offset.x * float(facing) < -28.0:
			continue
		var distance := offset.length()
		if distance < 48.0 or distance > 520.0:
			continue
		var committing := enemy.has_method("is_committing_attack") and bool(enemy.call("is_committing_attack"))
		var score := distance - (105.0 if committing else 0.0)
		if score < best_score:
			best_score = score
			best_enemy = enemy
	if not is_instance_valid(best_enemy):
		return false

	var max_hp_value: Variant = best_enemy.get("max_hp")
	var enemy_max_hp := int(max_hp_value) if max_hp_value != null else 100
	var is_boss := enemy_max_hp >= 400
	var damage := maxi(12, int(round(float(enemy_max_hp) * 0.025))) if is_boss else 20
	var pull_direction := -1.0 if best_enemy.global_position.x > global_position.x else 1.0
	var impact_pos := best_enemy.global_position + Vector2(0.0, -46.0)
	best_enemy.call("take_hit", damage, Vector2(pull_direction * (155.0 if is_boss else 350.0), -135.0), true)
	if best_enemy.has_method("apply_web"):
		best_enemy.call("apply_web", 0.22 if is_boss else 1.18)

	_counter_buff = false
	_pull_cooldown = 0.82
	_pull_line_timer = 0.22
	_pull_target_pos = impact_pos
	_register_combo_hit(11)
	_add_focus(8)
	combat_action_performed.emit("spider_web_counter", 1, true)
	_spawn_popup(impact_pos + Vector2(0.0, -30.0), "WEB COUNTER!", Color(0.42, 0.93, 1.0), false, 0.68)
	SoundFX.play_sfx("thwip", 0.04)
	SoundFX.boost_music(0.84, 2.8)
	if is_instance_valid(main_scene):
		if main_scene.has_method("add_shake"):
			main_scene.call("add_shake", 4.2)
		if main_scene.has_method("trigger_hit_stop"):
			main_scene.call("trigger_hit_stop", 0.035)
	return true


func _perform_web_action() -> void:
	if _counter_buff and _perform_web_counter():
		return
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
		_pull_cooldown = 0.42 if GameProgress.has_skill("inventor_web_control") else 0.6
		_pull_line_timer = 0.2
		_pull_target_pos = best_prop.global_position + Vector2(0, -24)
		SoundFX.play_sfx("thwip")
		best_prop.launch(float(facing))
		_spawn_popup(global_position + Vector2(0, -88), "YEET!", Color(0.4, 0.95, 1.0), false, 0.55)
		return

	var best_enemy: Node2D = null
	var best_dist := 680.0 if GameProgress.has_skill("inventor_tether_mastery") else 540.0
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
		_add_focus(9)
		if GameProgress.has_skill("inventor_tether_mastery"):
			_pull_cooldown = 0.48
		else:
			_pull_cooldown = 0.63 if GameProgress.has_skill("inventor_web_control") else 0.9
		_pull_line_timer = 0.22
		_pull_target_pos = best_enemy.global_position + Vector2(0, -44)
		SoundFX.play_sfx("thwip")
		var pull_dir := (global_position + Vector2(facing * 54.0, 0.0) - best_enemy.global_position).normalized()
		best_enemy.velocity = Vector2(pull_dir.x * 680.0, -240.0)
		best_enemy.apply_web(2.0 if GameProgress.has_skill("inventor_web_snares") else 1.3)
		combat_action_performed.emit("web_pull", 1, true)
		_spawn_popup(_pull_target_pos + Vector2(0, -32), "YOINK!", Color(0.9, 0.95, 1.0), false, 0.6)
		SoundFX.boost_music(0.72, 2.6)
		if _quip_cooldown <= 0.0:
			_say_quip(QUIPS_WEB.pick_random())
	else:
		_pull_cooldown = 0.3
		_spawn_popup(global_position + Vector2(0, -88), "Мимо!", Color(0.8, 0.8, 0.8), false, 0.45)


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
	var ultimate_hit := false
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.is_dead:
			continue
		var ec: Vector2 = enemy.global_position + Vector2(0, -44)
		var ultimate_range := 455.0 if GameProgress.has_skill("inventor_storm") else 390.0
		var ultimate_damage := 70 if GameProgress.has_skill("inventor_storm") else 58
		ultimate_damage = int(round(float(ultimate_damage) * get_focus_damage_multiplier()))
		if global_position.distance_to(ec) <= ultimate_range:
			_ult_web_targets.append(ec)
			var push_x := 1.0 if ec.x >= global_position.x else -1.0
			enemy.apply_web(3.0)
			enemy.take_hit(ultimate_damage, Vector2(push_x * 460.0, -380.0), true)
			ultimate_hit = true
			var burst := HitBurstScript.new()
			burst.setup(ec, Color(0.4, 0.95, 1.0), 54.0)
			get_parent().add_child(burst)
			_register_combo_hit(0)

	combat_action_performed.emit("ultimate", 1, ultimate_hit)
	emit_signal("stats_changed", hp, max_hp, _hit_combo_count, hype, max_hype)


func on_web_hit(_enemy: Node) -> void:
	if GameProgress.has_skill("inventor_web_snares") and is_instance_valid(_enemy) and _enemy.has_method("apply_web"):
		_enemy.apply_web(0.65)
	combat_action_performed.emit("web_hit", 1, true)
	_register_combo_hit(6)
	if randf() < 0.45 and _quip_cooldown <= 0.0:
		_say_quip(QUIPS_WEB.pick_random())


func _add_hype(amount: int) -> void:
	hype = mini(max_hype, hype + amount)
	emit_signal("stats_changed", hp, max_hp, _hit_combo_count, hype, max_hype)


func _add_focus(amount: int) -> void:
	if amount <= 0:
		return
	var gain := int(round(float(amount) * (1.25 if GameProgress.has_skill("fighter_focus") else 1.0)))
	focus = mini(max_focus, focus + gain)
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


func _register_combo_hit(hype_gain: int) -> void:
	_hit_combo_count += 1
	_hit_combo_expire = 3.4 if GameProgress.has_skill("fighter_pressure") else 2.8
	var adjusted_hype_gain := hype_gain
	if GameProgress.has_skill("fighter_pressure"):
		adjusted_hype_gain = int(round(float(adjusted_hype_gain) * 1.15))
	hype = mini(max_hype, hype + adjusted_hype_gain)
	_add_focus(6 if hype_gain <= 7 else 8)
	if _hit_combo_count > 0 and _hit_combo_count % 3 == 0:
		_add_focus(4)
	if symbiote_suit:
		_add_symbiote_rage(11.0)
	emit_signal("stats_changed", hp, max_hp, _hit_combo_count, hype, max_hype)


func _add_symbiote_rage(amount: float) -> void:
	if not symbiote_suit or symbiote_overdrive_timer > 0.0:
		return
	var was_below_max := symbiote_rage < MAX_SYMBIOTE_RAGE
	symbiote_rage = minf(MAX_SYMBIOTE_RAGE, symbiote_rage + amount)
	if was_below_max and symbiote_rage >= MAX_SYMBIOTE_RAGE:
		symbiote_overdrive_timer = 3.2
		SoundFX.play_sfx("symbiote")
		_spawn_popup(global_position + Vector2(0.0, -154.0), "RAGE UNLEASHED!", Color(0.92, 0.94, 1.0), false, 1.0)
	_emit_rage_changed()


func _update_symbiote_rage(delta: float) -> void:
	if not symbiote_suit:
		return
	if symbiote_overdrive_timer > 0.0:
		symbiote_overdrive_timer = maxf(0.0, symbiote_overdrive_timer - delta)
		if symbiote_overdrive_timer <= 0.0:
			symbiote_rage = 34.0
		_emit_rage_changed()
	elif _hit_combo_expire <= 0.0 and symbiote_rage > 0.0:
		symbiote_rage = maxf(0.0, symbiote_rage - 5.5 * delta)
		_emit_rage_changed()


func get_symbiote_attack_multiplier() -> float:
	if not symbiote_suit:
		return 1.0
	if symbiote_overdrive_timer > 0.0:
		return 1.48
	if symbiote_rage >= 70.0:
		return 1.24
	if symbiote_rage >= 35.0:
		return 1.12
	return 1.0


func get_symbiote_incoming_multiplier() -> float:
	if not symbiote_suit or _symbiote_shield_extend >= 0.55:
		return 1.0
	if symbiote_overdrive_timer > 0.0:
		return 1.28
	if symbiote_rage >= 70.0:
		return 1.20
	return 1.0


func _emit_rage_changed() -> void:
	var rage_value := int(round(symbiote_rage))
	var dangerous := symbiote_rage >= 70.0 or symbiote_overdrive_timer > 0.0
	if rage_value == _last_reported_rage and dangerous == _last_reported_dangerous:
		return
	_last_reported_rage = rage_value
	_last_reported_dangerous = dangerous
	rage_changed.emit(rage_value, int(MAX_SYMBIOTE_RAGE), dangerous)


func take_damage(amount: int, knockback: Vector2) -> void:
	if is_dead or _invuln_timer > 0.0:
		return
	var final_amount := amount
	if symbiote_suit and _symbiote_shield_extend >= 0.55:
		final_amount = maxi(1, int(ceil(float(amount) * 0.38)))
	elif symbiote_suit:
		final_amount = maxi(1, int(ceil(float(amount) * get_symbiote_incoming_multiplier())))
	hp = max(0, hp - final_amount)
	_invuln_timer = 0.55
	velocity = knockback
	_hit_combo_count = 0
	SoundFX.play_sfx("hurt")
	emit_signal("stats_changed", hp, max_hp, _hit_combo_count, hype, max_hype)
	_spawn_popup(global_position + Vector2(0, -82), "OUCH!", Color(1.0, 0.3, 0.3), false, 0.6)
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
	_spawn_popup(global_position + Vector2(0, -90), "PIZZA TIME! +%d" % amount, Color(0.3, 1.0, 0.45), false, 0.95)


func try_say_combat_quip(msg: String) -> bool:
	if msg.strip_edges().is_empty() or _quip_cooldown > 0.0:
		return false
	_say_quip(msg)
	return true


func _say_quip(msg: String) -> void:
	_quip_cooldown = 2.4
	_spawn_popup(global_position + Vector2(0, -148), msg, Color.WHITE, true, 1.35)


func _spawn_popup(pos: Vector2, msg: String, col: Color, speech: bool, dur: float) -> void:
	var p := ComicPopupScript.new()
	p.setup(pos, msg, col, speech, dur)
	get_parent().add_child(p)


func set_cinematic_injured(enabled: bool) -> void:
	_cinematic_injured = enabled
	if enabled:
		velocity = Vector2.ZERO
		_mask_expression = "fear"
		_mask_expression_timer = 12.0
	else:
		_mask_expression = "neutral"
		_mask_expression_timer = 0.0
	queue_redraw()


func _draw() -> void:
	if _cinematic_injured:
		_draw_cinematic_injured()
		return
	var web_core := Color(0.008, 0.012, 0.022) if symbiote_suit else Color.WHITE
	var web_edge := Color(0.55, 0.62, 0.72, 0.92) if symbiote_suit else Color(0.012, 0.018, 0.03, 0.9)
	if _ult_timer > 0.0:
		draw_circle(Vector2(0, -52), 140.0 * (_ult_timer / 0.42), Color(1, 1, 1, 0.25))
		for target_pos in _ult_web_targets:
			var end := to_local(target_pos)
			draw_line(Vector2(0, -56), end, web_edge, 5.0)
			draw_line(Vector2(0, -56), end, web_core, 2.5)

	if _zip_timer > 0.0:
		var zip_end := to_local(_zip_anchor)
		draw_line(Vector2(facing * 18, -62), zip_end, web_edge, 5.0)
		draw_line(Vector2(facing * 18, -62), zip_end, web_core, 2.5)

	if _pull_line_timer > 0.0:
		var pull_end := to_local(_pull_target_pos)
		draw_line(Vector2(facing * 18, -54), pull_end, web_edge, 5.0)
		draw_line(Vector2(facing * 18, -54), pull_end, web_core, 2.5)

	if _web_swing_active:
		var hand := Vector2(float(facing) * 11.0, -77.0)
		var anchor_local := to_local(_web_swing_anchor)
		var control := (hand + anchor_local) * 0.5 + Vector2(0.0, -30.0)
		var rope_points := PackedVector2Array()
		for i in range(17):
			var t := float(i) / 16.0
			rope_points.append(hand.lerp(control, t).lerp(control.lerp(anchor_local, t), t))
		draw_polyline(rope_points, web_edge, 5.0)
		draw_polyline(rope_points, web_core, 2.5)
		draw_circle(hand, 4.0, web_edge)

	var f := float(facing)
	var airborne := true if menu_showcase_mode else not is_on_floor()
	var running := absf(velocity.x) > 40.0 and not airborne
	var phase := _anim_time * 15.0
	var stride := sin(phase) if running else 0.0
	var bob := -absf(sin(phase)) * 4.0 if running else sin(_anim_time * 3.6) * 1.8
	var lean := (5.0 * f) if running else ((7.0 * f) if airborne else (1.5 * f))

	# Ultimate Spider-Man comic palette; symbiote mode converts the panels to living black.
	var red := Color(0.84, 0.11, 0.16)
	var red_dark := Color(0.54, 0.05, 0.1)
	var blue := Color(0.08, 0.29, 0.48)
	var blue_dark := Color(0.04, 0.15, 0.28)
	var ink := Color(0.07, 0.07, 0.1)
	if symbiote_suit:
		red = Color(0.012, 0.018, 0.03)
		red_dark = Color(0.003, 0.006, 0.012)
		blue = Color(0.045, 0.058, 0.078)
		blue_dark = Color(0.008, 0.014, 0.024)
		ink = Color(0.002, 0.004, 0.008)

	if _counter_buff:
		draw_circle(Vector2(0, -54 + bob), 46.0, Color(1.0, 0.92, 0.2, 0.22))

	# Hip & shoulder anchors
	var hip := Vector2(0.0, -38.0 + bob)
	var sh_y := -74.0 + bob
	var shoulder_f := Vector2(lean + 7.0 * f, sh_y)
	var shoulder_b := Vector2(lean - 8.0 * f, sh_y + 1.0)

	# Articulated Back Leg
	var b_knee := Vector2((-6.0 - stride * 12.0) * f, -19.0 + bob)
	var b_foot := Vector2((-10.0 - stride * 20.0) * f, -1.0)
	if airborne:
		b_knee = Vector2(-13.0 * f, -22.0)
		b_foot = Vector2(-21.0 * f, -6.0)
	if menu_showcase_mode:
		var swing := sin(_anim_time * 2.0) * 2.2
		b_knee = Vector2(-18.0 * f, -25.0 + swing)
		b_foot = Vector2(-35.0 * f, -5.0 + swing)
	_draw_segment(hip + Vector2(-4 * f, 0), b_knee, blue_dark, ink, 10.5)
	_draw_segment(b_knee, b_foot, red_dark, ink, 8.5)
	_draw_boot(b_foot, f, red_dark, ink)

	# Articulated Back Arm
	var b_elbow := shoulder_b + Vector2((-9.0 + stride * 8.0) * f, 12.0)
	var b_hand := b_elbow + Vector2((-4.0 + stride * 10.0) * f, 11.0)
	if airborne:
		b_elbow = shoulder_b + Vector2(-14.0 * f, -6.0)
		b_hand = b_elbow + Vector2(-12.0 * f, -8.0)
	_draw_segment(shoulder_b, b_elbow, blue_dark, ink, 7.5)
	_draw_segment(b_elbow, b_hand, red_dark, ink, 6.8)
	draw_circle(b_hand, 4.5, red_dark)

	# Athletic Tapered Torso (V-taper + cel-shading)
	var torso_pts := PackedVector2Array([
		Vector2(lean - 13.0, sh_y - 3.0),
		Vector2(lean + 13.0, sh_y - 3.0),
		Vector2(8.0, hip.y + 2.0),
		Vector2(-8.0, hip.y + 2.0),
	])
	draw_polygon(torso_pts, PackedColorArray([blue]))
	# Red chest/abs panel
	var chest_pts := PackedVector2Array([
		Vector2(lean - 7.5, sh_y - 3.0),
		Vector2(lean + 8.5, sh_y - 3.0),
		Vector2(5.5, hip.y - 4.0),
		Vector2(-5.5, hip.y - 4.0),
	])
	draw_polygon(chest_pts, PackedColorArray([red]))
	# Red waist belt
	draw_rect(Rect2(-8.0, hip.y - 5.0, 16.0, 6.0), red, true)
	# Subtle side shadow
	var shad_pts := PackedVector2Array([
		Vector2(lean - 12.5 * f, sh_y - 2.0),
		Vector2(lean - 5.5 * f, sh_y - 2.0),
		Vector2(-4.5 * f, hip.y + 1.0),
		Vector2(-8.0 * f, hip.y + 1.0),
	])
	draw_polygon(shad_pts, PackedColorArray([blue_dark]))
	draw_polyline(PackedVector2Array([torso_pts[0], torso_pts[1], torso_pts[2], torso_pts[3], torso_pts[0]]), ink, 2.0)

	# Crisp Spider Emblem on Chest
	var emb := Vector2(lean + 1.5 * f, sh_y + 12.0)
	var emblem_col := Color(0.91, 0.95, 1.0) if symbiote_suit else ink
	draw_circle(emb, 3.2 if symbiote_suit else 2.8, emblem_col)
	for side in [-1.0, 1.0]:
		draw_line(emb, emb + Vector2(side * 7.5, -5.0), emblem_col, 1.8 if symbiote_suit else 1.4)
		draw_line(emb, emb + Vector2(side * 8.0, 0.5), emblem_col, 1.8 if symbiote_suit else 1.4)
		draw_line(emb, emb + Vector2(side * 7.0, 6.0), emblem_col, 1.8 if symbiote_suit else 1.4)

	# Articulated Front Leg
	var f_knee := Vector2((7.0 + stride * 14.0) * f, -19.0 + bob)
	var f_foot := Vector2((10.0 + stride * 20.0) * f, -1.0)
	if airborne:
		f_knee = Vector2(16.0 * f, -34.0)
		f_foot = Vector2(9.0 * f, -16.0)
	if menu_showcase_mode:
		var swing := sin(_anim_time * 2.0 + 1.2) * 2.0
		f_knee = Vector2(18.0 * f, -37.0 + swing)
		f_foot = Vector2(31.0 * f, -22.0 + swing)
	_draw_segment(hip + Vector2(4 * f, 0), f_knee, blue, ink, 11.0)
	_draw_segment(f_knee, f_foot, red, ink, 8.8)
	_draw_boot(f_foot, f, red, ink)

	# Expressive Ultimate Spider-Man Head
	var head_c := Vector2(lean + 3.0 * f, sh_y - 16.0)
	_draw_oval(head_c, 12.5, 15.0, red, ink)
	# Subtle mask web lines
	draw_line(head_c + Vector2(0, -14), head_c + Vector2(0, 13), Color(0, 0, 0, 0.35), 1.1)
	draw_line(head_c + Vector2(-11, -3), head_c + Vector2(11, -3), Color(0, 0, 0, 0.35), 1.1)
	draw_line(head_c + Vector2(-9, -10), head_c + Vector2(9, 8), Color(0, 0, 0, 0.3), 1.0)
	draw_line(head_c + Vector2(9, -10), head_c + Vector2(-9, 8), Color(0, 0, 0, 0.3), 1.0)

	# Sharp Angled Comic Eyes
	var eye_open := 1.0
	if _mask_expression == "squint" or _attack_timer > 0.0:
		eye_open = 0.62
	elif _mask_expression == "fear":
		eye_open = 1.24
	if _mask_blink_timer > 0.0:
		eye_open = lerpf(eye_open, 0.06, clampf(_mask_blink_timer / 0.12, 0.0, 1.0))
	var eye_f := PackedVector2Array([
		head_c + Vector2(2.5 * f, -2.5),
		head_c + Vector2(11.5 * f, -8.5 * eye_open),
		head_c + Vector2(10.5 * f, 2.5 * eye_open),
		head_c + Vector2(3.5 * f, 3.0),
	])
	var eye_b := PackedVector2Array([
		head_c + Vector2(-1.0 * f, -2.5),
		head_c + Vector2(-8.0 * f, -8.0 * eye_open),
		head_c + Vector2(-7.5 * f, 2.0 * eye_open),
		head_c + Vector2(-2.0 * f, 2.5),
	])
	if _mask_expression == "fear":
		eye_f = _scale_eye_shape(eye_f, head_c + Vector2(7.0 * f, -2.5), 1.12, 1.12)
		eye_b = _scale_eye_shape(eye_b, head_c + Vector2(-5.0 * f, -2.5), 1.12, 1.12)
	if eye_open > 0.18:
		draw_polygon(eye_f, PackedColorArray([Color.WHITE]))
		draw_polyline(PackedVector2Array([eye_f[0], eye_f[1], eye_f[2], eye_f[3], eye_f[0]]), ink, 2.0)
		draw_polygon(eye_b, PackedColorArray([Color(0.92, 0.94, 0.98)]))
		draw_polyline(PackedVector2Array([eye_b[0], eye_b[1], eye_b[2], eye_b[3], eye_b[0]]), ink, 1.8)
	else:
		draw_line(head_c + Vector2(-9.0 * f, -2.0), head_c + Vector2(-1.0 * f, -2.0), ink, 2.6)
		draw_line(head_c + Vector2(3.0 * f, -2.0), head_c + Vector2(12.0 * f, -2.0), ink, 2.6)

	# Articulated Front Arm (Attack / Web / Idle)
	var f_elbow := shoulder_f + Vector2((9.0 - stride * 8.0) * f, 11.0)
	var f_hand := f_elbow + Vector2((10.0 - stride * 8.0) * f, 4.0)
	if _attack_timer > 0.0:
		if _combo_step == 3:
			f_elbow = shoulder_f + Vector2(14.0 * f, -10.0)
			f_hand = f_elbow + Vector2(16.0 * f, -20.0)
		else:
			f_elbow = shoulder_f + Vector2(18.0 * f, 1.0)
			f_hand = f_elbow + Vector2(22.0 * f, -2.0)
	elif symbiote_suit and _symbiote_shield_extend > 0.01:
		var shield_amount := _symbiote_shield_extend
		f_elbow = shoulder_f + Vector2(15.0 * f, -5.0 * shield_amount)
		f_hand = f_elbow + Vector2(25.0 * f * shield_amount, -10.0 * shield_amount)
	elif airborne:
		f_elbow = shoulder_f + Vector2(12.0 * f, -3.0)
		f_hand = f_elbow + Vector2(16.0 * f, -8.0)
	if menu_showcase_mode:
		var reach := sin(_anim_time * 1.55) * 2.6
		f_elbow = shoulder_f + Vector2(20.0 * f, -13.0 + reach)
		f_hand = f_elbow + Vector2(27.0 * f, -30.0 + reach)

	_draw_segment(shoulder_f, f_elbow, blue, ink, 8.0)
	_draw_segment(f_elbow, f_hand, red, ink, 7.2)
	draw_circle(f_hand, 5.2, ink)
	draw_circle(f_hand, 3.8, red)
	if menu_showcase_mode:
		# The title-screen web line uses the exact same player sprite as gameplay.
		var web_anchor := Vector2(86.0, -184.0)
		var web_control := (f_hand + web_anchor) * 0.5 + Vector2(0.0, -24.0)
		var menu_rope := PackedVector2Array()
		for i in range(19):
			var t := float(i) / 18.0
			menu_rope.append(f_hand.lerp(web_control, t).lerp(web_control.lerp(web_anchor, t), t))
		draw_polyline(menu_rope, ink, 2.8)
		draw_polyline(menu_rope, Color(0.96, 0.96, 1.0, 0.92), 1.0)
		draw_circle(web_anchor, 2.0, Color(0.98, 0.98, 1.0))

	# The shield grows out of the forearm while the key is held.
	_draw_symbiote_shield()
	_draw_symbiote_tendril()

	# Spider-Sense comic lightning zig-zags
	if _sense_active:
		var z_col := Color(1.0, 0.92, 0.15)
		for side in [-1.0, 1.0]:
			var p0 := head_c + Vector2(side * 16.0, -14.0)
			var p1 := head_c + Vector2(side * 27.0, -24.0)
			var p2 := head_c + Vector2(side * 21.0, -32.0)
			var p3 := head_c + Vector2(side * 33.0, -44.0)
			draw_polyline(PackedVector2Array([p0, p1, p2, p3]), ink, 5.0)
			draw_polyline(PackedVector2Array([p0, p1, p2, p3]), z_col, 2.5)


func set_mask_expression(expression: String, duration: float = 0.7) -> void:
	_mask_expression = expression if expression in ["neutral", "squint", "fear"] else "neutral"
	_mask_expression_timer = maxf(0.0, duration)


func _update_mask_expression(delta: float) -> void:
	_mask_blink_cooldown = maxf(0.0, _mask_blink_cooldown - delta)
	if _mask_blink_cooldown <= 0.0 and _mask_blink_timer <= 0.0:
		_mask_blink_timer = 0.12
		_mask_blink_cooldown = randf_range(2.4, 4.6)
	_mask_blink_timer = maxf(0.0, _mask_blink_timer - delta)
	_mask_expression_timer = maxf(0.0, _mask_expression_timer - delta)
	if _mask_expression_timer > 0.0:
		return
	var near_final_venom := false
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or not enemy.has_method("is_final_venom"):
			continue
		if global_position.distance_to(enemy.global_position) <= 680.0 and int(enemy.get("phase")) >= 3:
			near_final_venom = true
			break
	if near_final_venom or hp <= int(float(max_hp) * 0.22):
		_mask_expression = "fear"
	elif _sense_active or _attack_timer > 0.0:
		_mask_expression = "squint"
	else:
		_mask_expression = "neutral"


func _scale_eye_shape(points: PackedVector2Array, center: Vector2, x_scale: float, y_scale: float) -> PackedVector2Array:
	var adjusted := PackedVector2Array()
	for point in points:
		adjusted.append(center + Vector2((point.x - center.x) * x_scale, (point.y - center.y) * y_scale))
	return adjusted


func _draw_cinematic_injured() -> void:
	var red := Color(0.84, 0.11, 0.16)
	var red_dark := Color(0.54, 0.05, 0.1)
	var blue := Color(0.08, 0.29, 0.48)
	var blue_dark := Color(0.04, 0.15, 0.28)
	var ink := Color(0.07, 0.07, 0.1)
	if symbiote_suit:
		red = Color(0.012, 0.018, 0.03)
		red_dark = Color(0.003, 0.006, 0.012)
		blue = Color(0.045, 0.058, 0.078)
		blue_dark = Color(0.008, 0.014, 0.024)
		ink = Color(0.002, 0.004, 0.008)
	var breath := sin(_anim_time * 2.0) * 1.1
	var hip := Vector2(0.0, -27.0 + breath)
	# Peter has dropped onto one hip; both legs retain the normal suit proportions.
	_draw_segment(hip + Vector2(-4.0, 0.0), Vector2(-25.0, -17.0), blue_dark, ink, 10.5)
	_draw_segment(Vector2(-25.0, -17.0), Vector2(-46.0, -3.0), red_dark, ink, 8.5)
	_draw_boot(Vector2(-46.0, -3.0), -1.0, red_dark, ink)
	_draw_segment(hip + Vector2(4.0, 0.0), Vector2(20.0, -19.0), blue, ink, 11.0)
	_draw_segment(Vector2(20.0, -19.0), Vector2(48.0, -28.0), red, ink, 8.8)
	_draw_boot(Vector2(48.0, -28.0), 1.0, red, ink)
	# Torso folds forward; the red chest panel and blue side panels stay intact.
	var torso := PackedVector2Array([
		Vector2(-20.0, -82.0 + breath), Vector2(18.0, -80.0 + breath),
		Vector2(26.0, -42.0 + breath), Vector2(8.0, -28.0 + breath),
		Vector2(-18.0, -34.0 + breath)
	])
	draw_polygon(torso, PackedColorArray([blue]))
	draw_polygon(PackedVector2Array([
		Vector2(-11.0, -79.0 + breath), Vector2(11.0, -78.0 + breath),
		Vector2(16.0, -42.0 + breath), Vector2(4.0, -37.0 + breath),
		Vector2(-12.0, -44.0 + breath)
	]), PackedColorArray([red]))
	draw_polyline(PackedVector2Array([torso[0], torso[1], torso[2], torso[3], torso[4], torso[0]]), ink, 3.0)
	# One arm braces against the floor, the other rests protectively over his ribs.
	_draw_segment(Vector2(-16.0, -76.0 + breath), Vector2(-31.0, -54.0), blue_dark, ink, 8.2)
	_draw_segment(Vector2(-31.0, -54.0), Vector2(-45.0, -35.0), red_dark, ink, 7.0)
	draw_circle(Vector2(-45.0, -35.0), 5.0, red_dark)
	_draw_segment(Vector2(15.0, -75.0 + breath), Vector2(30.0, -59.0), blue, ink, 8.0)
	_draw_segment(Vector2(30.0, -59.0), Vector2(16.0, -48.0), red_dark, ink, 7.0)
	draw_circle(Vector2(16.0, -48.0), 4.5, red_dark)
	# Mask and expressive lenses: tired, widened eyes with one scorched edge.
	var head := Vector2(1.0, -100.0 + breath)
	_draw_oval(head, 12.5, 15.0, red, ink)
	draw_line(head + Vector2(-10.0, -4.0), head + Vector2(10.0, 7.0), red_dark, 2.0)
	draw_line(head + Vector2(7.0, -13.0), head + Vector2(13.0, -5.0), ink, 4.0)
	var eye_open := 1.18 if _mask_expression == "fear" else 0.86
	if _mask_blink_timer > 0.0:
		eye_open = lerpf(eye_open, 0.06, clampf(_mask_blink_timer / 0.12, 0.0, 1.0))
	var left_eye := PackedVector2Array([
		head + Vector2(-1.0, -2.0), head + Vector2(-9.0, -8.0 * eye_open),
		head + Vector2(-8.0, 2.4 * eye_open), head + Vector2(-2.0, 3.0)
	])
	var right_eye := PackedVector2Array([
		head + Vector2(2.0, -2.0), head + Vector2(10.0, -8.0 * eye_open),
		head + Vector2(9.0, 2.4 * eye_open), head + Vector2(3.0, 3.0)
	])
	if eye_open > 0.18:
		draw_polygon(left_eye, PackedColorArray([Color(0.94, 0.97, 1.0)]))
		draw_polyline(PackedVector2Array([left_eye[0], left_eye[1], left_eye[2], left_eye[3], left_eye[0]]), ink, 2.0)
		draw_polygon(right_eye, PackedColorArray([Color(0.94, 0.97, 1.0)]))
		draw_polyline(PackedVector2Array([right_eye[0], right_eye[1], right_eye[2], right_eye[3], right_eye[0]]), ink, 2.0)
	else:
		draw_line(head + Vector2(-9.0, -1.0), head + Vector2(-1.0, -1.0), ink, 2.5)
		draw_line(head + Vector2(3.0, -1.0), head + Vector2(11.0, -1.0), ink, 2.5)
	# Torn panel seams, blackened edges and a faint damaged emblem.
	draw_line(Vector2(-7.0, -68.0 + breath), Vector2(1.0, -55.0 + breath), ink, 3.0)
	draw_line(Vector2(1.0, -55.0 + breath), Vector2(-4.0, -43.0 + breath), ink, 2.6)
	draw_circle(Vector2(1.0, -66.0 + breath), 2.6, Color(0.68, 0.76, 0.82, 0.7))


func _draw_segment(a: Vector2, b: Vector2, col: Color, ink: Color, width: float) -> void:
	draw_line(a, b, ink, width + 3.4)
	draw_line(a, b, col, width)


func _draw_boot(ankle: Vector2, f: float, col: Color, ink: Color) -> void:
	var pts := PackedVector2Array([
		ankle + Vector2(-4.0 * f, -3.0),
		ankle + Vector2(9.0 * f, 1.0),
		ankle + Vector2(11.0 * f, 4.0),
		ankle + Vector2(-5.0 * f, 4.0),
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
