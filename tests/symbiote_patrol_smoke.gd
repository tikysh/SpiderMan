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
	main._boss_completed = true
	main.street_art.visible = false
	main.get_node("TaxiPlatform").visible = false
	main.player.visible = false
	main.player.set_process(false)
	main.player.set_physics_process(false)
	main.player.set_process_input(false)
	main._on_symbiote_patrol_started()
	await get_tree().process_frame

	if not is_instance_valid(main.player) or not main.player.visible:
		_fail("Symbiote patrol should restore the playable Spider-Man.")
		return
	if not main.player.is_processing() or not main.player.is_physics_processing():
		_fail("Player input and physics must be re-enabled after the story.")
		return
	if not main.player.symbiote_suit:
		_fail("Patrol handoff should equip the black symbiote suit.")
		return
	if main.wave != 4 or main._alive_enemies != 8:
		_fail("Patrol handoff should start the first post-boss street wave.")
		return
	if not main.street_art.visible or not main.get_node("TaxiPlatform").visible:
		_fail("Street arena and obstacles should return after the cinematic.")
		return

	print("SYMBIOTE PATROL TEST PASSED: gameplay control restored, black suit equipped and street wave spawned.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
