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
	main._city_events.set_enabled(false)

	# City events after Act IV build up to the Shocker investigation.
	main._on_city_event_completed("TEST: FIRST VIBRATION RAID", 400, "TEST HEADLINE")
	if main._act_five_events_completed != 1 or not main._pending_city_story_part.is_empty():
		_fail("The first post-Act-IV city event should only build the Shocker lead.")
		return
	main._on_city_event_completed("TEST: SECOND VIBRATION RAID", 450, "TEST HEADLINE")
	if main._pending_city_story_part != "act_five_raids" or main._act_five_events_completed != 2 or not main._act_five_campaign_started:
		_fail("The second post-Act-IV city event should schedule Act V exactly once.")
		return
	if main._act_five_segment_active or not main.player.visible or not main.player.is_physics_processing():
		_fail("Peter should remain playable during the five-second Act V lead-in.")
		return

	main._process(4.9)
	if is_instance_valid(main._street_story) or main._pending_city_story_timer <= 0.0:
		_fail("Act V must respect the shared five-second city-story lead-in.")
		return
	main._process(0.2)
	var story = main._street_story
	if not is_instance_valid(story) or not main._act_five_segment_active or story._stage != story.Stage.ACT_FIVE_PATROL:
		_fail("The Act V patrol briefing should start as a live campaign segment.")
		return
	if story.DEBUG_STAGE_LABELS.size() != 108 or story.DEBUG_STAGE_ORDER.size() != 108:
		_fail("The F10 picker should keep the original 86 stages and append 8 new Act VI part-two stages.")
		return
	if main.player.visible or main.player.is_processing() or main.player.is_physics_processing():
		_fail("The live hero must be safely hidden and frozen during the Act V cinematic.")
		return
	if _sound_fx_theme_missing():
		_fail("Both new Shocker score themes should initialize alongside the existing ones.")
		return

	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_FIVE_RAIDS or not story._stealth_hint_label.visible:
		_fail("The patrol briefing should hand off to the vibration raid dodge sequence.")
		return
	var initial_raid_x: float = story._vibe_player_x
	Input.action_press("move_right")
	story._process(0.05)
	Input.action_release("move_right")
	if story._vibe_player_x <= initial_raid_x or not story._act_five_hero_moving or story._act_five_hero_facing != 1:
		_fail("Spider-Man should face right and use the walk cycle while moving through the vibration raid.")
		return
	Input.action_press("move_left")
	story._process(0.05)
	Input.action_release("move_left")
	if story._act_five_hero_facing != -1:
		_fail("Spider-Man should turn left without changing his body proportions.")
		return
	story._process(0.05)
	if story._act_five_hero_moving:
		_fail("Spider-Man's walk cycle should stop when movement input is released.")
		return
	for dodge in range(3):
		story._vibe_clock = 1.24
		story._process(0.02)
		if story._vibe_pulse_timer <= 0.0:
			_fail("A vibration pulse should telegraph before it lands.")
			return
		_press_action(story, "jump")
		if story._vibe_dodges != dodge + 1:
			_fail("A timed jump should dodge the vibration pulse.")
			return
	if story._stage != story.Stage.ACT_FIVE_RAIDS or story._dialogue_active or story._vibe_pickup_phase != 1:
		_fail("Three dodged pulses should make the armed bandit stagger and drop the emitter.")
		return
	story._vibe_player_x = story._vibe_pickup_x
	story._process(0.85)
	if story._vibe_pickup_phase != 2:
		_fail("The vibro-emitter should settle on the pavement before it can be collected.")
		return
	_press_action(story, "web_shot")
	if not story._vibe_emitter_collected or not main._vibro_emitter_collected or not story._dialogue_active:
		_fail("Peter must web the dropped emitter and persist the pickup in Main before the raid dialogue.")
		return
	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_FIVE_INVESTIGATION or not story._stealth_hint_label.visible:
		_fail("The raid dialogue should hand off to the three-clue investigation.")
		return

	for spot in [280.0, 640.0, 1000.0]:
		story._clue_player_x = spot
		_press_action(story, "web_shot")
	if story._stage != story.Stage.ACT_FIVE_INVESTIGATION or not story._dialogue_active:
		_fail("Inspecting three clues should open the investigation dialogue.")
		return
	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_FIVE_MEETING or not story._stealth_hint_label.visible:
		_fail("The investigation should lead to the first Shocker meeting.")
		return
	story._shock_player_x = 940.0
	story._shock_push_timer = 5.0
	for hit in range(3):
		_press_action(story, "web_shot")
	if story._shock_hits != 3 or not story._dialogue_active:
		_fail("Three web hits should make Shocker break off the first meeting.")
		return
	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_FIVE_MISTAKE or not story._stealth_hint_label.visible:
		_fail("Shocker's escape should lead to Peter's mistake choice.")
		return
	_press_action(story, "jump")
	if story._mistake_choice != "help" or main._act_five_choice != "help":
		_fail("Space should pick saving the civilians and persist that choice in Main.")
		return
	story._process(1.2)
	if story._mistake_phase != "rescue":
		_fail("The rescue choice should begin its playable sequence.")
		return
	for target_x in [222.0, 354.0, 478.0]:
		story._branch_player_x = target_x
		_press_action(story, "web_shot")
	if story._branch_rescue_count != 3 or not story._dialogue_active or not story._dialogue_full_text.contains("все трое"):
		_fail("The rescue route should free all three civilians and confirm the result.")
		return
	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_FIVE_PREPARATION or not story._dialogue_active:
		_fail("The rescue route should lead to substation preparation.")
		return
	if not story._dialogue_full_text.contains("освобождал людей"):
		_fail("Preparation dialogue should reflect the rescue branch.")
		return
	await get_tree().process_frame
	story._enter_stage(story.Stage.ACT_FIVE_MISTAKE)
	_press_action(story, "web_shot")
	story._process(1.2)
	if story._mistake_phase != "chase":
		_fail("The pursuit choice should begin its playable sequence.")
		return
	story._branch_player_x = 850.0
	for dodge in range(2):
		story._branch_pulse_timer = 0.20
		_press_action(story, "jump")
	if story._branch_shocker_dodges != 2:
		_fail("The pursuit route should register two clean vibration-wave dodges.")
		return
	for hit in range(3):
		_press_action(story, "web_shot")
	if story._branch_shocker_hits != 3 or not story._dialogue_active or not story._dialogue_full_text.contains("догнал Шокера"):
		_fail("The pursuit route should let Peter web Shocker's gauntlets.")
		return
	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_FIVE_PREPARATION or not story._dialogue_active:
		_fail("The pursuit route should converge on substation preparation.")
		return
	if not story._dialogue_full_text.contains("цифровой след"):
		_fail("Preparation dialogue should reflect the pursuit branch.")
		return
	story._mistake_choice = "help"
	story._enter_stage(story.Stage.ACT_FIVE_PREPARATION)
	_advance_dialogue(story)
	await get_tree().process_frame
	if main._act_five_segment_active or not main._shocker_boss_active:
		_fail("The preparation dialogue should hand off to the Shocker boss fight.")
		return

	var boss = main._shocker_boss
	if not is_instance_valid(boss) or boss.max_hp != 460:
		_fail("Shocker must spawn with his own 460 HP health pool.")
		return
	var backdrop = main._shocker_arena_backdrop
	if not is_instance_valid(backdrop) or backdrop.ARENA_SIZE != Vector2(2400.0, 720.0):
		_fail("Shocker must fight inside the separate 2400-unit Substation 9 arena.")
		return
	if backdrop.get_node_or_null("LeftArenaBoundary") == null or backdrop.get_node_or_null("RightArenaBoundary") == null:
		_fail("Substation 9 must keep firm left and right arena boundaries.")
		return
	if backdrop.get_parent() != main or not is_equal_approx(backdrop.global_position.x, main._shocker_arena_origin_x):
		_fail("The substation backdrop must stay anchored in world space.")
		return
	if main.street_art.visible or main.get_node("PizzaSign").visible or main.get_node("TaxiPlatform").visible:
		_fail("The Shocker arena must hide Manhattan scenery and street platforms.")
		return
	if boss.target_player != main.player:
		_fail("Shocker must target the currently controlled hero.")
		return
	boss._attack_index = 0
	boss._begin_next_attack()
	if boss.state != boss.State.TELEGRAPH_BOLT:
		_fail("Shocker should telegraph his ranged vibration bolt first.")
		return
	boss._resolve_attack()
	if boss.state != boss.State.BOLT:
		_fail("Shocker should fire the vibration bolt after its telegraph.")
		return
	boss.take_hit(400, Vector2.ZERO, true)
	if not boss._phase_two:
		_fail("Shocker should enter his overload phase at half health.")
		return
	boss._attack_index = 4
	boss._begin_next_attack()
	if boss.state != boss.State.TELEGRAPH_BURST:
		_fail("The overload phase should unlock Shocker's area burst attack.")
		return
	boss.take_hit(2000, Vector2.ZERO, true)
	if not boss.is_dead or boss.state != boss.State.DEFEATED:
		_fail("Shocker must be defeated instead of retreating like Venom.")
		return
	boss._process(1.30)
	await get_tree().process_frame
	story = main._street_story
	if not is_instance_valid(story) or not main._act_five_segment_active or story._stage != story.Stage.ACT_FIVE_AFTER_BOSS:
		_fail("Shocker's defeat should open the Act V consequences epilogue.")
		return
	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_FIVE_EPILOGUE or not story._dialogue_active:
		_fail("The consequences scene should lead to the epilogue.")
		return
	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_FIVE_CARD or not story._return_city_button.visible:
		_fail("The Act V finale should reveal a visible return-to-city card.")
		return
	if not story._dialogue_full_text.contains("подстанция устояла"):
		_fail("The Act V card should state that the substation held.")
		return
	story._return_city_button.emit_signal("pressed")
	await get_tree().process_frame
	if main._act_five_segment_active or not main._act_five_campaign_complete:
		_fail("The epilogue return should mark Act V complete exactly once.")
		return
	if not main.player.visible or not main.player.is_processing_input() or main._city_events._enabled or not main._act_six_intro_pending:
		_fail("Finishing Act V must restore the same playable city while gating random events for the queued Act VI opening.")
		return
	if bool(main.player.get("symbiote_suit")):
		_fail("Peter must still patrol without the symbiote suit in Act V.")
		return

	# F10's Act V boss gate: isolated Shocker sandbox, no campaign progress.
	var saved_event_count: int = main._act_five_events_completed
	var saved_complete: bool = main._act_five_campaign_complete
	main._open_openworld_debug_panel()
	var preview = main._street_story
	if not is_instance_valid(preview) or preview.DEBUG_STAGE_LABELS.size() != 108:
		_fail("The live-city F10 panel should expose all 108 story stages after Act V.")
		return
	preview._debug_stage_picker.select(preview.DEBUG_STAGE_ORDER.find(preview.Stage.ACT_FIVE_SHOCKER_GATE))
	preview._on_debug_jump_pressed()
	await get_tree().process_frame
	if not main._debug_boss_preview or not main._shocker_boss_active or not is_instance_valid(main._shocker_boss):
		_fail("F10's Act V boss gate must open an isolated Shocker boss sandbox.")
		return
	var f10_exit := InputEventKey.new()
	f10_exit.keycode = KEY_F10
	f10_exit.pressed = true
	main._input(f10_exit)
	await get_tree().process_frame
	if main._debug_boss_preview or main._shocker_boss_active or is_instance_valid(main._shocker_boss) or is_instance_valid(main._shocker_arena_backdrop):
		_fail("F10 must abort the Shocker boss preview and clear its arena.")
		return
	if main._act_five_events_completed != saved_event_count or main._act_five_campaign_complete != saved_complete:
		_fail("F10's Act V sandbox must not modify campaign progress.")
		return
	if not main.player.visible or not main.player.is_processing_input() or not main.street_art.visible or main._city_events._enabled:
		_fail("Exiting the Shocker sandbox must restore the original city while keeping its queued Act VI intro protected from random events.")
		return

	# F10 from an ordinary Act V stage must also return to the same city.
	main._open_openworld_debug_panel()
	preview = main._street_story
	preview._debug_stage_picker.select(preview.DEBUG_STAGE_ORDER.find(preview.Stage.ACT_FIVE_MEETING))
	preview._on_debug_jump_pressed()
	await get_tree().process_frame
	var meeting_story = main._street_story
	if not is_instance_valid(meeting_story) or meeting_story._stage != meeting_story.Stage.ACT_FIVE_MEETING:
		_fail("The first-meeting Act V scene must be selectable from F10.")
		return
	var esc_exit := InputEventKey.new()
	esc_exit.keycode = KEY_ESCAPE
	esc_exit.pressed = true
	meeting_story._input(esc_exit)
	await get_tree().process_frame
	if main._debug_story_preview or is_instance_valid(main._street_story):
		_fail("ESC must leave an ordinary Act V stage immediately.")
		return
	if not main.player.visible or not main.player.is_physics_processing() or not main.street_art.visible:
		_fail("Leaving an Act V stage must restore the live city and the hero.")
		return

	# Start Act VI, then verify F10 can leave its live story without losing the city.
	main._act_six_intro_pending = true
	main._act_six_intro_timer = 0.01
	main._process(0.02)
	await get_tree().process_frame
	if not main._act_six_segment_active or main._street_story._stage != main._street_story.Stage.ACT_SIX_ROOFTOP:
		_fail("Act V's completed campaign should open the new Act VI rooftop story.")
		return
	main._open_openworld_debug_panel()
	if main._debug_paused_kind != "act_six":
		_fail("F10 should recognize and pause the live Act VI campaign owner.")
		return
	preview = main._street_story
	preview._debug_stage_picker.select(preview.DEBUG_STAGE_ORDER.find(preview.Stage.ACT_SIX_ARCHIVE))
	preview._on_debug_jump_pressed()
	await get_tree().process_frame
	if not main._debug_story_preview:
		_fail("F10 should allow isolated Act VI stage preview while the live city is paused.")
		return
	main._input(f10_exit)
	await get_tree().process_frame
	if main._act_six_segment_active or not main.player.visible or not main.player.is_processing_input() or not main.street_art.visible or main._city_events._enabled:
		_fail("F10 must restore the same live city after an Act VI interruption.")
		return
	if main._act_five_choice != "help" or not main._vibro_emitter_collected:
		_fail("F10 must preserve the Act V branch choice and the collected vibro-emitter.")
		return

	# Re-enter Act VI at part two, then open F10 over the actual live continuation.
	main._act_six_resume_part_two = true
	main._act_six_intro_pending = true
	main._act_six_intro_timer = 0.01
	main._process(0.02)
	await get_tree().process_frame
	if not main._act_six_segment_active or not main._street_story._act_six_part_two_mode or main._street_story._stage != main._street_story.Stage.ACT_SIX_RESPONSE:
		_fail("The re-armed Act VI campaign must resume at part two after F10, not restart on the rooftop.")
		return
	main._open_openworld_debug_panel()
	if main._debug_paused_kind != "act_six":
		_fail("F10 must recognize the active Act VI part-two campaign owner.")
		return
	preview = main._street_story
	preview._debug_stage_picker.select(preview.DEBUG_STAGE_ORDER.find(preview.Stage.ACT_SIX_BOSS_FIGHT))
	preview._on_debug_jump_pressed()
	await get_tree().process_frame
	if not main._debug_story_preview:
		_fail("The F10 catalogue must allow an isolated final Venom preview.")
		return
	main._input(f10_exit)
	await get_tree().process_frame
	if main._act_six_segment_active or not main._act_six_resume_part_two or not main.player.visible or not main.player.is_processing_input() or not main.street_art.visible or main._city_events._enabled:
		_fail("F10 must return to the same city and re-arm Act VI part two without losing the live campaign state.")
		return
	main.queue_free()
	await get_tree().process_frame
	print("ACT V CAMPAIGN TEST PASSED: branch choice, webbed emitter pickup, Shocker encounter, Act VI handoff and F10 live-city recovery.")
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
