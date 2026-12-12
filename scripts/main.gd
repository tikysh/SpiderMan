extends Node2D

const SpiderManScene := preload("res://scenes/spider_man.tscn")
const IronManScene := preload("res://scenes/iron_man.tscn")
const ThugScene := preload("res://scenes/thug.tscn")
const BruiserScene := preload("res://scenes/bruiser.tscn")
const StreetShooterScene := preload("res://scenes/street_shooter.tscn")
const ComicPopupScript := preload("res://scripts/comic_popup.gd")
const PizzaPickupScript := preload("res://scripts/pizza_pickup.gd")
const ThrowablePropScript := preload("res://scripts/throwable_prop.gd")

@onready var camera: Camera2D = $Camera2D
@onready var street_art: Node2D = $StreetArt
@onready var hp_fill: ColorRect = $HUD/TopLeft/HPBack/HPFill
@onready var hp_label: Label = $HUD/TopLeft/HPLabel
@onready var hero_label: Label = $HUD/TopLeft/HeroLabel
@onready var hype_fill: ColorRect = $HUD/TopLeft/HypeBack/HypeFill
@onready var hype_label: Label = $HUD/TopLeft/HypeLabel
@onready var score_label: Label = $HUD/TopRight/ScoreLabel
@onready var combo_label: Label = $HUD/TopRight/ComboLabel
@onready var wave_label: Label = $HUD/TopCenter/WaveLabel
@onready var controls_hint: Label = $HUD/ControlsHint
@onready var hero_select_panel: Control = $HUD/HeroSelectPanel
@onready var game_over_panel: Control = $HUD/GameOverPanel
@onready var btn_spider: Button = $HUD/HeroSelectPanel/CardBox/SpiderCard/PickSpiderBtn
@onready var btn_iron: Button = $HUD/HeroSelectPanel/CardBox/IronCard/PickIronBtn

var player: CharacterBody2D = null
var current_hero_id: String = "spider_man"
var score: int = 0
var wave: int = 1

var _game_started: bool = false
var _alive_enemies: int = 0
var _shake_amount: float = 0.0
var _hit_stop_until_ms: int = 0


func _ready() -> void:
	game_over_panel.visible = false
	hero_select_panel.visible = true
	btn_spider.pressed.connect(_on_pick_spider)
	btn_iron.pressed.connect(_on_pick_iron)
	camera.global_position = Vector2(540.0, 440.0)
	street_art.set("camera_ref", camera)
	_spawn_street_props()


func _on_pick_spider() -> void:
	_start_with_hero("spider_man")


func _on_pick_iron() -> void:
	_start_with_hero("iron_man")


func _start_with_hero(hero_id: String) -> void:
	if _game_started:
		return
	_game_started = true
	hero_select_panel.visible = false
	_spawn_hero(hero_id, Vector2(400.0, 580.0), 1.0, 0)
	_spawn_wave(wave)


func _spawn_hero(hero_id: String, pos: Vector2, hp_ratio: float, start_hype: int) -> void:
	if is_instance_valid(player):
		player.queue_free()
	current_hero_id = hero_id
	var scene: PackedScene = SpiderManScene if hero_id == "spider_man" else IronManScene
	player = scene.instantiate()
	player.global_position = pos
	player.main_scene = self
	player.stats_changed.connect(_on_player_stats_changed)
	player.died.connect(_on_player_died)
	add_child(player)
	player.set_initial_state(hp_ratio, start_hype)
	_update_hero_ui()


func _update_hero_ui() -> void:
	if current_hero_id == "spider_man":
		hero_label.text = "SPIDER-MAN  [Tab: Сменить]"
		controls_hint.text = "A/D: Бег | W/Space: Прыжок x2 | J/ЛКМ: Комбо | K/ПКМ: Паутина | Shift: Рывок/Чутьё | E: Бросок/Тяга | F: УЛЬТА"
	else:
		hero_label.text = "IRON MAN  [Tab: Сменить]"
		controls_hint.text = "A/D: Бег | W/Space (удерж.): Полёт | J/ЛКМ: Комбо | K/ПКМ: Репульсор | Shift: Таран | E: Бросок/Ракета | F: UNIBEAM"


func _process(delta: float) -> void:
	if Engine.time_scale < 1.0 and Time.get_ticks_msec() >= _hit_stop_until_ms:
		Engine.time_scale = 1.0

	if not _game_started:
		if Input.is_action_just_pressed("select_1"):
			_start_with_hero("spider_man")
		elif Input.is_action_just_pressed("select_2"):
			_start_with_hero("iron_man")
		return

	if is_instance_valid(player):
		var target_cam := Vector2(player.global_position.x, clampf(player.global_position.y - 110.0, 260.0, 470.0))
		camera.global_position = camera.global_position.lerp(target_cam, clampf(8.0 * delta, 0.0, 1.0))

	if _shake_amount > 0.0:
		_shake_amount = maxf(0.0, _shake_amount - 38.0 * delta)
		camera.offset = Vector2(randf_range(-_shake_amount, _shake_amount), randf_range(-_shake_amount, _shake_amount))
	else:
		camera.offset = Vector2.ZERO

	if Input.is_action_just_pressed("switch_hero") and is_instance_valid(player) and not player.is_dead:
		var next_hero := "iron_man" if current_hero_id == "spider_man" else "spider_man"
		var ratio := float(player.hp) / float(player.max_hp)
		var cur_hype: int = player.hype
		var cur_pos := player.global_position
		_spawn_hero(next_hero, cur_pos, ratio, cur_hype)
		var pop := ComicPopupScript.new()
		pop.setup(cur_pos + Vector2(0, -110), "HERO SWAP!", Color(0.4, 0.95, 1.0), false, 0.75)
		add_child(pop)

	if Input.is_action_just_pressed("restart_game"):
		Engine.time_scale = 1.0
		get_tree().reload_current_scene()


func add_shake(amount: float) -> void:
	_shake_amount = maxf(_shake_amount, amount)


func trigger_hit_stop(duration_sec: float) -> void:
	var target := Time.get_ticks_msec() + int(duration_sec * 1000.0)
	if target > _hit_stop_until_ms:
		_hit_stop_until_ms = target
	Engine.time_scale = 0.06


func _spawn_street_props() -> void:
	var existing := get_tree().get_nodes_in_group("props").size()
	if existing >= 2:
		return
	var spots := [
		{"x": 640.0, "kind": "trash_can"},
		{"x": 1160.0, "kind": "crate"},
		{"x": 1720.0, "kind": "hydrant"},
	]
	for spot in spots:
		var prop := ThrowablePropScript.new()
		prop.setup(Vector2(spot["x"], 580.0), spot["kind"], self)
		add_child(prop)


func _spawn_wave(wave_num: int) -> void:
	wave_label.text = "ВОЛНА %d" % wave_num
	var types: Array[String] = []
	if wave_num == 1:
		types = ["thug", "thug", "thug"]
	elif wave_num == 2:
		types = ["thug", "thug", "thug", "shooter"]
	elif wave_num == 3:
		types = ["thug", "thug", "bruiser", "shooter"]
	else:
		var total := mini(4 + wave_num, 8)
		for i in range(total):
			if i % 4 == 2:
				types.append("bruiser")
			elif i % 3 == 1:
				types.append("shooter")
			else:
				types.append("thug")

	_alive_enemies = types.size()
	for i in range(types.size()):
		var kind := types[i]
		var scene: PackedScene = ThugScene
		if kind == "bruiser":
			scene = BruiserScene
		elif kind == "shooter":
			scene = StreetShooterScene
		var enemy: CharacterBody2D = scene.instantiate()
		var side := 1 if i % 2 == 0 else -1
		var base_x := player.global_position.x if is_instance_valid(player) else 400.0
		var spawn_x := clampf(base_x + side * (280.0 + float(i) * 120.0), 140.0, 2060.0)
		enemy.global_position = Vector2(spawn_x, 580.0)
		enemy.target_player = player
		enemy.defeated.connect(_on_enemy_defeated)
		add_child(enemy)


func _on_enemy_defeated(enemy: CharacterBody2D) -> void:
	score += int(enemy.score_value)
	score_label.text = "ОЧКИ: %d" % score
	_alive_enemies -= 1

	if randf() < 0.45:
		var pizza := PizzaPickupScript.new()
		pizza.global_position = Vector2(enemy.global_position.x, 580.0)
		add_child(pizza)

	if _alive_enemies <= 0:
		wave += 1
		var p_pos := player.global_position if is_instance_valid(player) else Vector2(500, 580)
		var popup := ComicPopupScript.new()
		popup.setup(p_pos + Vector2(0, -135), "WAVE CLEAR!", Color(0.3, 1.0, 0.45), false, 1.1)
		add_child(popup)
		await get_tree().create_timer(1.25).timeout
		if is_instance_valid(self) and is_instance_valid(player) and not player.is_dead:
			_spawn_street_props()
			_spawn_wave(wave)


func _on_player_stats_changed(hp: int, max_hp_val: int, combo: int, hype_val: int, max_hype_val: int) -> void:
	hp_fill.scale.x = clampf(float(hp) / float(max_hp_val), 0.0, 1.0)
	hp_label.text = "HP: %d / %d" % [hp, max_hp_val]

	var hype_ratio := clampf(float(hype_val) / float(max_hype_val), 0.0, 1.0)
	hype_fill.scale.x = hype_ratio
	if hype_val >= max_hype_val:
		hype_fill.color = Color(0.35, 0.98, 1.0, 1.0)
		hype_label.text = "УЛЬТА ГОТОВА! [F / U]"
	else:
		hype_fill.color = Color(1.0, 0.82, 0.14, 1.0)
		hype_label.text = "ХАЙП: %d%%" % hype_val

	if combo >= 2:
		combo_label.text = "COMBO x%d!" % combo
		combo_label.visible = true
	else:
		combo_label.visible = false


func _on_player_died() -> void:
	game_over_panel.visible = true
