extends Node

const ScorpionScene := preload("res://scenes/scorpion_boss.tscn")
const SpiderManScene := preload("res://scenes/spider_man.tscn")
const ScorpionProjectileScript := preload("res://scripts/scorpion_projectile.gd")


func _ready() -> void:
	var player := SpiderManScene.instantiate() as CharacterBody2D
	player.global_position = Vector2(260.0, 580.0)
	add_child(player)

	var boss := ScorpionScene.instantiate() as CharacterBody2D
	boss.global_position = Vector2(520.0, 580.0)
	boss.target_player = player
	add_child(boss)
	if not boss.is_in_group("enemies"):
		_fail("Scorpion must be registered as a real world enemy.")
		return
	if boss.hp != 1200 or boss.max_hp != 1200:
		_fail("The final hunt must use the increased three-phase health pool.")
		return
	if boss.get_tail_segment_count() != 9:
		_fail("Scorpion's tail must remain a segmented articulated appendage.")
		return
	for method_name in ["take_hit", "apply_web", "is_webbed", "is_winding_up"]:
		if not boss.has_method(method_name):
			_fail("Scorpion is missing the player combat interface: %s." % method_name)
			return

	var phase_events: Array[int] = []
	boss.phase_changed.connect(func(value: int): phase_events.append(value))
	var health_events: Array[int] = []
	boss.health_changed.connect(func(value: int, _maximum: int): health_events.append(value))

	boss.take_hit(650, Vector2.ZERO, true)
	if boss.get_phase() != 2 or phase_events != [2]:
		_fail("Scorpion must enter phase two after crossing the first health threshold.")
		return
	boss.apply_web(1.45)
	if not boss.is_webbed() or boss._tail_disabled_timer <= 0.0:
		_fail("A sustained web hit must disable the articulated tail and expose the boss.")
		return
	boss.take_hit(245, Vector2.ZERO, true)
	if boss.get_phase() != 3 or phase_events != [2, 3]:
		_fail("Scorpion must enter the faster third phase after the second health threshold.")
		return
	if health_events.size() < 3 or boss.hp <= 0:
		_fail("Boss health changes must reach the HUD and Scorpion must survive the phase transition.")
		return

	# Phase three must rotate through the full action kit, not repeat only the old
	# sweep/stab pair. The telegraph states are also what Spider-Sense reads.
	var seen_attacks: Array[int] = []
	boss.phase = 3
	boss._attack_index = 0
	for attack_index in range(9):
		boss._begin_next_attack()
		if not seen_attacks.has(int(boss.state)):
			seen_attacks.append(int(boss.state))
	if not seen_attacks.has(boss.State.TELEGRAPH_DASH):
		_fail("Phase three must include the fast cross-arena dash.")
		return
	if not seen_attacks.has(boss.State.TELEGRAPH_COMBO):
		_fail("Phase three must include the multi-hit articulated tail combo.")
		return
	if not seen_attacks.has(boss.State.TELEGRAPH_BARRAGE):
		_fail("Phase three must include the stinger projectile barrage.")
		return
	if not boss.is_winding_up():
		_fail("Special attacks must advertise their telegraph to Spider-Sense.")
		return

	boss.state = boss.State.TELEGRAPH_BARRAGE
	boss._barrage_shots_remaining = 4
	boss.apply_web(1.1)
	if boss.state != boss.State.STAGGER or boss._barrage_shots_remaining != 0:
		_fail("A well-timed web must interrupt and cancel the stinger barrage.")
		return
	var projectile := ScorpionProjectileScript.new()
	add_child(projectile)
	projectile.setup_shockwave(Vector2(620.0, 573.0), -1, 520.0, player, 18)
	if not projectile.is_in_group("enemy_projectiles"):
		_fail("Scorpion shockwaves must register as hostile projectiles for arena cleanup.")
		return

	var defeated_count := [0]
	boss.defeated.connect(func(_node: CharacterBody2D): defeated_count[0] += 1)
	boss.take_hit(1000, Vector2.ZERO, true)
	if not boss.is_dead or defeated_count[0] != 1:
		_fail("Scorpion must emit one defeat signal when the final phase is completed.")
		return
	print("SCORPION BOSS TEST PASSED: tougher health pool, three phases, dash, tail combo, stinger barrage, ground shockwave, web interrupts and HUD signals.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
