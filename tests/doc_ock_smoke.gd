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

	var hair_color: Color = boss.HAIR_COLOR
	if hair_color.r <= hair_color.b * 1.4 or hair_color.r < 0.2:
		_fail("Doctor Octopus hair color should be warm brown.")
		return
	if boss.CRAWL_BODY_LIFT < 24.0 or boss.TENTACLE_ROOT_LIFT_RATIO <= 0.5:
		_fail("Doctor Octopus should visibly lift his body on the tentacles.")
		return
	var up_angle: float = boss._claw_angle(Vector2.ZERO, Vector2(20.0, -20.0))
	var down_angle: float = boss._claw_angle(Vector2.ZERO, Vector2(20.0, 20.0))
	if is_equal_approx(up_angle, down_angle):
		_fail("Tentacle claw tips should rotate toward different support directions.")
		return

	boss._attack_has_blade = false
	var blunt_damage: int = boss._attack_damage(20)
	boss._attack_has_blade = true
	var blade_damage: int = boss._attack_damage(20)
	if blade_damage <= blunt_damage:
		_fail("Blade attacks must deal more damage than blunt tentacle strikes.")
		return

	boss._attack_has_blade = true
	boss.set("state", 6)
	boss._process(0.25)
	if boss._blade_deploy <= 0.0:
		_fail("Blade did not extend during the attack telegraph.")
		return
	boss._attack_has_blade = false
	boss.set("state", 10)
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

	print("DOCTOR OCTOPUS TEST PASSED: brown hair, raised crawl pose, bilateral tentacles, rotated claws and blade extend/retract.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
