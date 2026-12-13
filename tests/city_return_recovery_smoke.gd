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

	# Simulate a story node that reaches the final Act III return card but stops
	# processing before its completion signal can fire.
	main._act_two_intro_pending = false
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


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
