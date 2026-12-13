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

	main._activate_open_world()
	if not is_instance_valid(main._city_events):
		_fail("The free city should create its standalone random-event director.")
		return
	var manager: Node2D = main._city_events
	manager.set_enabled(true)
	manager._event_x = main.player.global_position.x
	manager._start_encounter(0)
	if not manager._event_active or manager._event_enemies.size() < 3:
		_fail("Approaching a city-event marker should spawn a distinct street encounter.")
		return
	if not is_instance_valid(manager._civilian) or manager._civilian.name != "RobberyVictim" or not manager._civilian.has_method("is_robbery_victim"):
		_fail("A robbery should spawn a reusable comic-book civilian model.")
		return
	if not manager._civilian.has_method("get_visual_style_id") or manager._civilian.get_visual_style_id() != "comic_chaos_cel_shaded_v2":
		_fail("The robbery victim must use the revised cel-shaded street-character model.")
		return
	if manager._civilian.z_index != 25 or not manager._civilian.has_method("_draw"):
		_fail("The redesigned civilian must remain a visible, outlined 2D character above the street art.")
		return

	var spawned: Array = manager._event_enemies.duplicate()
	for enemy in spawned:
		if is_instance_valid(enemy):
			enemy.take_hit(9999, Vector2.ZERO, true)
	if manager._event_active:
		_fail("Defeating the event enemies should complete the encounter.")
		return
	if manager._civilian != null:
		_fail("The rescued civilian should leave the encounter after it is completed.")
		return
	if main.city_reputation != 1 or main.score < 300:
		_fail("A completed city event should reward score and increase city reputation.")
		return

	manager._event_x = main.player.global_position.x
	manager._start_encounter(3)
	var fleeing_thug: CharacterBody2D = null
	for enemy in manager._event_enemies:
		if bool(enemy.get("is_fleeing")):
			fleeing_thug = enemy
			break
	if not is_instance_valid(fleeing_thug):
		_fail("The chase event should create a fleeing suspect.")
		return
	fleeing_thug.call("_flee_logic", 0.25)
	if absf(fleeing_thug.velocity.x) < 200.0:
		_fail("The chase suspect should actively run away from Spider-Man.")
		return
	var chase_enemies: Array = manager._event_enemies.duplicate()
	for enemy in chase_enemies:
		if is_instance_valid(enemy):
			enemy.take_hit(9999, Vector2.ZERO, true)
	if manager._event_active or main.city_reputation != 2:
		_fail("Capturing the fleeing suspect should finish the chase and reward another reputation point.")
		return

	print("RANDOM CITY EVENTS TEST PASSED: crime calls, chase AI, encounter completion, score and city reputation.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
