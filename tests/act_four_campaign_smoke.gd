extends Node

const MainScene := preload("res://scenes/main.tscn")
const StorySequenceScene := preload("res://scenes/story_sequence.tscn")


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
	main._act_two_progress = 4
	main._act_two_intro_pending = false
	main._pending_city_story_part = ""
	main._act_three_started = true
	main._act_three_campaign_complete = true
	main._act_four_campaign_started = false
	main._act_four_campaign_complete = false
	main._act_four_events_completed = 0
	main._city_events.set_enabled(false)

	main._on_city_event_completed("TEST: FIRST POST-HARBOR RESPONSE", 350, "TEST HEADLINE")
	if main._act_four_events_completed != 1 or not main._pending_city_story_part.is_empty():
		_fail("The first successful city event after Red Hook should only build the ECHO lead.")
		return
	main._on_city_event_completed("TEST: SECOND POST-HARBOR RESPONSE", 500, "TEST HEADLINE")
	if main._pending_city_story_part != "act_four_echo" or main._act_four_events_completed != 2 or not main._act_four_campaign_started:
		_fail("The second successful city event should schedule Act IV exactly once.")
		return
	if main._act_four_segment_active or not main.player.visible or not main.player.is_physics_processing():
		_fail("Peter should remain playable during the five-second ECHO lead-in.")
		return

	main._process(4.9)
	if is_instance_valid(main._street_story) or main._pending_city_story_timer <= 0.0:
		_fail("Act IV must respect the same five-second city-story lead-in as earlier chapters.")
		return
	main._process(0.2)
	var story = main._street_story
	if not is_instance_valid(story) or not main._act_four_segment_active or story._stage != story.Stage.ACT_FOUR_BRIEFING:
		_fail("The ECHO briefing should begin as a live Act IV campaign segment.")
		return
	if story.DEBUG_STAGE_LABELS.size() != 153 or story.DEBUG_STAGE_ORDER.size() != 153:
		_fail("The complete developer picker should now contain all 153 story stages, including Acts VIII and IX.")
		return
	if main.player.visible or main.player.is_processing() or main.player.is_physics_processing():
		_fail("The live hero must be safely hidden and frozen while the cinematic is active.")
		return
	if _sound_fx_theme_missing():
		_fail("The original and new Echo score themes should initialize together.")
		return

	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_FOUR_SCAN or story._dialogue_active:
		_fail("The briefing should hand off to the three-sample ECHO waveform scan.")
		return
	for sample in range(3):
		_press_action(story, "web_shot")
	if story._stage != story.Stage.ACT_FOUR_EDDIE or not story._dialogue_active:
		_fail("Capturing three signal samples should unlock the Eddie/Venom interlude.")
		return
	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_FOUR_FACILITY or not story._dialogue_active:
		_fail("Eddie's interlude should lead back to the closed Oscorp K-7 wing.")
		return
	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_FOUR_STEALTH or not story._stealth_hint_label.visible:
		_fail("The K-7 facility should start its interactive emitter stealth section.")
		return

	for target_x in [300.0, 640.0, 980.0]:
		story._echo_player_x = target_x
		_press_action(story, "web_shot")
	if story._stage != story.Stage.ACT_FOUR_AEGIS:
		_fail("Disabling all three emitters should activate the AEGIS-7 containment system.")
		return
	if story._aegis_hp != 5:
		_fail("AEGIS-7 should start with five readable core openings.")
		return
	story._aegis_player_x = 180.0
	story._aegis_phase = 2
	story._aegis_timer = 1.0
	_press_action(story, "web_shot")
	if story._aegis_hp != 5 or not story._aegis_feedback.contains("ПОДОЙДИ БЛИЖЕ"):
		_fail("AEGIS-7's reactor should reject web shots from outside the close combat range.")
		return
	story._aegis_player_x = 735.0

	for hit in range(5):
		story._aegis_phase = 0
		story._aegis_timer = 0.001
		story._process(0.016)
		if story._aegis_phase != 1:
			_fail("AEGIS-7 should telegraph a floor-wave attack before each exposed window.")
			return
		_press_action(story, "jump")
		if not story._aegis_dodged:
			_fail("A timed jump should evade the acoustic floor wave.")
			return
		story._aegis_timer = 0.001
		story._process(0.016)
		if story._aegis_phase != 2:
			_fail("Dodging AEGIS-7 should expose its central power core.")
			return
		_press_action(story, "web_shot")
		if hit < 4 and story._aegis_hp != 4 - hit:
			_fail("Web shots should damage AEGIS-7 only during its exposed core window.")
			return
	if story._stage != story.Stage.ACT_FOUR_ARCHIVE or not story._dialogue_active:
		_fail("Disabling AEGIS-7 should unlock the original ECHO research archive.")
		return

	_advance_dialogue(story)
	await get_tree().process_frame
	if main._act_four_segment_active or not main._venom_boss_active or not main._venom_boss_act_four:
		_fail("The archive reveal should hand off from StorySequence to the Act IV Venom boss.")
		return
	if not is_instance_valid(main._venom_boss) or main._venom_boss.max_hp != 520 or not main._venom_boss._echo_variant:
		_fail("The second Venom encounter should use its 520 HP ECHO variant.")
		return
	var echo_backdrop = main._venom_harbor_backdrop
	if not is_instance_valid(echo_backdrop) or echo_backdrop.ARENA_SIZE != Vector2(2400.0, 720.0):
		_fail("Venom should fight inside the separate 2400-unit Oscorp resonance chamber.")
		return
	if echo_backdrop.get_node_or_null("LeftArenaBoundary") == null or echo_backdrop.get_node_or_null("RightArenaBoundary") == null:
		_fail("The ECHO chamber should retain firm left and right arena boundaries.")
		return
	if echo_backdrop.get_parent() != main or not is_equal_approx(echo_backdrop.global_position.x, main._venom_arena_origin_x):
		_fail("The ECHO chamber must stay anchored in world space while the camera tracks the fight.")
		return
	if main._venom_boss.target_player != main.player:
		_fail("The ECHO variant must target the currently controlled hero.")
		return
	main._venom_boss._begin_next_attack()
	if main._venom_boss.state != main._venom_boss.State.TELEGRAPH_ECHO:
		_fail("The second Venom battle should introduce the new readable resonance-wave attack.")
		return
	if main.street_art.visible or main.get_node("PizzaSign").visible or main.get_node("TaxiPlatform").visible:
		_fail("The ECHO arena must hide Manhattan scenery and street platforms.")
		return

	var boss = main._venom_boss
	boss.take_hit(2000, Vector2.ZERO, true)
	if not boss.is_dead or boss.state != boss.State.RETREAT:
		_fail("The second Venom encounter must end in his established non-lethal retreat.")
		return
	boss._process(1.30)
	await get_tree().process_frame
	story = main._street_story
	if not is_instance_valid(story) or not main._act_four_segment_active or story._stage != story.Stage.ACT_FOUR_AFTER_BOSS:
		_fail("Venom's retreat should open the Act IV post-boss epilogue rather than end the campaign.")
		return
	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_FOUR_CARD or not story._return_city_button.visible:
		_fail("The Act IV finale should reveal a visible return-to-city card.")
		return
	if not story._dialogue_full_text.contains("источник сигнала"):
		_fail("The Act IV finale should leave the signal's true origin unresolved.")
		return
	story._return_city_button.emit_signal("pressed")
	await get_tree().process_frame
	if main._act_four_segment_active or not main._act_four_campaign_complete:
		_fail("The epilogue return should mark Act IV complete exactly once.")
		return
	if not main.player.visible or not main.player.is_processing() or not main.player.is_processing_input() or not main._city_events._enabled:
		_fail("Finishing Act IV must restore the same playable city and its dynamic events.")
		return
	if bool(main.player.get("symbiote_suit")):
		_fail("Peter must remain without the symbiote suit after the church separation.")
		return

	# The new F10 boss-gate preview must use the ECHO arena but never advance the campaign.
	var saved_event_count: int = main._act_four_events_completed
	var saved_complete: bool = main._act_four_campaign_complete
	main._open_openworld_debug_panel()
	var preview = main._street_story
	if not is_instance_valid(preview) or preview.DEBUG_STAGE_LABELS.size() != 153:
		_fail("The live-city F10 panel should expose all 153 stages after Act IX.")
		return
	preview._debug_stage_picker.select(preview.DEBUG_STAGE_ORDER.find(preview.Stage.ACT_FOUR_VENOM_GATE))
	preview._on_debug_jump_pressed()
	await get_tree().process_frame
	if not main._debug_boss_preview or not main._venom_boss_active or not main._venom_boss_act_four:
		_fail("F10's Act IV boss gate must open an isolated ECHO boss sandbox.")
		return
	var f10_exit := InputEventKey.new()
	f10_exit.keycode = KEY_F10
	f10_exit.pressed = true
	main._input(f10_exit)
	await get_tree().process_frame
	if main._debug_boss_preview or main._venom_boss_active or main._venom_boss_act_four:
		_fail("F10 must abort the ECHO boss preview and clear its variant state.")
		return
	if main._act_four_events_completed != saved_event_count or main._act_four_campaign_complete != saved_complete:
		_fail("F10's Act IV sandbox must not modify campaign progress.")
		return
	if not main.player.visible or not main.player.is_processing_input() or not main.street_art.visible or not main._city_events._enabled:
		_fail("Exiting the ECHO sandbox must restore the original playable city.")
		return

	main.queue_free()
	await get_tree().process_frame
	print("ACT IV CAMPAIGN TEST PASSED: ECHO trigger, three signal samples, Eddie interlude, stealth emitters, AEGIS-7, 520 HP Venom variant, retreat/epilogue, full city restoration and F10 sandbox.")
	get_tree().quit(0)


func _advance_dialogue(story) -> void:
	var guard := 0
	var source_stage = story._stage
	while story._dialogue_active and story._stage == source_stage and guard < 60:
		story._advance_dialogue()
		guard += 1


func _press_action(story, action_name: String) -> void:
	Input.action_press(action_name)
	story._process(0.016)
	Input.action_release(action_name)


func _sound_fx_theme_missing() -> bool:
	var sound := get_node_or_null("/root/SoundFX")
	var expected_themes := [
		"spider_main", "heroic_city", "street_combat", "iron_man",
		"venom_hunt", "venom_battle", "echo", "shocker_story",
		"shocker_battle", "kingpin", "kingpin_battle", "fisk_finale"
	]
	if sound == null or sound._music_streams.size() != expected_themes.size():
		return true
	for theme_name in expected_themes:
		var stream = sound._music_streams.get(theme_name)
		if stream == null or not stream is AudioStreamWAV or stream.loop_mode != AudioStreamWAV.LOOP_FORWARD or stream.loop_end <= stream.loop_begin:
			return true
	return false


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
