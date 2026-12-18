extends Node

const EnemyTactics := preload("res://scripts/enemy_tactics.gd")
const SpiderManScene := preload("res://scenes/spider_man.tscn")
const ThrowablePropScript := preload("res://scripts/throwable_prop.gd")

var player: Node = null


class CombatProbe:
	extends Node2D
	var hp := 100
	var max_hp := 100
	var is_dead := false
	var combat_role := "melee"
	var committed := true
	var total_damage := 0
	var web_duration := 0.0

	func is_committing_attack() -> bool:
		return committed

	func take_hit(amount: int, _knockback: Vector2, _heavy: bool = false) -> void:
		total_damage += amount
		hp = maxi(0, hp - amount)
		is_dead = hp <= 0

	func apply_web(duration: float, _symbiote: bool = false) -> void:
		web_duration = maxf(web_duration, duration)


class DummyEnemy:
	extends Node2D
	var is_dead := false
	var combat_role := "melee"
	var committed := false

	func is_committing_attack() -> bool:
		return committed


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var target := Node2D.new()
	target.global_position = Vector2(500.0, 580.0)
	add_child(target)

	var attacker := DummyEnemy.new()
	attacker.global_position = Vector2(220.0, 580.0)
	attacker.add_to_group("enemies")
	add_child(attacker)
	var ally_one := DummyEnemy.new()
	ally_one.global_position = Vector2(310.0, 580.0)
	ally_one.committed = true
	ally_one.add_to_group("enemies")
	add_child(ally_one)
	var ally_two := DummyEnemy.new()
	ally_two.global_position = Vector2(330.0, 580.0)
	ally_two.committed = true
	ally_two.add_to_group("enemies")
	add_child(ally_two)

	if EnemyTactics.can_start_melee_attack(attacker, target, 2):
		_fail("A third close-range enemy must wait when two allies are already committing attacks.")
		return
	ally_two.committed = false
	if not EnemyTactics.can_start_melee_attack(attacker, target, 2):
		_fail("A melee attack should be released when one of the two attack slots opens.")
		return
	var staging_x: float = EnemyTactics.get_staging_x(attacker, target, 150.0)
	if staging_x <= target.global_position.x:
		_fail("When the left flank is crowded, another enemy must seek the open right flank.")
		return

	var shooter := DummyEnemy.new()
	shooter.combat_role = "ranged"
	shooter.committed = true
	shooter.global_position = Vector2(800.0, 580.0)
	shooter.add_to_group("enemies")
	add_child(shooter)
	if EnemyTactics.can_start_ranged_attack(attacker, target, 1):
		_fail("Only one ranged attacker should begin a coordinated volley at a time.")
		return
	shooter.committed = false
	if not EnemyTactics.can_start_ranged_attack(attacker, target, 1):
		_fail("The ranged volley slot must reopen after the previous telegraph resolves.")
		return

	attacker.remove_from_group("enemies")
	ally_one.remove_from_group("enemies")
	ally_two.remove_from_group("enemies")
	shooter.remove_from_group("enemies")
	attacker.queue_free()
	ally_one.queue_free()
	ally_two.queue_free()
	shooter.queue_free()

	var spider := SpiderManScene.instantiate() as CharacterBody2D
	add_child(spider)
	spider._perform_attack()
	if int(spider.get("_air_combo_step")) != 1:
		_fail("The first airborne hit must start the aerial chain.")
		return
	spider._perform_attack()
	if int(spider.get("_air_combo_step")) != 2:
		_fail("The second airborne hit must continue the aerial chain.")
		return
	spider._perform_attack()
	if int(spider.get("_air_combo_step")) != 3:
		_fail("The third airborne hit must produce the dedicated aerial finisher.")
		return

	var finisher_target := CombatProbe.new()
	finisher_target.global_position = spider.global_position + Vector2(72.0, -8.0)
	finisher_target.add_to_group("enemies")
	add_child(finisher_target)
	finisher_target.set_meta("combat_staggered", true)
	finisher_target.set_meta("combat_stagger_until", Time.get_ticks_msec() + 1800)
	if not spider.call("_try_combat_finisher") or finisher_target.total_damage <= 0:
		_fail("A nearby staggered enemy must be vulnerable to a contextual J finisher.")
		return

	spider.set("_counter_buff", true)
	var counter_damage_before := finisher_target.total_damage
	spider.call("_perform_web_action")
	if bool(spider.get("_counter_buff")) or finisher_target.total_damage <= counter_damage_before or finisher_target.web_duration <= 0.0:
		_fail("A successful Perfect Dodge must allow a web-counter branch that pulls and snares the attacker.")
		return

	var prop_target := CombatProbe.new()
	prop_target.global_position = Vector2(980.0, 580.0)
	prop_target.add_to_group("enemies")
	add_child(prop_target)
	player = spider
	var prop := ThrowablePropScript.new()
	prop.setup(Vector2(980.0, 540.0), "crate", self)
	add_child(prop)
	var style_hits_before := int(spider.get("_hit_combo_count"))
	prop.call("_smash_at", prop_target.global_position + Vector2(0.0, -40.0))
	if prop_target.total_damage <= 0 or int(spider.get("_hit_combo_count")) <= style_hits_before:
		_fail("A successful environmental prop throw must damage nearby enemies and award Combat Style progress.")
		return

	print("COMBAT TACTICS TEST PASSED: coordinated melee, flanking, aerial pursuit, contextual finishers, dodge-to-web counter, environmental throw rewards and aerial combos.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
