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
	var story = main._street_story
	if not is_instance_valid(story) or story._stage != story.Stage.ACT_THREE_TRAIL:
		_fail("The first post-intro city event should start the Act III investigation segment.")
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
	await _click_return_button(story)
	if main._act_three_segment_active or not main.player.visible or not main.player.is_processing():
		_fail("Finishing the chase chapter should reliably restore Peter and city control.")
		return
	if not main._city_events._enabled:
		_fail("City events should resume after the rooftop pursuit.")
		return

	main._city_events.set_enabled(false)
	main._on_city_event_completed("TEST: SECOND CITY RESPONSE", 500, "TEST HEADLINE")
	story = main._street_story
	if not is_instance_valid(story) or story._stage != story.Stage.ACT_THREE_HARBOR_INTRO:
		_fail("The next city event should lead into the Red Hook harbor encounter.")
		return
	_advance_dialogue(story)
	if main._act_three_segment_active or not main._venom_boss_active or not is_instance_valid(main._venom_boss):
		_fail("The harbor intro should hand off to a live, playable Venom boss encounter.")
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
	await _click_return_button(story)
	if main._act_three_segment_active or not main.player.visible or main.player.is_dead:
		_fail("The final debrief should return a live, controllable Peter to the city.")
		return
	if not main._act_three_campaign_complete or not main._city_events._enabled:
		_fail("Completing this Act III chapter should leave free-city events available.")
		return

	var sound = get_node_or_null("/root/SoundFX")
	if sound == null or sound._music_streams.size() != 3:
		_fail("The game should initialize its three original, loopable music themes.")
		return
	for theme_name in ["heroic_city", "venom_hunt", "venom_battle"]:
		var theme = sound._music_streams.get(theme_name)
		if theme == null or not theme is AudioStreamWAV or theme.loop_mode != AudioStreamWAV.LOOP_FORWARD or theme.loop_end <= theme.loop_begin:
			_fail("Each original music theme should be a valid eight-bar WAV loop.")
			return
	for cue in ["venom_roar", "comic_impact", "wind_rush", "metal_crash", "web_snap"]:
		if not sound._streams.has(cue):
			_fail("A new Act III sound cue is missing: " + cue)
			return
	if sound._current_music != "heroic_city":
		_fail("The music should return to the heroic city theme after the debrief.")
		return
	print("ACT III CAMPAIGN TEST PASSED: rooftop chase, harbor handoff, Venom phases, retreat, debrief and restored city.")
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


func _click_return_button(story) -> void:
	await get_tree().process_frame
	var button: Button = story._return_city_button
	var center: Vector2 = button.get_global_rect().get_center()
	var pressed := InputEventMouseButton.new()
	pressed.button_index = MOUSE_BUTTON_LEFT
	pressed.pressed = true
	pressed.position = center
	pressed.global_position = center
	story.get_viewport().push_input(pressed)
	await get_tree().process_frame
	var released := InputEventMouseButton.new()
	released.button_index = MOUSE_BUTTON_LEFT
	released.pressed = false
	released.position = center
	released.global_position = center
	story.get_viewport().push_input(released)
	await get_tree().process_frame


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
