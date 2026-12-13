extends Node

const MainScene := preload("res://scenes/main.tscn")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var main := MainScene.instantiate()
	add_child(main)
	await get_tree().process_frame

	main._start_with_hero("spider_man")
	await get_tree().process_frame

	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy):
			enemy.queue_free()
	await get_tree().process_frame

	main._alive_enemies = 0
	main._start_boss_encounter()
	await get_tree().process_frame

	if not main._boss_active:
		_fail("Boss encounter did not become active.")
		return
	if not is_instance_valid(main._boss):
		_fail("Doctor Octopus instance was not created.")
		return
	if main._boss.target_player != main.player:
		_fail("Doctor Octopus was not assigned the current hero.")
		return
	if main.wave_label.text != "БОСС 1: ДОКТОР ОСЬМИНОГ":
		_fail("Boss name did not appear in the wave HUD.")
		return
	if main._boss_bar_fill == null:
		_fail("Boss health bar was not created.")
		return

	print("BOSS FLOW TEST PASSED: main scene starts the Oscorp encounter and connects the active hero + HUD.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
