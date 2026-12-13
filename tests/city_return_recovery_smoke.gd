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
	main._activate_open_world()

	# The first Venom/Daily Bugle exit used to restore Peter but leave random
	# city events disabled. Reproduce the exact main-scene callback.
	main._city_events.set_enabled(false)
	main._first_venom_scene_started = true
	main._on_venom_bugle_story_finished()
	if main._first_venom_scene_started or not main._first_venom_scene_done:
		_fail("The Daily Bugle handoff should close the story session exactly once.")
		return
	if not main.player.visible or not main.player.is_processing() or not main.player.is_physics_processing() or not main.player.is_processing_input():
		_fail("The Daily Bugle handoff must restore visible, controllable Peter.")
		return
	if not main._city_events._enabled:
		_fail("The Daily Bugle handoff must re-enable random city events.")
		return

	# Peter and Harry's conversation must end at an explicit return card.
	main._act_two_intro_pending = false
	main._city_events.set_enabled(false)
	main._start_act_two_segment("harry")
	var harry_story = main._street_story
	if not is_instance_valid(harry_story) or harry_story._stage != harry_story.Stage.ACT_TWO_HARRY:
		_fail("The Peter/Harry story segment should start through the main city controller.")
		return
	_advance_dialogue(harry_story)
	if harry_story._stage != harry_story.Stage.ACT_TWO_CARD or not harry_story._return_city_button.visible:
		_fail("The Peter/Harry conversation must show an explicit return-to-city card.")
		return
	await _click_return_button(harry_story)
	if main._act_two_segment_active or not main.player.visible or not main.player.is_processing_input():
		_fail("The Peter/Harry return action must restore controllable Peter.")
		return
	if not main._city_events._enabled or main._act_two_progress != 3:
		_fail("The Peter/Harry return must resume city events and preserve Act II progression.")
		return

	# Simulate a story node that emits its return signal but loses the connection.
	main._city_events.set_enabled(false)
	main._start_act_two_segment("harry")
	harry_story = main._street_story
	_advance_dialogue(harry_story)
	harry_story.act_two_story_finished.disconnect(Callable(main, "_on_act_two_segment_finished"))
	await _click_return_button(harry_story)
	main._act_two_return_watchdog = 0.0
	main._process(1.1)
	await get_tree().process_frame
	if main._act_two_segment_active or not main.player.visible or not main._city_events._enabled:
		_fail("The Act II watchdog must recover a missed Peter/Harry handoff signal.")
		return

	# Simulate a story node that reaches the final Act III return card but stops
	# processing before its completion signal can fire.
	main._start_act_three_segment("after_harbor")
	var story = main._street_story
	if not is_instance_valid(story) or not main._act_three_segment_active:
		_fail("The post-harbor debrief should start before the watchdog test.")
		return
	story._enter_stage(story.Stage.ACT_THREE_SEGMENT_DONE)
	story.set_process(false)
	main._act_three_return_watchdog = 0.0
	main._process(5.6)
	await get_tree().process_frame
	if main._act_three_segment_active or not main._act_three_campaign_complete:
		_fail("The main-scene watchdog must recover a missed Act III return signal.")
		return
	if not main.player.visible or not main.player.is_processing() or not main.player.is_physics_processing() or not main.player.is_processing_input():
		_fail("The Act III watchdog must restore all player processing modes.")
		return
	if not main._city_events._enabled:
		_fail("The Act III watchdog must restore free-city events.")
		return
	print("CITY RETURN RECOVERY TEST PASSED: Daily Bugle city-event reactivation and Act III missed-signal watchdog.")
	get_tree().quit(0)


func _advance_dialogue(story) -> void:
	var guard := 0
	while story._dialogue_active and guard < 40:
		story._advance_dialogue()
		guard += 1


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
