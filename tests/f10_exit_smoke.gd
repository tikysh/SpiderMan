extends Node

const MainScene := preload("res://scenes/main.tscn")

var main
var _saved_campaign := {}


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	main = MainScene.instantiate()
	add_child(main)
	await get_tree().process_frame
	main._start_with_hero("spider_man")
	await get_tree().process_frame
	main._activate_open_world()
	await get_tree().process_frame
	# Keep the sandbox test quiet: the wave enemies are not part of this check.
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.queue_free()
	await get_tree().process_frame
	# A queued campaign beat must survive every sandbox exit untouched.
	main._act_two_intro_pending = true
	main._act_two_intro_timer = 60.0
	main._pending_city_story_part = "church"
	main._pending_city_story_timer = 60.0
	main._city_events.set_enabled(false)
	_saved_campaign = _campaign_snapshot()

	# 1. Ordinary stage with a natural return card (Daily Bugle departure).
	main._open_openworld_debug_panel()
	var story = main._street_story
	if not is_instance_valid(story) or not main._debug_story_preview:
		_fail("F10 must open the developer story preview.")
		return
	story._debug_stage_picker.select(story.DEBUG_STAGE_ORDER.find(story.Stage.BUGLE_EXIT))
	story._on_debug_jump_pressed()
	if story._stage != story.Stage.BUGLE_EXIT or not story._return_city_button.visible:
		_fail("The ordinary Bugle stage must start with its return card.")
		return
	# F10 used to toggle the panel instead of leaving, so a picked stage trapped
	# the session. It must now always mean "return to the city".
	_press_key(KEY_F10)
	await get_tree().process_frame
	if main._debug_story_preview or is_instance_valid(main._street_story):
		_fail("F10 must leave an ordinary stage instead of reopening the picker.")
		return
	_assert_city("ordinary stage")
	_assert_campaign_unchanged("ordinary stage")

	# 2. Interactive stage (school corridor owns movement and never ends alone).
	main._open_openworld_debug_panel()
	story = main._street_story
	story._debug_stage_picker.select(story.DEBUG_STAGE_ORDER.find(story.Stage.SCHOOL_CORRIDOR))
	story._on_debug_jump_pressed()
	if story._stage != story.Stage.SCHOOL_CORRIDOR:
		_fail("The interactive school corridor stage must start from F10.")
		return
	var corridor_start: float = story._school_x
	Input.action_press("move_right")
	for step in range(3):
		story._process(0.2)
	Input.action_release("move_right")
	if story._school_x <= corridor_start:
		_fail("The interactive stage must respond to movement while the sandbox is open.")
		return
	_press_key(KEY_ESCAPE)
	await get_tree().process_frame
	if main._debug_story_preview or is_instance_valid(main._street_story):
		_fail("ESC must leave an interactive stage immediately.")
		return
	_assert_city("interactive stage")
	_assert_campaign_unchanged("interactive stage")

	# 3. Never-ending stage: the Venom order waits for a key press forever.
	main._open_openworld_debug_panel()
	story = main._street_story
	story._debug_stage_picker.select(story.DEBUG_STAGE_ORDER.find(story.Stage.VENOM_PROMPT))
	story._on_debug_jump_pressed()
	if story._stage != story.Stage.VENOM_PROMPT:
		_fail("The Venom order stage must start from F10.")
		return
	story._process(3.0)
	story._process(3.0)
	if story._stage != story.Stage.VENOM_PROMPT or not story.visible:
		_fail("The Venom order stage must stay waiting until the player answers.")
		return
	_press_key(KEY_F10)
	await get_tree().process_frame
	if main._debug_story_preview or is_instance_valid(main._street_story):
		_fail("F10 must abort a never-ending stage instead of opening the picker.")
		return
	_assert_city("never-ending stage")
	_assert_campaign_unchanged("never-ending stage")

	# 4. Venom gate: the story node is replaced by the boss arena, so only Main
	# can still handle the exit.
	main._open_openworld_debug_panel()
	story = main._street_story
	story._debug_stage_picker.select(story.DEBUG_STAGE_ORDER.find(story.Stage.ACT_THREE_BOSS_GATE))
	story._on_debug_jump_pressed()
	await get_tree().process_frame
	if not main._debug_boss_preview or not main._venom_boss_active or not is_instance_valid(main._venom_boss):
		_fail("The F10 Venom gate must start the boss sandbox.")
		return
	if is_instance_valid(main._street_story):
		_fail("The F10 Venom gate must hand the story overlay over to the boss arena.")
		return
	# A queued Act II intro must pause while this separate F10 boss sandbox is active.
	# Force its timer to expire; it must not start a campaign segment over the arena.
	var intro_timer_before_boss_preview := 0.1
	main._act_two_intro_pending = true
	main._act_two_intro_timer = intro_timer_before_boss_preview
	main._process(0.2)
	if not main._debug_boss_preview or not main._act_two_intro_pending or main._act_two_segment_active or not is_equal_approx(main._act_two_intro_timer, intro_timer_before_boss_preview):
		_fail("The Venom sandbox must pause the pending Act II intro timer without starting a campaign segment.")
		return
	main._act_two_intro_timer = 60.0
	var score_before: int = main.score
	_press_key(KEY_F10)
	await get_tree().process_frame
	if main._debug_boss_preview or main._venom_boss_active:
		_fail("F10 must abort the Venom boss sandbox.")
		return
	if is_instance_valid(main._venom_boss) or is_instance_valid(main._venom_harbor_backdrop):
		_fail("Aborting the F10 Venom sandbox must remove the arena and its backdrop.")
		return
	if main.score != score_before:
		_fail("Aborting the F10 Venom sandbox must not award campaign score.")
		return
	_assert_city("venom gate")
	# Picking a stage in the F10 list is a developer jump: the Act III gate
	# stage means Act II is complete and Act III is next. The jump must not
	# touch score or reputation.
	var advanced := _campaign_snapshot()
	if advanced["act_two_progress"] != 4 or advanced["act_two_events"] != 3 or advanced["act_three_started"] or advanced["queued_story"] != "":
		_fail("Picking the Act III gate in F10 must fast-forward the campaign to Act II complete.")
		return
	if advanced["score"] != _saved_campaign["score"] or advanced["city_reputation"] != _saved_campaign["city_reputation"]:
		_fail("The F10 campaign fast-forward must not change score or reputation.")
		return
	# The rest of the run continues from that new milestone.
	_saved_campaign = _campaign_snapshot()
	if not is_instance_valid(main._street_story) and main.hud_layer.get_node_or_null("WorldDeveloperPreview") != null:
		_fail("The F10 preview overlay must not remain attached to the HUD.")
		return

	# 5. A Peter who died inside the sandbox must come back playable, with
	# his unlocked suit and every live city actor pointing at the replacement.
	main.player.set_symbiote_mode(true)
	var return_test_enemy = load("res://scenes/thug.tscn").instantiate()
	return_test_enemy.global_position = Vector2(1250.0, 580.0)
	return_test_enemy.set("target_player", main.player)
	main.add_child(return_test_enemy)
	main._open_openworld_debug_panel()
	story = main._street_story
	story._debug_stage_picker.select(story.DEBUG_STAGE_ORDER.find(story.Stage.STEALTH))
	story._on_debug_jump_pressed()
	if story._stage != story.Stage.STEALTH:
		_fail("The stealth stage must start from F10.")
		return
	main.player.set("is_dead", true)
	main.player.hp = 0
	main._on_player_died()
	_press_key(KEY_F10)
	await get_tree().process_frame
	_assert_city("dead player exit")
	_assert_campaign_unchanged("dead player exit")
	if not bool(main.player.get("symbiote_suit")):
		_fail("Respawning from the F10 sandbox must preserve the unlocked symbiote suit.")
		return
	if is_instance_valid(main._city_events) and main._city_events.player != main.player:
		_fail("City events must target the replacement Peter after a sandbox death.")
		return
	if is_instance_valid(return_test_enemy) and return_test_enemy.get("target_player") != main.player:
		_fail("Restored city enemies must target the replacement Peter after a sandbox death.")
		return
	if main.game_over_panel.visible:
		_fail("Returning from F10 must not leave the game-over panel on screen.")
		return

	# 6. The stage picker stays reachable inside a scene (F9) and F10 still exits.
	main._open_openworld_debug_panel()
	story = main._street_story
	if story._debug_stage_picker.get_item_count() != 102:
		_fail("The F10 picker must expose all 102 stages after a return.")
		return
	story._debug_stage_picker.select(story.DEBUG_STAGE_ORDER.find(story.Stage.PLAZA))
	story._on_debug_jump_pressed()
	_press_key(KEY_F9)
	if not story._debug_panel.visible:
		_fail("F9 must reopen the stage list inside a selected scene.")
		return
	_press_key(KEY_F10)
	await get_tree().process_frame
	if main._debug_story_preview or is_instance_valid(main._street_story):
		_fail("F10 must exit even while the stage list is open.")
		return
	_assert_city("panel open exit")
	_assert_campaign_unchanged("panel open exit")

	print("F10 EXIT TEST PASSED: ordinary, interactive, never-ending, Venom-gate, dead-player and open-panel exits all restore the live city, Peter, HUD, camera and campaign timers.")
	get_tree().quit(0)


func _press_key(keycode: int) -> void:
	# Push the key through the real viewport so Godot's input propagation order
	# (StorySequence before Main) is exercised, not bypassed.
	var key_event := InputEventKey.new()
	key_event.keycode = keycode
	key_event.physical_keycode = keycode
	key_event.pressed = true
	get_viewport().push_input(key_event)


func _campaign_snapshot() -> Dictionary:
	return {
		"act_two_progress": int(main._act_two_progress),
		"act_two_events": int(main._act_two_events_completed),
		"act_three_started": bool(main._act_three_started),
		"act_three_events": int(main._act_three_events_completed),
		"act_three_complete": bool(main._act_three_campaign_complete),
		"act_two_intro_pending": bool(main._act_two_intro_pending),
		"queued_story": String(main._pending_city_story_part),
		"score": int(main.score),
		"city_reputation": int(main.city_reputation),
	}


func _assert_campaign_unchanged(context: String) -> void:
	var current := _campaign_snapshot()
	for key in _saved_campaign.keys():
		if current[key] != _saved_campaign[key]:
			_fail("%s: F10 must not change campaign progress (%s: %s != %s)." % [context, key, str(current[key]), str(_saved_campaign[key])])
			return


func _assert_city(context: String) -> void:
	if not is_instance_valid(main.player) or main.player.get_parent() != main or not main.player.is_visible_in_tree():
		_fail("%s: Spider-Man must exist under Main and be visible in the tree." % context)
		return
	if not main.player.is_processing() or not main.player.is_physics_processing() or not main.player.is_processing_input():
		_fail("%s: Spider-Man must get process, physics and input back." % context)
		return
	if bool(main.player.get("is_dead")):
		_fail("%s: Spider-Man must be alive after the sandbox exit." % context)
		return
	if not main.hud_layer.visible or not main.get_node("HUD/TopLeft").is_visible_in_tree() or not main.get_node("HUD/TopRight").is_visible_in_tree() or not main.get_node("HUD/TopCenter").is_visible_in_tree() or not main.get_node("HUD/ControlsHint").is_visible_in_tree():
		_fail("%s: the whole city HUD must be visible again." % context)
		return
	if not main.camera.enabled or not main.camera.is_current():
		_fail("%s: the city camera must be enabled and current." % context)
		return
	if main.get_tree().paused or Engine.time_scale != 1.0:
		_fail("%s: pause and time scale must be reset." % context)
		return
	if not main._open_world_active:
		_fail("%s: the open world must still be the active game mode." % context)
		return
	if not main.street_art.visible or not main.get_node("PizzaSign").visible or not main.get_node("TaxiPlatform").visible:
		_fail("%s: the existing city background and street props must be restored." % context)
		return
	if is_instance_valid(main._street_story):
		_fail("%s: no story overlay may stay attached after the exit." % context)
		return


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
