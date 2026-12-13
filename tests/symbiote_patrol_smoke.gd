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
	if not main._open_world_active:
		_fail("Patrol handoff should unlock the open city instead of spawning wave 4.")
		return
	if main._alive_enemies != 0:
		_fail("Patrol handoff must not spawn the post-boss wave anymore.")
		return
	if not main.street_art.visible or not main.get_node("TaxiPlatform").visible:
		_fail("Street arena and obstacles should return after the cinematic.")
		return

	main._activate_open_world()
	var f10 := InputEventKey.new()
	f10.keycode = KEY_F10
	f10.pressed = true
	main._input(f10)
	await get_tree().process_frame
	if not main._debug_story_preview or not is_instance_valid(main._street_story):
		_fail("F10 should open the scene picker from the unlocked free city.")
		return
	if not main._street_story._debug_panel.visible:
		_fail("The open-world F10 preview should show the story scene picker.")
		return
	if main.player.visible or main.player.is_processing() or main.player.is_physics_processing():
		_fail("The player should be frozen and hidden while browsing developer scenes.")
		return
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and not enemy.is_dead and (enemy.is_processing() or enemy.is_physics_processing()):
			_fail("Active street enemies should pause while the scene picker is open.")
			return

	var story: Control = main._street_story
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	story._input(escape)
	await get_tree().process_frame
	if main._debug_story_preview or is_instance_valid(main._street_story):
		_fail("Closing the preview without selecting a scene should restore the city.")
		return
	if not main.player.visible or not main.player.is_processing() or not main.player.is_physics_processing():
		_fail("Closing the preview should restore Spider-Man controls.")
		return
	if not main._open_world_active or main.wave != 6:
		_fail("The free city and its current progression should survive a developer preview.")
		return
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and not enemy.is_dead and (not enemy.is_processing() or not enemy.is_physics_processing()):
			_fail("Active street enemies should resume after closing the preview.")
			return

	print("SYMBIOTE PATROL TEST PASSED: playable handoff, black suit, open city unlock, F10 free-city preview pause and full restore.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
