extends Node

const MainScene := preload("res://scenes/main.tscn")
const StorySequenceScene := preload("res://scenes/story_sequence.tscn")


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
	var bugle_story = StorySequenceScene.instantiate()
	main.hud_layer.add_child(bugle_story)
	main._street_story = bugle_story
	bugle_story.venom_bugle_story_finished.connect(main._on_venom_bugle_story_finished)
	bugle_story.start_venom_bugle_story()
	bugle_story._enter_stage(bugle_story.Stage.BUGLE_EXIT)
	var bugle_click := InputEventMouseButton.new()
	bugle_click.button_index = MOUSE_BUTTON_LEFT
	bugle_click.pressed = true
	main._unhandled_input(bugle_click)
	if main._first_venom_scene_started or not main._first_venom_scene_done:
		_fail("The Daily Bugle handoff should close the story session exactly once.")
		return
	if not main.player.visible or not main.player.is_processing() or not main.player.is_physics_processing() or not main.player.is_processing_input():
		_fail("The Daily Bugle handoff must restore visible, controllable Peter.")
		return
	if not main._city_events._enabled:
		_fail("The Daily Bugle handoff must re-enable random city events.")
		return

	# F10 must be a non-destructive preview: hold both story timers and campaign state.
	main._act_two_intro_pending = true
	main._act_two_intro_timer = 30.0
	main._pending_city_story_part = "harry"
	main._pending_city_story_timer = 5.0
	main._city_events.set_enabled(false)
	var saved_act_two_progress: int = int(main._act_two_progress)
	var saved_act_two_events: int = int(main._act_two_events_completed)
	main._open_openworld_debug_panel()
	if not main._act_two_intro_pending or main._act_two_intro_timer != 30.0:
		_fail("Opening F10 must preserve the pending campaign intro timer.")
		return
	if main._pending_city_story_part != "harry" or main._pending_city_story_timer != 5.0:
		_fail("Opening F10 must preserve a queued city story beat and its five-second delay.")
		return
	var debug_story = main._street_story
	if not is_instance_valid(debug_story) or not main._debug_story_preview:
		_fail("F10 should start an independent developer story preview.")
		return
	debug_story._debug_stage_picker.select(40)
	debug_story._on_debug_jump_pressed()
	if debug_story._stage != debug_story.Stage.ACT_TWO_HARRY or debug_story._act_two_part != "harry":
		_fail("The F10 Harry entry must launch Harry's scene with Harry's story context.")
		return
	_advance_dialogue(debug_story)
	if debug_story._stage != debug_story.Stage.ACT_TWO_CARD or not debug_story._dialogue_full_text.contains("Гарри видит"):
		_fail("The F10 Harry preview must end on Harry's own return card, not the generic Act II finale.")
		return
	debug_story._return_city_button.emit_signal("pressed")
	await get_tree().process_frame
	if main._debug_story_preview or is_instance_valid(main._street_story) or not main.player.visible or not main.player.is_processing_input():
		_fail("Any click on the F10 story return card must return to the controllable city.")
		return
	if not main._act_two_intro_pending or main._act_two_intro_timer < 29.0:
		_fail("Returning from F10 must resume the pending campaign intro timer without restarting it.")
		return
	if main._pending_city_story_part != "harry" or main._pending_city_story_timer < 4.0:
		_fail("Returning from F10 must preserve the queued story and resume its five-second timer.")
		return
	if main._act_two_progress != saved_act_two_progress or main._act_two_events_completed != saved_act_two_events:
		_fail("Completing Harry through F10 must not alter normal campaign progression.")
		return
	if main._city_events._enabled:
		_fail("F10 must restore the saved city-event state while a story is queued.")
		return
	if not main.street_art.visible or not main.get_node("PizzaSign").visible:
		_fail("Returning from an F10 story preview must restore the city background and street props.")
		return
	if not is_instance_valid(main.player) or main.player.get_parent() != main or not main.player.is_visible_in_tree():
		_fail("F10 Harry return: Spider-Man must exist under Main and be visible in the scene tree.")
		return
	if not main.hud_layer.visible or not main.get_node("HUD/TopLeft").is_visible_in_tree() or not main.get_node("HUD/TopRight").is_visible_in_tree() or not main.get_node("HUD/TopCenter").is_visible_in_tree() or not main.get_node("HUD/ControlsHint").is_visible_in_tree():
		_fail("F10 Harry return: the complete HUD CanvasLayer must be visible after return.")
		return
	if not main.camera.enabled or not main.camera.is_current():
		_fail("F10 Harry return: the city camera must be active after return.")
		return
	if main.get_tree().paused or Engine.time_scale != 1.0:
		_fail("F10 Harry return: pause/time-scale state must be reset after return.")
		return

	# Clear the deliberately queued lead-in to continue testing ordinary campaign handoffs.
	main._pending_city_story_part = ""
	main._pending_city_story_timer = 0.0
	main._act_two_intro_pending = false
	main._act_two_intro_timer = 0.0
	main._city_events.set_enabled(true)

	# F10 must be usable immediately after the return, not just once per run.
	var reopen_f10 := InputEventKey.new()
	reopen_f10.keycode = KEY_F10
	reopen_f10.pressed = true
	main._input(reopen_f10)
	if not main._debug_story_preview or not is_instance_valid(main._street_story):
		_fail("F10 must reopen the developer panel after returning from Harry's preview.")
		return
	main._on_debug_preview_finished()
	await get_tree().process_frame

	# A lingering Oscorp boss arena must be removed rather than becoming the city background.
	var arena_scene := load("res://scenes/boss_arena.tscn") as PackedScene
	var arena_instance := arena_scene.instantiate()
	arena_instance.name = "BossArena"
	main.add_child(arena_instance)
	main._boss_arena = arena_instance
	main.street_art.visible = false
	main.get_node("PizzaSign").visible = false
	main._open_openworld_debug_panel()
	main._on_debug_preview_finished()
	if arena_instance.get_parent() != null or arena_instance.visible:
		_fail("The Oscorp arena must be hidden and detached immediately, not one frame later.")
		return
	await get_tree().process_frame
	if is_instance_valid(main._boss_arena) or is_instance_valid(main.get_node_or_null("BossArena")) or not main.street_art.visible:
		_fail("Returning from the story preview must remove the Oscorp backdrop and reveal the city.")
		return

	# The F10 preview also needs a watchdog if a completion signal is lost.
	main._open_openworld_debug_panel()
	debug_story = main._street_story
	debug_story._debug_stage_picker.select(40)
	debug_story._on_debug_jump_pressed()
	_advance_dialogue(debug_story)
	debug_story.act_two_story_finished.disconnect(Callable(main, "_on_debug_preview_finished"))
	debug_story._finish_act_two_segment()
	main._process(0.5)
	await get_tree().process_frame
	if main._debug_story_preview or is_instance_valid(main._street_story) or not main.player.visible:
		_fail("The F10 watchdog must close a hidden story screen when its finish signal is missed.")
		return

	# Peter and Harry's conversation must end at an explicit return card.
	main._act_two_intro_pending = false
	main._act_two_progress = 2
	main._act_two_events_completed = 1
	main._city_events.set_enabled(false)
	main._start_act_two_segment("harry")
	var harry_story = main._street_story
	if not is_instance_valid(harry_story) or harry_story._stage != harry_story.Stage.ACT_TWO_HARRY:
		_fail("The Peter/Harry story segment should start through the main city controller.")
		return
	var f10_during_campaign := InputEventKey.new()
	f10_during_campaign.keycode = KEY_F10
	f10_during_campaign.pressed = true
	main._input(f10_during_campaign)
	if not main._debug_story_preview or main._street_story == harry_story:
		_fail("F10 over a live campaign story must open the developer overlay on top of it.")
		return
	if main._debug_paused_story != harry_story or not main._act_two_segment_active or harry_story.visible or harry_story.is_processing():
		_fail("The campaign story under the F10 overlay must stay attached but paused, not detached.")
		return
	var f10_exit_campaign := InputEventKey.new()
	f10_exit_campaign.keycode = KEY_F10
	f10_exit_campaign.pressed = true
	main._input(f10_exit_campaign)
	await get_tree().process_frame
	if main._debug_story_preview or is_instance_valid(harry_story) or main._act_two_segment_active:
		_fail("Leaving the F10 overlay must cancel the paused chapter instead of leaving it stalled.")
		return
	if not main.player.visible or not main.player.is_processing_input() or not main._city_events._enabled:
		_fail("Leaving the F10 overlay over a campaign story must restore the playable city and its events.")
		return
	if main._act_two_progress != 2 or main._act_two_events_completed != 1:
		_fail("Cancelling a campaign chapter through F10 must not advance its progress counters.")
		return
	# The cancelled Peter/Harry chapter re-arms itself on the next city event.
	main._on_city_event_completed("TEST: HARRY REARM", 100, "TEST HEADLINE")
	if main._pending_city_story_part != "harry":
		_fail("The cancelled Peter/Harry chapter must be re-queued by the next city event.")
		return
	main._process(5.1)
	harry_story = main._street_story
	if not is_instance_valid(harry_story) or not main._act_two_segment_active or harry_story._stage != harry_story.Stage.ACT_TWO_HARRY:
		_fail("The re-armed Peter/Harry chapter must restart through the normal city trigger.")
		return
	_advance_dialogue(harry_story)
	if harry_story._stage != harry_story.Stage.ACT_TWO_CARD or not harry_story._return_city_button.visible:
		_fail("The Peter/Harry conversation must show an explicit return-to-city card.")
		return
	var harry_click := InputEventMouseButton.new()
	harry_click.button_index = MOUSE_BUTTON_LEFT
	harry_click.pressed = true
	main._unhandled_input(harry_click)
	await get_tree().process_frame
	if main._act_two_segment_active or not main.player.visible or not main.player.is_processing_input():
		_fail("The Peter/Harry return action must restore controllable Peter.")
		return
	if not main._city_events._enabled or main._act_two_progress != 3:
		_fail("The Peter/Harry return must resume city events and preserve Act II progression.")
		return
	if not is_instance_valid(main.player) or main.player.get_parent() != main or not main.player.is_visible_in_tree():
		_fail("Normal Harry return: Spider-Man must exist under Main and be visible in the scene tree.")
		return
	if not main.hud_layer.visible or not main.get_node("HUD/TopLeft").is_visible_in_tree() or not main.get_node("HUD/TopRight").is_visible_in_tree() or not main.get_node("HUD/TopCenter").is_visible_in_tree() or not main.get_node("HUD/ControlsHint").is_visible_in_tree():
		_fail("Normal Harry return: the complete HUD CanvasLayer must be visible after return.")
		return
	if not main.camera.enabled or not main.camera.is_current():
		_fail("Normal Harry return: the city camera must be active after return.")
		return
	if main.get_tree().paused or Engine.time_scale != 1.0:
		_fail("Normal Harry return: pause/time-scale state must be reset after return.")
		return


	# Simulate a story node that emits its return signal but loses the connection.
	main._city_events.set_enabled(false)
	main._start_act_two_segment("harry")
	harry_story = main._street_story
	_advance_dialogue(harry_story)
	harry_story.act_two_story_finished.disconnect(Callable(main, "_on_act_two_segment_finished"))
	harry_story._finish_act_two_segment()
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
	story.act_three_story_finished.disconnect(Callable(main, "_on_act_three_hunt_finished"))
	story._finish_act_three_segment()
	main._act_three_return_watchdog = 0.0
	main._process(0.5)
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

	# A completed Harry chapter should not strand the campaign in an empty city:
	# the next completed city event must launch the old-church chapter.
	main._act_two_progress = 3
	main._act_two_events_completed = 2
	main._act_three_started = false
	main._act_three_campaign_complete = false
	main._act_three_events_completed = 0
	main._on_city_event_completed("TEST: NEXT CITY CLUE", 100, "TEST HEADLINE")
	if main._pending_city_story_part != "church" or not is_equal_approx(main._pending_city_story_timer, 5.0) or main._act_two_segment_active:
		_fail("The church chapter must be queued five seconds after the city event, not launched instantly.")
		return
	if is_instance_valid(main._street_story):
		_fail("The city must remain playable during the five-second lead-in to the church.")
		return
	main._process(4.9)
	if main._act_two_segment_active or main._pending_city_story_timer <= 0.0:
		_fail("The church chapter must not start before the five-second delay expires.")
		return
	main._process(0.2)
	if not main._act_two_segment_active or main._act_two_part != "church":
		_fail("The church chapter should start once its five-second lead-in expires.")
		return
	if not is_instance_valid(main._street_story) or main._street_story._stage != main._street_story.Stage.ACT_TWO_CHURCH:
		_fail("The delayed post-Harry story must open on the old-church sequence.")
		return
	# Recovery must also recreate a missing player node instead of presenting a background-only city.
	if is_instance_valid(main.player):
		main.player.queue_free()
	await get_tree().process_frame
	main.player = null
	main._restore_interactive_city_state()
	await get_tree().process_frame
	if not is_instance_valid(main.player) or main.player.get_parent() != main or not main.player.is_visible_in_tree():
		_fail("City recovery must recreate Spider-Man if a previous story handoff dropped the player node.")
		return
	if not is_instance_valid(main.player) or main.player.get_parent() != main or not main.player.is_visible_in_tree():
		_fail("Player recreation recovery: Spider-Man must exist under Main and be visible in the scene tree.")
		return
	if not main.hud_layer.visible or not main.get_node("HUD/TopLeft").is_visible_in_tree() or not main.get_node("HUD/TopRight").is_visible_in_tree() or not main.get_node("HUD/TopCenter").is_visible_in_tree() or not main.get_node("HUD/ControlsHint").is_visible_in_tree():
		_fail("Player recreation recovery: the complete HUD CanvasLayer must be visible after return.")
		return
	if not main.camera.enabled or not main.camera.is_current():
		_fail("Player recreation recovery: the city camera must be active after return.")
		return
	if main.get_tree().paused or Engine.time_scale != 1.0:
		_fail("Player recreation recovery: pause/time-scale state must be reset after return.")
		return

	print("CITY RETURN RECOVERY TEST PASSED: city/player/HUD restoration, F10 sandbox isolation, story-input guard, delayed Harry-to-church handoff and Act III watchdog.")
	get_tree().quit(0)


func _advance_dialogue(story) -> void:
	var guard := 0
	while story._dialogue_active and guard < 40:
		story._advance_dialogue()
		guard += 1


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
