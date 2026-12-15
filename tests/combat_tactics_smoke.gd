extends Node

const EnemyTactics := preload("res://scripts/enemy_tactics.gd")
const SpiderManScene := preload("res://scenes/spider_man.tscn")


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

	print("COMBAT TACTICS TEST PASSED: two-slot melee coordination, open-side flanking, staggered ranged volley and three-step aerial combo.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
