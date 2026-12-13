extends Node

const DoctorOctopusScene := preload("res://scenes/doc_ock.tscn")


func _ready() -> void:
	var boss: CharacterBody2D = DoctorOctopusScene.instantiate()
	add_child(boss)

	if not boss.is_in_group("enemies"):
		_fail("Doctor Octopus was not registered in the enemies group.")
		return
	if boss.hp != boss.max_hp or boss.max_hp != 640:
		_fail("Doctor Octopus health should start at the new 640 HP value.")
		return
	if not boss.has_method("take_hit") or not boss.has_method("apply_web") or not boss.has_method("is_winding_up"):
		_fail("Boss combat interface is incomplete.")
		return

	if boss.TENTACLE_ROOTS.size() != 4:
		_fail("Doctor Octopus must have exactly four tentacle anchors.")
		return
	var left_count := 0
	var right_count := 0
	for i in range(boss.TENTACLE_ROOTS.size()):
		if boss._tentacle_side(i) < 0:
			left_count += 1
		else:
			right_count += 1
	if left_count != 2 or right_count != 2:
		_fail("Tentacles must stay in a stable two-left / two-right layout.")
		return

	boss._attack_has_blade = false
	var blunt_damage: int = boss._attack_damage(20)
	boss._attack_has_blade = true
	var blade_damage: int = boss._attack_damage(20)
	if blade_damage <= blunt_damage:
		_fail("Blade attacks must deal more damage than blunt tentacle strikes.")
		return

	boss._attack_has_blade = true
	boss.state = boss.State.TELEGRAPH_JAB
	boss._process(0.25)
	if boss._blade_deploy <= 0.0:
		_fail("Blade did not extend during the attack telegraph.")
		return
	boss._attack_has_blade = false
	boss.state = boss.State.RECOVERY
	boss._process(0.25)
	if boss._blade_deploy > 0.01:
		_fail("Blade did not retract during recovery.")
		return

	var initial_hp: int = boss.hp
	boss.take_hit(20, Vector2.ZERO, false)
	if boss.hp >= initial_hp:
		_fail("Boss did not take damage.")
		return

	boss.apply_web(1.0)
	if not boss.is_webbed():
		_fail("Web status did not register.")
		return

	if boss.score_value < 1000:
		_fail("Boss reward score is unexpectedly low.")
		return

	print("DOCTOR OCTOPUS TEST PASSED: 640 HP, bilateral tentacles, blade extend/retract, damage, web status and score.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)