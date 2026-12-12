extends Node

const DoctorOctopusScene := preload("res://scenes/doc_ock.tscn")


func _ready() -> void:
	var boss: CharacterBody2D = DoctorOctopusScene.instantiate()
	add_child(boss)

	if not boss.is_in_group("enemies"):
		_fail("Doctor Octopus was not registered in the enemies group.")
		return
	if boss.hp != boss.max_hp or boss.max_hp <= 0:
		_fail("Boss health values are invalid.")
		return
	if not boss.has_method("take_hit") or not boss.has_method("apply_web") or not boss.has_method("is_winding_up"):
		_fail("Boss combat interface is incomplete.")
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

	print("DOCTOR OCTOPUS TEST PASSED: boss scene, enemy interface, damage, web status and score.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
