extends Node2D

const ThugScene := preload("res://scenes/thug.tscn")
const ComicPopupScript := preload("res://scripts/comic_popup.gd")
const PizzaPickupScript := preload("res://scripts/pizza_pickup.gd")

@onready var player: CharacterBody2D = $SpiderMan
@onready var camera: Camera2D = $SpiderMan/Camera2D
@onready var hp_fill: ColorRect = $HUD/TopLeft/HPBack/HPFill
@onready var hp_label: Label = $HUD/TopLeft/HPLabel
@onready var score_label: Label = $HUD/TopRight/ScoreLabel
@onready var combo_label: Label = $HUD/TopRight/ComboLabel
@onready var wave_label: Label = $HUD/TopCenter/WaveLabel
@onready var game_over_panel: Control = $HUD/GameOverPanel

var score: int = 0
var wave: int = 1
var _alive_enemies: int = 0
var _shake_amount: float = 0.0
var _hit_stop_until_ms: int = 0


func _ready() -> void:
	player.main_scene = self
	player.stats_changed.connect(_on_player_stats_changed)
	player.died.connect(_on_player_died)
	game_over_panel.visible = false
	_spawn_wave(3)


func _process(delta: float) -> void:
	if Engine.time_scale < 1.0 and Time.get_ticks_msec() >= _hit_stop_until_ms:
		Engine.time_scale = 1.0

	if _shake_amount > 0.0:
		_shake_amount = maxf(0.0, _shake_amount - 36.0 * delta)
		camera.offset = Vector2(randf_range(-_shake_amount, _shake_amount), randf_range(-_shake_amount, _shake_amount))
	else:
		camera.offset = Vector2.ZERO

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


func _spawn_wave(count: int) -> void:
	wave_label.text = "ВОЛНА %d" % wave
	_alive_enemies = count
	for i in range(count):
		var thug: CharacterBody2D = ThugScene.instantiate()
		var side := 1 if i % 2 == 0 else -1
		var spawn_x := clampf(player.global_position.x + side * (260.0 + float(i) * 140.0), 140.0, 2060.0)
		thug.global_position = Vector2(spawn_x, 580.0)
		thug.target_player = player
		thug.defeated.connect(_on_thug_defeated)
		add_child(thug)


func _on_thug_defeated(thug: CharacterBody2D) -> void:
	score += 100
	score_label.text = "ОЧКИ: %d" % score
	_alive_enemies -= 1

	if randf() < 0.45:
		var pizza := PizzaPickupScript.new()
		pizza.global_position = thug.global_position
		add_child(pizza)

	if _alive_enemies <= 0:
		wave += 1
		var popup := ComicPopupScript.new()
		popup.setup(player.global_position + Vector2(0, -135), "WAVE CLEAR!", Color(0.3, 1.0, 0.45), false, 1.1)
		add_child(popup)
		await get_tree().create_timer(1.25).timeout
		if is_instance_valid(self) and not player.is_dead:
			_spawn_wave(min(3 + wave, 7))


func _on_player_stats_changed(hp: int, max_hp: int, combo: int) -> void:
	var ratio := float(hp) / float(max_hp)
	hp_fill.scale.x = clampf(ratio, 0.0, 1.0)
	hp_label.text = "HP: %d / %d" % [hp, max_hp]
	if combo >= 2:
		combo_label.text = "COMBO x%d!" % combo
		combo_label.visible = true
	else:
		combo_label.visible = false


func _on_player_died() -> void:
	game_over_panel.visible = true
