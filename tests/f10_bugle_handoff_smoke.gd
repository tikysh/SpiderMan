extends Node

const MainScene := preload("res://scenes/main.tscn")
const StorySequenceScene := preload("res://scenes/story_sequence.tscn")
const StorySequenceScript := preload("res://scripts/story_sequence.gd")

var _picked_act_eight_debug_episode := -1
var _picked_act_nine_debug_episode := -1


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	# The F10 control must expose and map every entry in the complete story catalogue.
	var picker_story = StorySequenceScene.instantiate()
	add_child(picker_story)
	await get_tree().process_frame
	picker_story.act_eight_episode_requested.connect(_on_act_eight_episode_requested)
	picker_story.act_nine_episode_requested.connect(_on_act_nine_episode_requested)
	if picker_story.DEBUG_STAGE_LABELS.size() != 153 or picker_story.DEBUG_STAGE_ORDER.size() != 153:
		_fail("The F10 catalogue must contain all 153 labels and stages.")
		return
	if picker_story._debug_stage_picker.get_item_count() != 153:
		_fail("The visible F10 list must contain all 153 selectable items.")
		return
	if picker_story._debug_stage_picker.get_item_text(37) != "38 · Питер покидает редакцию":
		_fail("F10 index 38 must remain the Daily Bugle departure stage.")
		return
	if picker_story._debug_stage_picker.get_item_text(38) != "39 · После Bugle / квартира Питера":
		_fail("The first stage after the Bugle must be present directly below it.")
		return
	for index in range(picker_story.DEBUG_STAGE_ORDER.size()):
		picker_story.open_developer_panel()
		picker_story._debug_stage_picker.select(index)
		_picked_act_eight_debug_episode = -1
		_picked_act_nine_debug_episode = -1
		picker_story._on_debug_jump_pressed()
		var selected_stage: int = int(picker_story.DEBUG_STAGE_ORDER[index])
		if selected_stage >= StorySequenceScript.Stage.ACT_EIGHT_EPISODE_01 and selected_stage <= StorySequenceScript.Stage.ACT_EIGHT_EPISODE_25:
			var expected_episode := selected_stage - int(StorySequenceScript.Stage.ACT_EIGHT_EPISODE_01)
			if _picked_act_eight_debug_episode != expected_episode:
				_fail("F10 Act VIII entry %d did not emit the matching episode index." % (index + 1))
				return
		elif selected_stage >= StorySequenceScript.Stage.ACT_NINE_EPISODE_01 and selected_stage <= StorySequenceScript.Stage.ACT_NINE_EPISODE_20:
			var expected_act_nine_episode := selected_stage - int(StorySequenceScript.Stage.ACT_NINE_EPISODE_01)
			if _picked_act_nine_debug_episode != expected_act_nine_episode:
				_fail("F10 Act IX entry %d did not emit the matching episode index." % (index + 1))
				return
		elif picker_story._stage != selected_stage:
			_fail("F10 stage %d did not map to the expected story stage." % (index + 1))
			return
		if picker_story._debug_panel.visible:
			_fail("Selecting a later story stage must close the F10 panel cleanly.")
			return
	picker_story.queue_free()
	await get_tree().process_frame

	# The F10 preview of BUGLE_EXIT must finish its story session and restore the city.
	var main = MainScene.instantiate()
	add_child(main)
	await get_tree().process_frame
	main._start_with_hero("spider_man")
	await get_tree().process_frame
	main._activate_open_world()
	var bugle_screen := main.street_art.get_node_or_null("DailyBugleBroadcast") as Sprite2D
	if bugle_screen == null or bugle_screen.texture == null:
		_fail("The main-city Daily Bugle must display the authored Jameson broadcast Sprite2D.")
		return
	if bugle_screen.texture.get_width() != 276 or bugle_screen.texture.get_height() != 155:
		_fail("The Daily Bugle broadcast texture must fit the 16:9 TV screen cleanly.")
		return
	if bugle_screen.get_parent() != main.street_art or bugle_screen.z_index <= 0:
		_fail("The broadcast screen must be a world-space child layered over the StreetArt facade.")
		return
	var bugle_masthead := main.street_art.get_node_or_null("DailyBugleBroadcast/BugleMasthead") as Label
	var jameson_nameplate := main.street_art.get_node_or_null("DailyBugleBroadcast/JamesonNameplate") as Label
	if bugle_masthead == null or bugle_masthead.text != "DAILY\nBUGLE":
		_fail("The Daily Bugle broadcast must show its masthead over the studio image.")
		return
	if jameson_nameplate == null or jameson_nameplate.text != "ДЖЕЙ ДЖЕЙ ДЖЕЙ":
		_fail("The Daily Bugle broadcast must show Jameson’s lower-third nameplate.")
		return
	var face_anim := bugle_screen.get_node_or_null("BroadcastFaceAnimation") as Node2D
	if face_anim == null or not face_anim.has_method("get_animation_probe"):
		_fail("Jameson must have a live mouth-and-eye animation overlay.")
		return
	face_anim.set("_clock", 0.63)
	face_anim.call("_process", 0.0)
	var face_probe: Dictionary = face_anim.call("get_animation_probe")
	if float(face_probe.get("mouth_open_amount", 0.0)) <= 0.0 or Vector2(face_probe.get("eye_look_offset", Vector2.ZERO)).length() < 0.5:
		_fail("Jameson’s mouth and eye direction must animate instead of staying as a still portrait.")
		return
	face_anim.set("_clock", 4.25)
	face_anim.call("_process", 0.0)
	face_probe = face_anim.call("get_animation_probe")
	if float(face_probe.get("blink_amount", 0.0)) < 0.95:
		_fail("Jameson’s broadcast portrait must include a blink animation.")
		return
	var billboard_rect: Rect2 = main.street_art.call("get_daily_bugle_billboard_world_rect")
	var initial_view_size: Vector2 = main.get_viewport_rect().size / main.camera.zoom
	var initial_view := Rect2(main.camera.get_screen_center_position() - initial_view_size * 0.5, initial_view_size)
	if not initial_view.encloses(billboard_rect):
		_fail("The Daily Bugle media facade must be visible in the opening main-city camera view.")
		return
	if billboard_rect.position.x < 715.0 or billboard_rect.end.x > 1080.0 or billboard_rect.position.y < 158.0 or billboard_rect.end.y > 568.0:
		_fail("The Daily Bugle screen must be anchored to the third foreground building, not to the HUD.")
		return
	if main.street_art is CanvasLayer:
		_fail("The Daily Bugle must stay in world-space StreetArt rather than becoming a screen overlay.")
		return
	main._open_openworld_debug_panel()
	var preview = main._street_story
	if not is_instance_valid(preview) or preview._debug_stage_picker.get_item_count() != 153:
		_fail("The world F10 preview must display all 153 story stages.")
		return
	preview._debug_stage_picker.select(37)
	preview._on_debug_jump_pressed()
	if preview._stage != preview.Stage.BUGLE_EXIT or not preview._return_city_button.visible:
		_fail("The F10 Daily Bugle departure must initialize its visible return card.")
		return
	preview._process(3.3)
	await get_tree().process_frame
	if main._debug_story_preview or is_instance_valid(main._street_story):
		_fail("The F10 Daily Bugle departure must close the preview instead of leaving the player inside Bugle.")
		return
	_assert_city_restored(main, "F10 Daily Bugle exit")
	# Picking the Bugle stage in F10 also jumps the campaign past the Bugle, so
	# the returned city has its events switched on and Act II scheduled.
	if not main._city_events._enabled or not main._first_venom_scene_done or not main._act_two_intro_pending or main._first_venom_scene_started:
		_fail("Picking the Daily Bugle stage through F10 must fast-forward the campaign past the Bugle.")
		return

	# Reopen F10 and verify the first chapter after Bugle remains directly playable.
	main._open_openworld_debug_panel()
	preview = main._street_story
	preview._debug_stage_picker.select(38)
	preview._on_debug_jump_pressed()
	if preview._stage != preview.Stage.ACT_TWO_HOME or not preview._dialogue_active:
		_fail("The first post-Bugle story, Peter at home, must be launchable from F10.")
		return
	_advance_dialogue(preview)
	if preview._stage != preview.Stage.ACT_TWO_CARD or not preview._dialogue_full_text.contains("Питер признаёт"):
		_fail("The post-Bugle home chapter must reach its own Act II return card.")
		return
	preview._return_city_button.emit_signal("pressed")
	await get_tree().process_frame
	if main._debug_story_preview or is_instance_valid(main._street_story):
		_fail("Returning from the post-Bugle F10 chapter must restore the city.")
		return
	_assert_city_restored(main, "F10 post-Bugle chapter")

	# Arbitrary F10 scenes that have no natural story card must still be escapable.
	main._open_openworld_debug_panel()
	preview = main._street_story
	preview._debug_stage_picker.select(9) # STEALTH has no normal return card.
	preview._on_debug_jump_pressed()
	if preview._stage != preview.Stage.STEALTH or not preview._debug_exit_button.visible:
		_fail("Every F10-selected scene must expose a persistent return-to-city button.")
		return
	preview._debug_exit_button.emit_signal("pressed")
	await get_tree().process_frame
	if main._debug_story_preview or is_instance_valid(main._street_story):
		_fail("The persistent F10 exit button must close any selected story scene.")
		return
	_assert_city_restored(main, "F10 arbitrary scene exit")

	main._open_openworld_debug_panel()
	preview = main._street_story
	preview._debug_stage_picker.select(9)
	preview._on_debug_jump_pressed()
	var f10_exit := InputEventKey.new()
	f10_exit.keycode = KEY_F10
	f10_exit.pressed = true
	main._input(f10_exit)
	await get_tree().process_frame
	if main._debug_story_preview or is_instance_valid(main._street_story):
		_fail("F10 must return directly to the playable city from any selected scene.")
		return
	_assert_city_restored(main, "F10 keyboard scene exit")

	# The picker jump fast-forwarded the campaign past the Bugle; rewind that
	# milestone so the live Daily Bugle route below still runs from scratch.
	main._first_venom_scene_done = false
	main._act_two_intro_pending = false
	main._act_two_intro_timer = 0.0
	main._city_events.set_enabled(false)
	# Run the actual game callback and entire Daily Bugle route, not a fake story node.
	var thug = main.ThugScene.instantiate()
	thug.target_player = main.player
	thug.global_position = main.player.global_position + Vector2(140.0, 0.0)
	main.add_child(thug)
	await get_tree().process_frame
	main._start_first_venom_scene()
	var live_story = main._street_story
	if not is_instance_valid(live_story) or not main._first_venom_scene_started:
		_fail("The real first-Venom sequence must start from a live city enemy.")
		return
	_advance_dialogue(live_story)
	if live_story._stage != live_story.Stage.VENOM_PROMPT:
		_fail("The first-Venom confrontation must reach the player choice.")
		return
	live_story._enter_stage(live_story.Stage.VENOM_KILL)
	live_story._process(1.7)
	if live_story._stage != live_story.Stage.VENOM_REALIZATION or not live_story._dialogue_active:
		_fail("The first-Venom choice must lead into Peter's realization scene.")
		return
	_advance_dialogue(live_story)
	if live_story._stage != live_story.Stage.BUGLE_ENTRY:
		_fail("Peter must leave the alley and arrive at the Daily Bugle.")
		return
	live_story._process(2.9)
	if live_story._stage != live_story.Stage.BUGLE_SCENE or not live_story._dialogue_active:
		_fail("Jameson and Eddie's Daily Bugle conversation must start.")
		return
	_advance_dialogue(live_story)
	if live_story._stage != live_story.Stage.BUGLE_EXIT or not live_story._return_city_button.visible:
		_fail("Peter must reach the Daily Bugle departure card with a visible return button.")
		return
	# This is the exact timer-based exit used during ordinary play.
	live_story._process(3.3)
	await get_tree().process_frame
	if main._first_venom_scene_started or not main._first_venom_scene_done:
		_fail("The real Daily Bugle route must hand control back to Main exactly once.")
		return
	if is_instance_valid(main._street_story):
		_fail("The real Daily Bugle story node must be removed after the timed handoff.")
		return
	_assert_city_restored(main, "Real Daily Bugle exit")
	if not main._open_world_active or not main._city_events._enabled:
		_fail("The real Daily Bugle exit must restore open-world city events.")
		return
	if not main._act_two_intro_pending or main._act_two_intro_timer < 20.0:
		_fail("The first Act II intro must be scheduled after the Bugle city handoff.")
		return

	# Verify the delayed home scene no longer strands the campaign after Bugle.
	main._process(23.9)
	if main._act_two_segment_active:
		_fail("The post-Bugle free-roam interval must not launch Act II early.")
		return
	main._process(0.2)
	if not main._act_two_segment_active or main._act_two_part != "home":
		_fail("After the Bugle city interval, Act II must begin with Peter at home.")
		return
	if not is_instance_valid(main._street_story) or main._street_story._stage != main._street_story.Stage.ACT_TWO_HOME:
		_fail("The scheduled post-Bugle story must open the correct home scene.")
		return

	main.queue_free()
	await get_tree().process_frame
	print("F10 / BUGLE HANDOFF TEST PASSED: all 153 picker entries individually selected, including all 25 Act VIII and 20 Act IX episode signals, post-Bugle Act II scene, F10 Bugle return, full live Venom-to-Bugle sequence, city/player/HUD restoration and delayed Act II start.")
	get_tree().quit(0)


func _advance_dialogue(story) -> void:
	var guard := 0
	while story._dialogue_active and guard < 60:
		story._advance_dialogue()
		guard += 1


func _assert_city_restored(main, context: String) -> void:
	if not is_instance_valid(main.player) or main.player.get_parent() != main or not main.player.is_visible_in_tree():
		_fail("%s: Spider-Man must be alive, attached to Main and visible." % context)
		return
	if not main.player.is_processing() or not main.player.is_physics_processing() or not main.player.is_processing_input():
		_fail("%s: Spider-Man must have gameplay, physics and input processing enabled." % context)
		return
	if not main.hud_layer.visible or not main.get_node("HUD/TopLeft").is_visible_in_tree() or not main.get_node("HUD/TopRight").is_visible_in_tree() or not main.get_node("HUD/TopCenter").is_visible_in_tree() or not main.get_node("HUD/ControlsHint").is_visible_in_tree():
		_fail("%s: all city HUD layers must be visible." % context)
		return
	if not main.camera.enabled or not main.camera.is_current():
		_fail("%s: the city camera must be enabled and current." % context)
		return
	if main.get_tree().paused or Engine.time_scale != 1.0:
		_fail("%s: pause and time scale must be reset." % context)
		return


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)


func _on_act_eight_episode_requested(episode_index: int) -> void:
	_picked_act_eight_debug_episode = episode_index


func _on_act_nine_episode_requested(episode_index: int) -> void:
	_picked_act_nine_debug_episode = episode_index
