extends Node

const MainScene := preload("res://scenes/main.tscn")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var main = MainScene.instantiate()
	add_child(main)
	await get_tree().process_frame
	main._start_with_hero("spider_man")
	await get_tree().process_frame
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy):
			enemy.queue_free()
	await get_tree().process_frame

	main._activate_open_world()
	main._act_two_progress = 4
	main._act_three_started = true
	main._act_three_campaign_complete = false
	main._act_three_events_completed = 0
	main._city_events.set_enabled(false)

	main._on_city_event_completed("TEST: FIRST CITY RESPONSE", 350, "TEST HEADLINE")
	if main._pending_city_story_part != "trail" or not is_equal_approx(main._pending_city_story_timer, 5.0):
		_fail("The first city event should queue the Act III investigation for five seconds later.")
		return
	if is_instance_valid(main._street_story) or not main.player.visible or not main.player.is_physics_processing():
		_fail("Peter must stay visible and physically controllable during the five-second city lead-in.")
		return
	main._process(4.9)
	if is_instance_valid(main._street_story) or main._pending_city_story_timer <= 0.0:
		_fail("The Act III investigation must not start before the five-second delay.")
		return
	main._process(0.2)
	var story = main._street_story
	if not is_instance_valid(story) or story._stage != story.Stage.ACT_THREE_TRAIL:
		_fail("The Act III investigation should begin after the full five-second delay.")
		return
	if main.player.visible or main.player.is_processing():
		_fail("Peter should be safely hidden and frozen while the investigation cinematic is active.")
		return

	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_THREE_CHASE or story._dialogue_active:
		_fail("The investigation should hand over to the interactive rooftop pursuit.")
		return

	_press_chase_action(story, "jump")
	if story._chase_step != 1:
		_fail("The first rooftop gap should accept jump input.")
		return
	_press_chase_action(story, "web_shot")
	if story._chase_step != 2:
		_fail("The crane crossing should accept the web-shot input.")
		return
	_press_chase_action(story, "web_zip")
	if story._stage != story.Stage.ACT_THREE_TRAIL_END or not story._dialogue_active:
		_fail("The third chase action should lead into the port trail reveal.")
		return

	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_THREE_SEGMENT_DONE or not story._return_city_button.visible:
		_fail("The rooftop chase should expose a visible return-to-city control.")
		return
	story._return_city_button.emit_signal("pressed")
	await get_tree().process_frame
	if main._act_three_segment_active or not main.player.visible or not main.player.is_processing():
		_fail("Finishing the chase chapter should reliably restore Peter and city control.")
		return
	if not main._city_events._enabled:
		_fail("City events should resume after the rooftop pursuit.")
		return

	main._city_events.set_enabled(false)
	main._on_city_event_completed("TEST: SECOND CITY RESPONSE", 500, "TEST HEADLINE")
	if main._pending_city_story_part != "harbor_intro" or is_instance_valid(main._street_story):
		_fail("The second city event should queue the Red Hook harbor intro for five seconds later.")
		return
	main._process(4.9)
	if is_instance_valid(main._street_story) or main._pending_city_story_timer <= 0.0:
		_fail("The harbor intro must not start before the five-second delay.")
		return
	main._process(0.2)
	story = main._street_story
	if not is_instance_valid(story) or story._stage != story.Stage.ACT_THREE_HARBOR_INTRO:
		_fail("The Red Hook harbor encounter should begin after the five-second delay.")
		return
	_advance_dialogue(story)
	await get_tree().process_frame # Apply deferred city-platform collision changes before inspecting the arena.
	if main._act_three_segment_active or not main._venom_boss_active or not is_instance_valid(main._venom_boss):
		_fail("The harbor intro should hand off to a live, playable Venom boss encounter.")
		return
	var port_background = main._venom_harbor_backdrop
	if not is_instance_valid(port_background) or not is_equal_approx(port_background.global_position.x, main._venom_arena_origin_x):
		_fail("The Red Hook arena must be anchored at a fixed world-space origin.")
		return
	if port_background.ARENA_SIZE != Vector2(2400.0, 720.0):
		_fail("The Venom fight must use a broad 2400-unit open arena like the Doctor Octopus encounter.")
		return
	if main.street_art.visible or main.get_node("PizzaSign").visible or main.get_node("TaxiPlatform").visible or main.get_node("DumpsterPlatform").visible:
		_fail("Manhattan street art, signs and city platforms must be hidden during the Red Hook fight.")
		return
	if not main.get_node("TaxiPlatform/TaxiShape").disabled or not main.get_node("DumpsterPlatform/DumpsterShape").disabled:
		_fail("City platform collision must be disabled while the dedicated harbor arena is active.")
		return
	if port_background.get_node_or_null("LeftArenaBoundary") == null or port_background.get_node_or_null("RightArenaBoundary") == null:
		_fail("The open harbor arena must have physical left and right boundaries.")
		return
	var saved_camera_position: Vector2 = main.camera.global_position
	var saved_backdrop_position: Vector2 = port_background.global_position
	main.camera.global_position += Vector2(360.0, 0.0)
	port_background._process(0.016)
	if port_background.global_position != saved_backdrop_position:
		_fail("The large Red Hook battlefield must stay fixed when the camera moves.")
		return
	main.camera.global_position = saved_camera_position
	if not is_equal_approx(main._venom_boss._arena_left_x, main._venom_arena_origin_x + 120.0) or not is_equal_approx(main._venom_boss._arena_right_x, main._venom_arena_origin_x + 2280.0):
		_fail("Venom must stay inside the same open battlefield as Spider-Man.")
		return
	var target_camera_x: float = (main.player.global_position.x + main._venom_boss.global_position.x) * 0.5
	main._process(0.8)
	if absf(main.camera.global_position.x - target_camera_x) > 20.0:
		_fail("The battle camera should keep both fighters in frame, like the Doctor Octopus arena.")
		return
	if not is_instance_valid(main._venom_boss_hud) or main._venom_boss_bar_fill == null:
		_fail("The Venom fight should display its own boss health bar.")
		return
	if main._venom_boss_bar_fill.position != Vector2(4.0, 4.0):
		_fail("The boss health fill should remain inside the framed bar panel.")
		return
	if main._venom_boss.target_player != main.player:
		_fail("Venom should actively target the currently playable Spider-Man.")
		return

	var boss = main._venom_boss
	var initial_hp: int = boss.hp
	boss.take_hit(100, Vector2.ZERO, false)
	if boss.hp >= initial_hp:
		_fail("Venom should take reduced but non-zero damage outside an opening.")
		return
	boss.apply_web(1.7)
	var webbed_hp: int = boss.hp
	boss.take_hit(100, Vector2.ZERO, false)
	if boss.hp >= webbed_hp - 100:
		_fail("Webbing should expose Venom to increased damage.")
		return
	boss.apply_web(1.7)
	boss.take_hit(15, Vector2.ZERO, true)
	if not boss._phase_two:
		_fail("The boss should visibly transition into its rage phase below half health.")
		return
	boss.take_hit(10000, Vector2.ZERO, true)
	if not boss.is_dead or boss.state != boss.State.RETREAT:
		_fail("Defeating Venom should trigger his retreat, not a death ending.")
		return
	boss._process(1.30)
	if main._venom_boss_active or not is_instance_valid(main._street_story):
		_fail("Venom's retreat should safely hand off to the post-fight story segment.")
		return
	story = main._street_story
	if story._stage != story.Stage.ACT_THREE_AFTER_HARBOR:
		_fail("The post-fight dialogue should begin after Venom escapes.")
		return
	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_THREE_SEGMENT_DONE or not story._return_city_button.visible:
		_fail("The final debrief should expose a visible, clickable return-to-city control.")
		return
	story._return_city_button.emit_signal("pressed")
	await get_tree().process_frame
	if main._act_three_segment_active or not main.player.visible or main.player.is_dead:
		_fail("The final debrief should return a live, controllable Peter to the city.")
		return
	if not main._act_three_campaign_complete or not main._city_events._enabled:
		_fail("Completing this Act III chapter should leave free-city events available.")
		return

	# The F10 boss gate is a sandbox and must not mutate the real Act III campaign.
	var saved_act_three_complete: bool = bool(main._act_three_campaign_complete)
	var saved_act_three_events: int = int(main._act_three_events_completed)
	main._open_openworld_debug_panel()
	if not main._debug_story_preview:
		_fail("F10 must open from a free city after the real campaign chapter.")
		return
	main._on_debug_preview_boss_requested()
	if not main._debug_boss_preview or not main._venom_boss_active or not is_instance_valid(main._venom_boss):
		_fail("The F10 boss gate must launch an isolated Venom combat preview.")
		return
	main._venom_boss.take_hit(10000, Vector2.ZERO, true)
	main._venom_boss._process(1.30)
	if main._debug_boss_preview or main._venom_boss_active or main._act_three_segment_active:
		_fail("Defeating the F10 preview boss must return to the city instead of opening the campaign debrief.")
		return
	if main._act_three_campaign_complete != saved_act_three_complete or main._act_three_events_completed != saved_act_three_events:
		_fail("The F10 boss preview must not change Act III campaign progression.")
		return
	if not main.player.visible or not main.player.is_processing_input() or not main.street_art.visible or not main._city_events._enabled:
		_fail("The F10 Venom sandbox must restore the playable city, original background and city events.")
		return
	if not main.get_node("TaxiPlatform").visible or not main.get_node("DumpsterPlatform").visible:
		_fail("The F10 Venom preview must restore the hidden city platforms after the arena closes.")
		return
	for city_prop in main.get_tree().get_nodes_in_group("props"):
		if not city_prop.visible or not city_prop.is_processing():
			_fail("The F10 Venom preview must restore frozen city props after the arena closes.")
			return

	var sound = get_node_or_null("/root/SoundFX")
	var expected_music_themes := [
		"spider_main", "heroic_city", "street_combat", "iron_man",
		"venom_hunt", "venom_battle", "echo", "shocker_story",
		"shocker_battle", "kingpin", "kingpin_battle", "fisk_finale"
	]
	if sound == null or sound._music_streams.size() != expected_music_themes.size():
		_fail("The game should initialize every current, loopable music theme.")
		return
	for theme_name in expected_music_themes:
		var theme = sound._music_streams.get(theme_name)
		if theme == null or not theme is AudioStreamWAV or theme.loop_mode != AudioStreamWAV.LOOP_FORWARD or theme.loop_end <= theme.loop_begin:
			_fail("Each original music theme should be a valid eight-bar WAV loop: " + theme_name)
			return
	for cue in ["venom_roar", "comic_impact", "wind_rush", "metal_crash", "web_snap", "resonance", "pulse_hit"]:
		if not sound._streams.has(cue):
			_fail("A new Act III sound cue is missing: " + cue)
			return
	if sound._current_music != "spider_main":
		_fail("The Spider-Man main theme should return after the Act III debrief.")
		return
	print("ACT III CAMPAIGN TEST PASSED: five-second story lead-ins, fixed open Red Hook arena, fighter camera, Venom phases, retreat, F10 sandbox and restored city.")
	get_tree().quit(0)


func _advance_dialogue(story) -> void:
	var guard := 0
	while story._dialogue_active and guard < 30:
		story._advance_dialogue()
		guard += 1


func _press_chase_action(story, action_name: String) -> void:
	Input.action_press(action_name)
	story._process(0.016)
	Input.action_release(action_name)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
