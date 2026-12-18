extends Node

const MainScene := preload("res://scenes/main.tscn")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var main := MainScene.instantiate()
	add_child(main)
	await get_tree().process_frame
	main._start_with_hero("iron_man")
	await get_tree().process_frame
	main._activate_open_world()
	var manager = main.get("_act_nine_campaign_manager")
	if not is_instance_valid(manager) or not manager.has_method("debug_jump_to_episode"):
		_fail("Main must register the modular Act IX campaign manager.")
		return
	if manager.get_episode_count() != 20:
		_fail("Act IX must contain all 20 authored episodes.")
		return
	if not manager.is_headless_testable():
		_fail("Act IX challenge design or episode catalogue is incomplete.")
		return
	for episode_index in range(20):
		if manager.get_episode_title(episode_index).is_empty():
			_fail("Act IX episode %d must have a named, authored story beat." % (episode_index + 1))
			return

	# Exercise the real F10 picker -> Main callback -> Act IX manager route.
	main._open_openworld_debug_panel()
	await get_tree().process_frame
	if not main._debug_story_preview or not is_instance_valid(main._street_story):
		_fail("F10 must open the live developer picker before Act IX selection.")
		return
	main._street_story._debug_stage_picker.select(135)
	main._street_story._on_debug_jump_pressed()
	await get_tree().process_frame
	if bool(main.get("_debug_story_preview")):
		_fail("Selecting Act IX from F10 must close the preview overlay before launching.")
		return
	if not bool(main.get("_act_nine_active")):
		_fail("The real F10 Act IX signal must launch the Mysterio campaign manager.")
		return
	if manager.get_episode_index() != 2:
		_fail("F10 item 136 must launch Mysterio episode 03, not a text-only stage.")
		return

	if not bool(main.get("_act_nine_active")) or str(main.current_hero_id) != "spider_man":
		_fail("Act IX must take campaign control and use the canonical combat Spider-Man model.")
		return
	if manager.get_episode_index() != 2 or manager.get_mode_name() != "DIALOGUE":
		_fail("The selected F10 episode must enter the authored Mysterio story scene.")
		return
	if manager.get_episode_title(2) != "ЧЕЛОВЕК В ОБЛАКЕ":
		_fail("The Mysterio introduction title must be registered.")
		return
	var actor := main.get_node_or_null("MysterioHeroAppearance")
	if actor == null or not actor.has_method("get_animation_probe"):
		_fail("Mysterio must appear as the animated public hero in his introduction.")
		return
	if not bool(manager.get("_developer_preview_mode")):
		_fail("F10-selected Act IX scenes must be save-safe sandboxes.")
		return
	if not manager.exit_debug_preview_to_city():
		_fail("The Act IX sandbox must provide a functional exit to the city.")
		return
	await get_tree().process_frame
	if bool(main.get("_act_nine_active")) or bool(manager.is_active()):
		_fail("Leaving the Act IX F10 sandbox must release campaign control.")
		return
	if not is_instance_valid(main.player) or not main.player.visible or not main.player.is_processing_input():
		_fail("Act IX F10 exit must restore a visible, controllable city Spider-Man.")
		return

	# Verify the special stage remains an open playable environment with a real floor collider.
	if not manager.debug_jump_to_episode(15):
		_fail("F10 must launch the abandoned-theatre chapter.")
		return
	var studio := main.get_node_or_null("MysterioAbandonedStudio")
	if studio == null or not studio.has_method("get_geometry_probe"):
		_fail("The abandoned theatre must use its authored world-space environment.")
		return
	var geometry: Dictionary = studio.call("get_geometry_probe")
	if float(geometry.get("open_stage_width", 0.0)) < 2400.0 or not bool(geometry.get("has_open_play_space", false)):
		_fail("The theatre investigation must take place on a wide open world-space floor.")
		return
	if not manager.exit_debug_preview_to_city():
		_fail("The theatre F10 sandbox must restore the city and camera.")
		return
	await get_tree().process_frame
	if main.street_art.visible != true or main._act_nine_world_active:
		_fail("The theatre sandbox must restore StreetArt and the normal city environment.")
		return
	main.queue_free()
	await get_tree().process_frame
	print("MYSTERIO ACT IX CAMPAIGN TEST PASSED: 20 episodes, canonical Spider-Man handoff, Mysterio model, save-safe F10 sandbox, open theatre stage and city/camera restoration.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
