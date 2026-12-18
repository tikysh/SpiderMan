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

	var stage := main.get_node_or_null("MysterioAbandonedStudio")
	if stage == null or not stage.has_method("get_stage_probe"):
		_fail("Every Act IX episode must load a dedicated visible world-space stage.")
		return
	var introduction_probe: Dictionary = stage.call("get_stage_probe")
	if int(introduction_probe.get("episode", -1)) != 2 or not bool(introduction_probe.get("has_visible_event", false)):
		_fail("The Mysterio introduction must visibly stage the rescue location.")
		return
	if not bool(introduction_probe.get("has_physical_beam", false)):
		_fail("The first Mysterio rescue must contain a real colliding suspended beam.")
		return
	var beam_probe: Dictionary = introduction_probe.get("beam_probe", {})
	if not bool(beam_probe.get("physical", false)) or int(beam_probe.get("collision_mask", 0)) != 3:
		_fail("The rescue beam must use world and player collision, not a painted prop.")
		return
	var beam_position: Vector2 = introduction_probe.get("beam_global_position", Vector2.ZERO)
	if beam_position.distance_to(stage.global_position + Vector2(1050.0, 390.0)) > 2.0:
		_fail("The physical rescue beam must be placed at the visible scaffold, inside the current stage.")
		return
	manager._begin_challenge()
	if manager.get("_illusion_props").size() != 0:
		_fail("The real rescue beam must be the only target; do not spawn a duplicate floating beam marker.")
		return
	if int(manager.get("_challenge_specs").size()) != 1:
		_fail("The first rescue must still require exactly one physical beam interaction.")
		return
	main.player.global_position = Vector2(stage.global_position.x + 940.0, stage.global_position.y + 390.0)
	if not bool(stage.call("try_web_physical_piece", main.player)):
		_fail("Spider-Man must be able to web a real falling beam during the rescue.")
		return
	var webbed_probe: Dictionary = stage.call("get_stage_probe").get("beam_probe", {})
	if not bool(webbed_probe.get("webbed", false)):
		_fail("Webbing the beam must physically freeze its rigid body.")
		return
	# Verify every episode where a real rigid-body prop is the actual
	# objective does not also spawn a duplicate floating illusion target.
	var physical_objectives := [
		{"episode": 2, "label": "КРЕПЛЕНИЕ НАД ТРОТУАРОМ"},
		{"episode": 7, "label": "ОБРУШЕННАЯ БАЛКА"},
		{"episode": 12, "label": "РЕАЛЬНЫЕ ОБЛОМКИ"},
		{"episode": 16, "label": "СКРЫТЫЙ ПОДЪЁМНЫЙ ПРИВОД"},
		{"episode": 18, "label": "ПАДАЮЩАЯ КОНСТРУКЦИЯ"}
	]
	for entry in physical_objectives:
		stage.call("configure_episode", int(entry.get("episode", 0)), main.player, null)
		await get_tree().process_frame
		if not bool(manager.call("_is_backed_by_physical_stage_piece", {"label": str(entry.get("label", ""))})):
			_fail("Episode %d must use its real rigid-body stage prop as the interaction target." % (int(entry.get("episode", 0)) + 1))
			return

	# Reconfigure the same staged world for every authored episode. This tests
	# all 20 real set builders without repeatedly rebuilding the entire Main
	# scene / save slot for each sample.
	var stage_actor := main.get_node_or_null("MysterioHeroAppearance") as Node2D
	for episode_index in range(20):
		var has_mysterio := episode_index in [2, 3, 4, 5, 7, 11, 12, 14, 17, 18, 19]
		if is_instance_valid(stage_actor):
			stage_actor.visible = has_mysterio
		stage.call("configure_episode", episode_index, main.player, stage_actor if has_mysterio else null)
		await get_tree().process_frame
		var probe: Dictionary = stage.call("get_stage_probe")
		if int(probe.get("episode", -1)) != episode_index or not bool(probe.get("has_stage_label", false)):
			_fail("Episode %d must show its correct physical location label." % (episode_index + 1))
			return
		if not bool(probe.get("has_visible_event", false)):
			_fail("Episode %d must contain a visible story event." % (episode_index + 1))
			return
		if not bool(probe.get("event_focus_in_view", false)):
			_fail("Episode %d must frame its main story event inside the gameplay camera." % (episode_index + 1))
			return
		if not bool(probe.get("caption_in_view", false)):
			_fail("Episode %d must keep its location caption inside the gameplay viewport." % (episode_index + 1))
			return
		var camera_view: Rect2 = probe.get("camera_view_rect", Rect2())
		var challenge_specs: Array[Dictionary] = manager.call("_challenge_specs_for_episode", episode_index)
		for target_index in range(challenge_specs.size()):
			var target_spec: Dictionary = challenge_specs[target_index]
			if bool(manager.call("_is_backed_by_physical_stage_piece", target_spec)):
				continue
			var target_label := str(target_spec.get("label", ""))
			var target_position: Vector2 = stage.call("get_illusion_target_position", episode_index, target_label, target_index)
			if not camera_view.has_point(target_position):
				_fail("Episode %d must place interactive target '%s' inside the gameplay camera." % [episode_index + 1, target_label])
				return
		if episode_index == 2:
			var camera_view: Rect2 = probe.get("camera_view_rect", Rect2())
			var beam_position: Vector2 = probe.get("beam_global_position", Vector2.ZERO)
			if not camera_view.has_point(beam_position):
				_fail("The first Mysterio rescue beam must be visible when the scene begins.")
				return
			if is_instance_valid(stage_actor) and not camera_view.has_point(stage_actor.global_position):
				_fail("Mysterio's entrance must begin inside the camera, alongside the rescue set-piece.")
				return
		if episode_index in [1, 2, 3, 4, 5, 7, 12, 18, 19] and int(probe.get("crowd_count", 0)) < 3:
			_fail("Episode %d must visibly populate the scene with animated civilians." % (episode_index + 1))
			return
		if episode_index in [8, 13] and bool(probe.get("mysterio_visible", false)):
			_fail("Mysterio must not appear physically in remote CCTV investigations; his offer to help is by message.")
			return
		if episode_index in [2, 3, 17] and not bool(probe.get("mysterio_arriving", false)):
			_fail("Mysterio must physically enter the scene instead of appearing only in dialogue.")
			return
		if episode_index in [3, 9, 11, 14, 17] and not bool(probe.get("has_bugle_set", false)):
			_fail("Daily Bugle episode %d must visibly build the newsroom / live studio." % (episode_index + 1))
			return
		if episode_index in [10, 15, 16] and not bool(probe.get("has_theatre_set", false)):
			_fail("The technical investigation episode %d must visibly load the theatre." % (episode_index + 1))
			return
		if episode_index == 1 and not bool(probe.get("has_hologram_building", false)):
			_fail("The panic episode must show the projected collapsing building.")
			return
		if episode_index in [2, 7, 12, 16, 18] and not bool(probe.get("has_physical_beam", false)):
			_fail("Episode %d must stage a real physical obstacle." % (episode_index + 1))
			return

	# The same stage builder is also checked for the theatre geometry.
	stage.call("configure_episode", 15, main.player, null)
	await get_tree().process_frame
	var geometry: Dictionary = stage.call("get_geometry_probe")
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
	print("MYSTERIO ACT IX VISUAL CAMPAIGN TEST PASSED: 20 world-space episode sets, Bugle newsroom, holographic building, physical rescue beams, NPC crowd, theatre stage and city restoration.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
