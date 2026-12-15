extends Node2D

signal event_started(title: String, event_x: float)
signal event_completed(title: String, reward: int, headline: String)
signal event_failed(title: String)
signal status_changed(message: String)

const ThugScene := preload("res://scenes/thug.tscn")
const BruiserScene := preload("res://scenes/bruiser.tscn")
const StreetShooterScene := preload("res://scenes/street_shooter.tscn")
const StreetCivilianScene := preload("res://scenes/street_civilian.tscn")

const SAFE_EVENT_SPOTS: Array[float] = [2150.0, 3500.0, 4800.0, 6100.0]
const GANG_SPOTS: Array[float] = [1550.0, 2850.0, 4150.0, 5450.0, 6750.0]

var main_scene: Node2D
var player: CharacterBody2D
var _rng := RandomNumberGenerator.new()
var _enabled := false
var _offer_active := false
var _event_active := false
var _event_x := 0.0
var _offer_timer := 0.0
var _event_timer := 0.0
var _cooldown := 12.0
var _event_title := ""
var _event_headline := ""
var _event_reward := 350
var _event_enemies: Array[CharacterBody2D] = []
var _civilian: Node2D = null
var _active_event_type := -1


func _ready() -> void:
	z_index = 24
	_rng.randomize()
	queue_redraw()


func setup(owner: Node2D, hero: CharacterBody2D) -> void:
	main_scene = owner
	player = hero


func set_enabled(value: bool) -> void:
	if _enabled == value:
		return
	_enabled = value
	if _enabled:
		_cooldown = 11.0
	else:
		_clear_offer()


func is_busy() -> bool:
	return _offer_active or _event_active


func _process(delta: float) -> void:
	if not _enabled or not is_instance_valid(main_scene) or not is_instance_valid(player):
		return
	if bool(main_scene.get("_gang_encounter_active")) or bool(main_scene.get("_act_two_segment_active")) or bool(main_scene.get("_act_three_segment_active")) or bool(main_scene.get("_act_four_segment_active")) or bool(main_scene.get("_act_five_segment_active")) or bool(main_scene.get("_venom_boss_active")) or bool(main_scene.get("_shocker_boss_active")) or bool(main_scene.get("_debug_story_preview")) or bool(main_scene.get("_debug_boss_preview")):
		return

	if _event_active:
		_event_timer -= delta
		if _event_timer <= 0.0:
			_fail_event()
		return

	if _offer_active:
		_offer_timer -= delta
		if absf(player.global_position.x - _event_x) <= 235.0 and player.global_position.y < 700.0:
			_start_encounter()
		elif _offer_timer <= 0.0:
			_clear_offer()
			status_changed.emit("СОБЫТИЕ УПУЩЕНО  •  В ГОРОДЕ ЕЩЁ НУЖНА ПОМОЩЬ")
			_cooldown = _rng.randf_range(24.0, 34.0)
		return

	_cooldown -= delta
	if _cooldown <= 0.0:
		_offer_event()
	queue_redraw()


func _offer_event() -> void:
	if not is_instance_valid(player):
		return
	var available: Array[float] = []
	for spot in SAFE_EVENT_SPOTS:
		var safe := true
		for gang_spot in GANG_SPOTS:
			if absf(spot - gang_spot) < 420.0:
				safe = false
				break
		if safe and absf(spot - player.global_position.x) <= 1650.0:
			available.append(spot)
	if available.is_empty():
		available = SAFE_EVENT_SPOTS.duplicate()
	var closest := available[0]
	var closest_distance := absf(closest - player.global_position.x)
	for spot in available:
		var distance := absf(spot - player.global_position.x)
		if distance < closest_distance:
			closest = spot
			closest_distance = distance
	_event_x = closest
	_offer_active = true
	_offer_timer = 34.0
	status_changed.emit("СИГНАЛ ПОЛИЦИИ  •  РЯДОМ ПРОИСХОДИТ ПРЕСТУПЛЕНИЕ")
	queue_redraw()


func _start_encounter(event_type_override: int = -1) -> void:
	if _event_active:
		return
	_offer_active = false
	_event_active = true
	_event_timer = 48.0
	var enemy_types: Array[String] = []
	var event_type := event_type_override
	if event_type < 0:
		var shocker_raids := is_instance_valid(main_scene) and bool(main_scene.get("_act_four_campaign_complete"))
		event_type = _rng.randi_range(0, 4) if shocker_raids else _rng.randi_range(0, 3)
	_active_event_type = event_type
	match event_type:
		0:
			_event_title = "ОГРАБЛЕНИЕ НА УЛИЦЕ"
			_event_headline = "DAILY BUGLE: «ЧЕЛОВЕК-ПАУК СОРВАЛ УЛИЧНОЕ ОГРАБЛЕНИЕ»"
			_event_reward = 350
			enemy_types = ["thug", "thug", "shooter"]
		1:
			_event_title = "СДЕЛКА С ОРУЖИЕМ"
			_event_headline = "ПОЛИЦИЯ: «НЕЗАКОННАЯ ПАРТИЯ ОРУЖИЯ ИЗЪЯТА»"
			_event_reward = 500
			enemy_types = ["shooter", "thug", "shooter", "thug"]
		2:
			_event_title = "ГРОМИЛА У МЕТРО"
			_event_headline = "DAILY BUGLE: «ГЕРОЙ В ЧЁРНОМ СПАС НЕСКОЛЬКО ЖИТЕЛЕЙ»"
			_event_reward = 450
			enemy_types = ["bruiser", "thug", "thug"]
		3:
			_event_title = "ПОГОНЯ ЗА ГРАБИТЕЛЕМ"
			_event_headline = "ПОЛИЦИЯ: «ПОДОЗРЕВАЕМЫЙ ЗАДЕРЖАН ПОСЛЕ ПОГОНИ ЧЕЛОВЕКА-ПАУКА»"
			_event_reward = 600
			_event_timer = 56.0
			enemy_types = ["runner", "shooter"]
		_:
			_event_title = "ВИБРАЦИОННЫЙ НАЛЁТ"
			_event_headline = "DAILY BUGLE: «ВИБРАЦИОННОЕ ОРУЖИЕ НА УЛИЦАХ — КТО СТОИТ ЗА НАПАДЕНИЯМИ?»"
			_event_reward = 650
			enemy_types = ["shooter", "thug", "shooter"]

	_event_enemies.clear()
	_remove_civilian()
	if event_type == 0:
		_civilian = StreetCivilianScene.instantiate() as Node2D
		_civilian.name = "RobberyVictim"
		add_child(_civilian)
		_civilian.global_position = Vector2(_event_x + 148.0, 578.0)
	for i in range(enemy_types.size()):
		var kind := enemy_types[i]
		var enemy_scene: PackedScene = ThugScene
		if kind == "bruiser":
			enemy_scene = BruiserScene
		elif kind == "shooter":
			enemy_scene = StreetShooterScene
		var enemy := enemy_scene.instantiate() as CharacterBody2D
		enemy.global_position = Vector2(_event_x + (float(i) - float(enemy_types.size() - 1) * 0.5) * 112.0, 580.0)
		enemy.target_player = player
		enemy.defeated.connect(_on_event_enemy_defeated)
		add_child(enemy)
		if kind == "runner":
			var escape_direction := 1 if player.global_position.x <= _event_x else -1
			enemy.global_position = Vector2(_event_x + float(escape_direction) * 92.0, 580.0)
			enemy.call("start_fleeing_from", player, escape_direction)
		_event_enemies.append(enemy)

	event_started.emit(_event_title, _event_x)
	if event_type == 3:
		status_changed.emit("ПОГОНЯ  •  ПЕРЕХВАТИ ГРАБИТЕЛЯ")
	else:
		status_changed.emit("СОБЫТИЕ  •  %s  •  ОСТАНОВИТЬ НАПАДАВШИХ" % _event_title)
	queue_redraw()


func _on_event_enemy_defeated(enemy: CharacterBody2D) -> void:
	if not _event_active or not _event_enemies.has(enemy):
		return
	_event_enemies.erase(enemy)
	if not _event_enemies.is_empty():
		return

	_event_active = false
	_remove_civilian()
	event_completed.emit(_event_title, _event_reward, _event_headline)
	status_changed.emit("РАЙОН СПАСЁН  •  +%d ОЧКОВ" % _event_reward)
	_cooldown = _rng.randf_range(34.0, 48.0)
	_event_title = ""
	queue_redraw()


func _fail_event() -> void:
	_remove_civilian()
	for enemy in _event_enemies:
		if is_instance_valid(enemy):
			enemy.queue_free()
	_event_enemies.clear()
	_event_active = false
	event_failed.emit(_event_title)
	status_changed.emit("СОБЫТИЕ ПРОВАЛЕНО  •  ПРЕСТУПНИКИ СКРЫЛИСЬ")
	_event_title = ""
	_cooldown = _rng.randf_range(28.0, 40.0)
	queue_redraw()


func _clear_offer() -> void:
	_remove_civilian()
	_offer_active = false
	_event_active = false
	_offer_timer = 0.0
	_event_timer = 0.0
	for enemy in _event_enemies:
		if is_instance_valid(enemy):
			enemy.queue_free()
	_event_enemies.clear()
	queue_redraw()


func _remove_civilian() -> void:
	if is_instance_valid(_civilian):
		_civilian.queue_free()
	_civilian = null


func _draw() -> void:
	if not _offer_active and not _event_active:
		return
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.006)
	var marker := Vector2(_event_x, 470.0)
	draw_line(marker + Vector2(0.0, 38.0), marker + Vector2(0.0, 116.0), Color(0.025, 0.035, 0.06), 5.0)
	draw_circle(marker, 25.0 + pulse * 5.0, Color(0.95, 0.18, 0.13, 0.18 + pulse * 0.12))
	draw_circle(marker, 19.0, Color(0.08, 0.10, 0.16, 0.96))
	draw_circle(marker, 19.0, Color(0.98, 0.28, 0.18), false, 3.0)
	draw_string(ThemeDB.fallback_font, marker + Vector2(-5.0, 8.0), "!", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 26, Color.WHITE)
	if _event_active:
		var event_prompt := "ЗАЩИТИ ПРОХОЖЕГО!" if is_instance_valid(_civilian) else ("ОСТАНОВИ ВИБРАЦИОННЫЙ НАЛЁТ!" if _active_event_type == 4 else "ОСТАНОВИ НАПАДАВШИХ!")
		draw_string(ThemeDB.fallback_font, marker + Vector2(-142.0, -42.0), event_prompt, HORIZONTAL_ALIGNMENT_LEFT, 290.0, 17, Color(1.0, 0.88, 0.72))
	if _active_event_type == 4:
		for ring in range(3):
			var radius := 27.0 + float(ring) * 17.0 + fposmod(float(Time.get_ticks_msec()) * 0.02, 17.0)
			draw_arc(marker, radius, 0.0, TAU, 30, Color(0.45, 0.92, 1.0, 0.34 - float(ring) * 0.08), 3.0)
