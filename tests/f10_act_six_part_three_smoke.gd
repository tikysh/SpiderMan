extends Node

const MainScene := preload("res://scenes/main.tscn")
const StoryScene := preload("res://scenes/story_sequence.tscn")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var main := MainScene.instantiate()
	add_child(main)
	await get_tree().process_frame
	main._start_with_hero("spider_man")
	await get_tree().process_frame
	main._activate_open_world()
	await get_tree().process_frame
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.queue_free()
	await get_tree().process_frame

	main._act_five_campaign_complete = true
	main._act_six_campaign_complete = false
	main._act_six_segment_active = true
	main._act_six_campaign_started = true
	main._act_six_active_part = "part_three"
	var live_story := StoryScene.instantiate() as Control
	main.hud_layer.add_child(live_story)
	main._street_story = live_story
	live_story.start_act_six_part_three()
	main.player.visible = false
	main.player.set_process(false)
	main.player.set_physics_process(false)
	main.player.set_process_input(false)
	main.get_node("HUD/TopLeft").visible = false
	main.get_node("HUD/TopRight").visible = false
	main.get_node("HUD/TopCenter").visible = false
	main.get_node("HUD/ControlsHint").visible = false

	main._open_openworld_debug_panel()
	if main._debug_paused_kind != "act_six" or not main._debug_story_preview:
		_fail("F10 must detect and pause the live Act VI campaign segment.")
		return
	var preview = main._street_story
	if preview._debug_stage_picker.get_item_count() != 102:
		_fail("F10 must list all 102 Act VI and earlier story checkpoints.")
		return
	var limiter_index: int = preview.DEBUG_STAGE_ORDER.find(preview.Stage.ACT_SIX_LIMITER)
	if limiter_index < 0:
		_fail("The limiter scene must be available as a developer checkpoint.")
		return
	preview._debug_stage_picker.select(limiter_index)
	preview._on_debug_jump_pressed()
	if preview._stage != preview.Stage.ACT_SIX_LIMITER:
		_fail("F10 must be able to jump directly to the finale checkpoint.")

	_press_key(KEY_F10)
	await get_tree().process_frame
	if main._debug_story_preview or is_instance_valid(main._street_story):
		_fail("F10 must exit the isolated preview without leaving its overlay attached.")
		return
	if not main._act_six_intro_pending or not main._act_six_resume_part_three:
		_fail("Leaving F10 during Act VI part three must re-arm that exact part.")
		return
	_assert_city(main)

	main._act_six_intro_timer = 0.0
	main._process(0.02)
	if not main._act_six_segment_active or main._act_six_active_part != "part_three":
		_fail("The campaign must resume in part three after the F10 return.")
		return
	if not is_instance_valid(main._street_story) or main._street_story._stage != main._street_story.Stage.ACT_SIX_LIMITER:
		_fail("F10 must recreate the finale's opening checkpoint, not restart the city or Act VI opening.")
		return
	print("ACT VI F10 RESUME TEST PASSED: live campaign interruption, full 102-stage picker, city/HUD restoration and exact part-three re-arm.")
	get_tree().quit(0)


func _press_key(keycode: int) -> void:
	var key_event := InputEventKey.new()
	key_event.keycode = keycode
	key_event.physical_keycode = keycode
	key_event.pressed = true
	get_viewport().push_input(key_event)


func _assert_city(main) -> void:
	if not is_instance_valid(main.player) or not main.player.visible or not main.player.is_processing() or not main.player.is_physics_processing() or not main.player.is_processing_input():
		_fail("The same Peter instance must be playable again before the finale resumes.")
		return
	if not main.hud_layer.visible or not main.get_node("HUD/TopLeft").visible or not main.get_node("HUD/TopRight").visible or not main.get_node("HUD/TopCenter").visible:
		_fail("F10 must restore all city HUD layers before the campaign re-arms.")
		return
	if not main.camera.enabled or not main.camera.is_current() or not main._open_world_active:
		_fail("F10 must keep the same live city and camera active.")
		return
	if main.get_tree().paused or Engine.time_scale != 1.0:
		_fail("F10 must leave the city unpaused with normal time scale.")
		return


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
