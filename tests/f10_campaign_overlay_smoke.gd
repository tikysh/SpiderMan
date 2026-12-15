extends Node

const MainScene := preload("res://scenes/main.tscn")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	await _test_act_one_story_overlay()
	await _test_bugle_overlay()
	await _test_act_five_story_overlay()
	await _test_shocker_fight_overlay()
	await _test_doc_ock_overlay()
	await _test_venom_fight_overlay()
	print("F10 CAMPAIGN OVERLAY TEST PASSED: Act I cinematic and Daily Bugle hand over the free city without replaying, Act V chapter, Shocker fight, Doc Ock fight and Venom fight overlays open with F10, pause the campaign, restore the playable city and re-arm the interrupted chapter.")
	get_tree().quit(0)


func _press_key(keycode: int) -> void:
	var key_event := InputEventKey.new()
	key_event.keycode = keycode
	key_event.physical_keycode = keycode
	key_event.pressed = true
	get_viewport().push_input(key_event)


func _advance(story) -> void:
	var guard := 0
	var start_stage = story._stage
	while story._dialogue_active and story._stage == start_stage and guard < 80:
		story._advance_dialogue()
		guard += 1


func _press_action(action_name: String, story) -> void:
	Input.action_press(action_name)
	story._process(0.016)
	Input.action_release(action_name)


func _require(condition: bool, message: String) -> bool:
	if not condition:
		_fail(message)
		return false
	return true


func _free_main(main) -> void:
	main.queue_free()
	await get_tree().process_frame


func _assert_city(main, context: String) -> bool:
	if not _require(is_instance_valid(main.player) and main.player.get_parent() == main and main.player.is_visible_in_tree(), "%s: Spider-Man must stay attached to Main and visible." % context):
		return false
	if not _require(main.player.is_processing() and main.player.is_physics_processing() and main.player.is_processing_input(), "%s: Spider-Man must have gameplay, physics and input processing enabled." % context):
		return false
	if not _require(main.hud_layer.visible and main.get_node("HUD/TopLeft").is_visible_in_tree() and main.get_node("HUD/TopRight").is_visible_in_tree() and main.get_node("HUD/TopCenter").is_visible_in_tree() and main.get_node("HUD/ControlsHint").is_visible_in_tree(), "%s: the complete city HUD must be visible." % context):
		return false
	if not _require(main.camera.enabled and main.camera.is_current(), "%s: the city camera must be enabled and current." % context):
		return false
	return _require(not main.get_tree().paused and is_equal_approx(Engine.time_scale, 1.0), "%s: pause and time scale must be reset." % context)


func _open_world_main():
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
	main._act_two_intro_pending = false
	main._pending_city_story_part = ""
	main._act_three_started = true
	main._act_three_campaign_complete = true
	main._act_four_campaign_started = true
	main._act_four_campaign_complete = true
	main._act_five_campaign_started = false
	main._act_five_campaign_complete = false
	main._act_five_events_completed = 0
	main._city_events.set_enabled(true)
	return main



func _start_act_five_intro(main) -> void:
	main._on_city_event_completed("TEST: FIRST VIBRATION RAID", 400, "TEST HEADLINE")
	main._process(5.2)
	main._on_city_event_completed("TEST: SECOND VIBRATION RAID", 450, "TEST HEADLINE")
	main._process(5.2)


func _walk_to_shocker_fight(main) -> void:
	var story = main._street_story
	if not is_instance_valid(story):
		return
	_advance(story)
	for dodge in range(3):
		story._vibe_clock = 1.24
		story._vibe_pulse_timer = 0.0
		story._process(0.02)
		_press_action("jump", story)
	# The third successful dodge makes the bandit drop the wrist emitter.
	# Peter must physically approach and web the device before the story can continue.
	story._vibe_player_x = story._vibe_pickup_x
	story._process(0.85)
	_press_action("web_shot", story)
	if not story._vibe_emitter_collected:
		_fail("The Act V test route must collect the dropped vibro-emitter before continuing.")
		return
	_advance(story)
	for spot in [280.0, 640.0, 1000.0]:
		story._clue_player_x = spot
		_press_action("web_shot", story)
	_advance(story)
	story._shock_player_x = 940.0
	story._shock_push_timer = 5.0
	for hit in range(3):
		_press_action("web_shot", story)
	_advance(story)

	# Follow the rescue route: choose civilians, web all three free, then continue through preparation.
	_press_action("jump", story)
	story._process(1.2)
	if story._mistake_phase != "rescue":
		return
	for target_x in [222.0, 354.0, 478.0]:
		story._branch_player_x = target_x
		_press_action("web_shot", story)
	_advance(story)
	_advance(story)


func _test_act_one_story_overlay() -> void:
	# A fresh run after Doctor Octopus plays the Act I cinematic. F10 must open
	# the shared sandbox over it; leaving the sandbox must return to the city
	# and replay the cinematic instead of stranding the campaign in the small
	# pre-Act-I street without any city events.
	var main = MainScene.instantiate()
	add_child(main)
	await get_tree().process_frame
	main._start_with_hero("spider_man")
	await get_tree().process_frame
	main._on_boss_defeated(null)
	await get_tree().process_frame
	var legacy = main.hud_layer.get_node_or_null("StorySequence")
	if not _require(legacy != null and legacy.visible, "The Act I cinematic must start after the Oscorp boss."):
		return
	_press_key(KEY_F10)
	await get_tree().process_frame
	if not _require(main._debug_story_preview, "F10 must open the developer overlay while the Act I story owns the screen."):
		return
	if not _require(main._debug_paused_kind == "act_one_story" and main._debug_paused_story == legacy, "The Act I story must be tracked as the paused campaign owner."):
		return
	if not _require(not legacy.visible and not legacy.is_processing() and not legacy.is_processing_input(), "The paused Act I story must stop drawing and reading input."):
		return
	if not _require(not legacy._debug_panel.visible, "A live campaign story must not open a private F10 panel."):
		return
	var preview = main._street_story
	if not _require(is_instance_valid(preview) and preview != legacy and preview._debug_external_session and preview._debug_panel.visible, "F10 over the campaign story must show the shared stage picker."):
		return
	preview._debug_stage_picker.select(preview.DEBUG_STAGE_ORDER.find(preview.Stage.ACT_FOUR_AFTER_BOSS))
	preview._on_debug_jump_pressed()
	_advance(preview)
	if not _require(preview._stage == preview.Stage.ACT_FOUR_CARD and preview._return_city_button.visible, "The sandbox must still jump to any stage and offer its return card."):
		return
	preview._return_city_button.emit_signal("pressed")
	await get_tree().process_frame
	if not _require(not main._debug_story_preview and not is_instance_valid(legacy), "Returning to the city must close the overlay and drop the paused story."):
		return
	if not await _assert_city(main, "Act I overlay exit"):
		return
	# Leaving the sandbox must hand over the free city right away: the Act I
	# cinematic must NOT replay over the returned city (it used to pop back up
	# a second later and look like chapter 1 starting again).
	if not _require(main.hud_layer.get_node_or_null("StorySequence") == null, "The Act I cinematic must not reappear after the overlay closes."):
		return
	if not _require(main._open_world_active, "The Act I handoff must unlock the open city immediately."):
		return
	var floor_width: float = (main.get_node("FloorBody/FloorShape").shape as RectangleShape2D).size.x
	if not _require(floor_width >= 7000.0 and main.camera.limit_right >= 7000, "The Act I handoff must expand the world to the full open-city size."):
		return
	# Stage 67 is the Act IV epilogue: the F10 jump fast-forwards the campaign
	# to that milestone, so the returned city triggers Act V and not Act II.
	if not _require(main._act_four_campaign_complete and main._act_three_campaign_complete and not main._act_five_campaign_started and not main._act_five_campaign_complete, "Stage 67 through F10 must leave Act IV complete and Act V pending."):
		return
	if not _require(not bool(main.player.get("symbiote_suit")), "After Act IV Peter patrols without the symbiote suit."):
		return
	if not _require(is_instance_valid(main._city_events) and main._city_events._enabled, "The fast-forwarded city must have its random events switched on."):
		return
	main._process(2.0)
	await get_tree().process_frame
	if not _require(main.hud_layer.get_node_or_null("StorySequence") == null and main.player.is_visible_in_tree() and main.player.is_processing_input(), "The returned free city must stay playable without any cutscene restarting."):
		return
	# The next two city events must start Act V, not an earlier chapter.
	main._on_city_event_completed("TEST: VIBRATION RAID ONE", 400, "TEST HEADLINE")
	if not _require(main._pending_city_story_part.is_empty(), "One city event is only the Act V lead-in."):
		return
	main._on_city_event_completed("TEST: VIBRATION RAID TWO", 450, "TEST HEADLINE")
	if not _require(main._pending_city_story_part == "act_five_raids" and main._act_five_campaign_started, "After the stage 67 jump the second city event must queue Act V."):
		return
	await _free_main(main)


func _test_bugle_overlay() -> void:
	# F10 during the Daily Bugle scene must finish that handoff instead of
	# replaying the scene over the returned city.
	var main = await _open_world_main()
	main._city_events.set_enabled(false)
	main._first_venom_scene_done = false
	main._first_venom_scene_started = false
	var thug = main.ThugScene.instantiate()
	thug.target_player = main.player
	thug.global_position = main.player.global_position + Vector2(140.0, 0.0)
	main.add_child(thug)
	await get_tree().process_frame
	main._start_first_venom_scene()
	await get_tree().process_frame
	var bugle = main._street_story
	if not _require(is_instance_valid(bugle) and main._first_venom_scene_started, "The Daily Bugle scene must start before the F10 check."):
		return
	_press_key(KEY_F10)
	await get_tree().process_frame
	if not _require(main._debug_story_preview and main._debug_paused_kind == "first_venom" and main._debug_paused_story == bugle, "F10 must open the sandbox over the paused Daily Bugle scene."):
		return
	_press_key(KEY_F10)
	await get_tree().process_frame
	if not _require(not main._debug_story_preview and not is_instance_valid(bugle), "Returning to the city must drop the paused Daily Bugle scene."):
		return
	if not _require(main._first_venom_scene_done and not main._first_venom_scene_started and main._act_two_intro_pending, "The Daily Bugle handoff must complete (Act II scheduled) instead of replaying."):
		return
	if not _require(main.hud_layer.get_node_or_null("VenomBugleStory") == null and main.hud_layer.get_node_or_null("StorySequence") == null, "No cutscene node may linger over the returned city."):
		return
	if not await _assert_city(main, "Daily Bugle overlay exit"):
		return
	if not _require(main._city_events._enabled and main._act_two_intro_timer > 0.0, "The completed Daily Bugle handoff must return city events and keep the Act II intro timer."):
		return
	await _free_main(main)



func _test_act_five_story_overlay() -> void:
	# F10 during a live Act V chapter must not launch a second, private picker
	# that could finish the chapter with the wrong payload and soft-lock Act V.
	var main = await _open_world_main()
	_start_act_five_intro(main)
	var story = main._street_story
	if not _require(is_instance_valid(story) and main._act_five_segment_active, "The Act V patrol chapter must start from two city events."):
		return
	_press_key(KEY_F10)
	await get_tree().process_frame
	if not _require(main._debug_story_preview and main._debug_paused_kind == "act_five" and main._debug_paused_story == story, "F10 must open the sandbox over the paused Act V chapter."):
		return
	if not _require(not story.visible and not story._debug_panel.visible, "The paused Act V chapter must stay silent without a private picker."):
		return
	var preview = main._street_story
	preview._debug_stage_picker.select(preview.DEBUG_STAGE_ORDER.find(preview.Stage.ACT_FOUR_AFTER_BOSS))
	preview._on_debug_jump_pressed()
	_advance(preview)
	preview._return_city_button.emit_signal("pressed")
	await get_tree().process_frame
	if not _require(not main._debug_story_preview and not is_instance_valid(story) and not main._act_five_segment_active, "Returning to the city must cancel the paused Act V chapter."):
		return
	if not await _assert_city(main, "Act V overlay exit"):
		return
	if not _require(main._city_events._enabled, "The cancelled Act V chapter must hand city events back."):
		return
	if not _require(not main._act_five_campaign_started and not main._act_five_campaign_complete and main._act_five_events_completed == 0, "Cancelling Act V must re-arm it without marking it complete."):
		return
	_start_act_five_intro(main)
	if not _require(main._act_five_segment_active and main._pending_city_story_part.is_empty(), "Two fresh city events must start Act V again after the F10 interruption."):
		return
	await _free_main(main)


func _test_shocker_fight_overlay() -> void:
	# F10 must work in the middle of the Shocker boss fight: it opens the stage
	# list, and leaving it restores the city and re-arms Act V.
	var main = await _open_world_main()
	_start_act_five_intro(main)
	_walk_to_shocker_fight(main)
	await get_tree().process_frame
	if not _require(main._shocker_boss_active and is_instance_valid(main._shocker_boss), "The Act V finale must reach the Shocker boss fight."):
		return
	_press_key(KEY_F10)
	await get_tree().process_frame
	if not _require(main._debug_story_preview and main._debug_paused_kind == "act_five_boss", "F10 must open the stage picker during the Shocker boss fight."):
		return
	if not _require(not main._shocker_boss.is_physics_processing() and not main._shocker_boss.is_processing(), "The Shocker boss must freeze under the open overlay."):
		return
	if not _require(main._street_story._debug_panel.visible, "The stage picker must be visible during the boss fight overlay."):
		return
	_press_key(KEY_F10)
	await get_tree().process_frame
	if not _require(not main._debug_story_preview and not main._shocker_boss_active, "F10 must close the overlay and cancel the interrupted boss fight."):
		return
	if not _require(not is_instance_valid(main._shocker_boss) and not is_instance_valid(main._shocker_arena_backdrop), "The cancelled Shocker fight must remove its boss and arena backdrop."):
		return
	if not _require(main.street_art.visible and main._shocker_frozen_props.is_empty(), "The cancelled Shocker fight must restore the city scenery."):
		return
	if not await _assert_city(main, "Shocker fight overlay exit"):
		return
	if not _require(main._city_events._enabled and not main._act_five_campaign_started, "Cancelling the Shocker fight must return the city its events and re-arm Act V."):
		return
	_start_act_five_intro(main)
	if not _require(main._act_five_segment_active, "Act V must be startable again after cancelling the Shocker fight."):
		return
	await _free_main(main)



func _test_doc_ock_overlay() -> void:
	var main = MainScene.instantiate()
	add_child(main)
	await get_tree().process_frame
	main._start_with_hero("spider_man")
	await get_tree().process_frame
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy):
			enemy.queue_free()
	await get_tree().process_frame
	main._start_boss_encounter()
	await get_tree().process_frame
	if not _require(main._boss_active and is_instance_valid(main._boss), "The Doctor Octopus fight must be active before the F10 check."):
		return
	_press_key(KEY_F10)
	await get_tree().process_frame
	if not _require(main._debug_story_preview and main._debug_paused_kind == "doc_ock", "F10 must open the stage picker during the Doctor Octopus fight."):
		return
	_press_key(KEY_F10)
	await get_tree().process_frame
	if not _require(not main._debug_story_preview and main._boss_active and is_instance_valid(main._boss), "Leaving the overlay must restart the interrupted Doctor Octopus fight."):
		return
	if not await _assert_city(main, "Doctor Octopus overlay exit"):
		return
	await _free_main(main)


func _test_venom_fight_overlay() -> void:
	var main = await _open_world_main()
	main._act_three_campaign_complete = false
	main._act_three_started = true
	main._act_three_events_completed = 1
	main._start_venom_boss_encounter()
	await get_tree().process_frame
	if not _require(main._venom_boss_active and is_instance_valid(main._venom_boss), "The Act III Venom fight must be active before the F10 check."):
		return
	_press_key(KEY_F10)
	await get_tree().process_frame
	if not _require(main._debug_story_preview and main._debug_paused_kind == "act_three_boss", "F10 must open the stage picker during the Venom boss fight."):
		return
	_press_key(KEY_F10)
	await get_tree().process_frame
	if not _require(not main._debug_story_preview and not main._venom_boss_active and not is_instance_valid(main._venom_boss), "Leaving the overlay must cancel the interrupted Venom fight."):
		return
	if not _require(not is_instance_valid(main._venom_harbor_backdrop) and main.street_art.visible, "The cancelled Venom fight must remove its harbor backdrop and show the city again."):
		return
	if not await _assert_city(main, "Venom overlay exit"):
		return
	if not _require(main._city_events._enabled and main._act_three_events_completed == 0, "Cancelling the Venom fight must restore city events and re-arm the Act III trail."):
		return
	main._on_city_event_completed("TEST: ACT III REARM", 300, "TEST HEADLINE")
	if not _require(main._pending_city_story_part == "trail", "The next city event must replay the Act III trail chapter."):
		return
	await _free_main(main)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
