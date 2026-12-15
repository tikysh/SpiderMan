extends Node

const StoryScene := preload("res://scenes/story_sequence.tscn")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var story := StoryScene.instantiate() as Control
	add_child(story)
	await get_tree().process_frame
	story.start_act_six_story("chase", true)

	if story.DEBUG_STAGE_LABELS.size() != 108 or story.DEBUG_STAGE_ORDER.size() != 108:
		_fail("F10 must expose 78 original stages and append 8 Act VI stages.")
		return
	if story.DEBUG_STAGE_ORDER[77] != story.Stage.ACT_FIVE_CARD or story.DEBUG_STAGE_ORDER[78] != story.Stage.ACT_SIX_ROOFTOP:
		_fail("Adding Act VI must not shift any of the original F10 story stage positions.")
		return
	if story._stage != story.Stage.ACT_SIX_ROOFTOP or not story._dialogue_active:
		_fail("Act VI must open on the rooftop scene after Act V.")
		return
	if story._act_six_choice != "chase" or not story._act_six_emitter_collected or not story._dialogue_full_text.contains("Спасатели подтвердили"):
		_fail("The Act V pursuit choice and collected emitter must carry into the Act VI opening.")
		return

	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_SIX_TRAVEL or not story._mission_label.visible:
		_fail("The rooftop conversation must hand off into a playable trip to K-7.")
		return
	story._act_six_travel_x = 1090.0
	_press_action(story, "move_right", 0.12)
	if not story._dialogue_active or not story._dialogue_full_text.contains("K-7"):
		_fail("Reaching the K-7 entrance must trigger the arrival scene.")
		return
	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_SIX_ARCHIVE or not story._mission_label.visible:
		_fail("The K-7 arrival must hand off into the playable auxiliary power restoration.")
		return

	# Restore the first cable relay, then jump the collapsed section before
	# reaching the two remaining relay panels.
	story._act_six_archive_x = 330.0
	_press_action(story, "web_shot")
	if story._act_six_archive_power_steps != 1:
		_fail("Peter should be able to web the first damaged archive power cable.")
		return
	story._act_six_archive_x = 480.0
	_press_action(story, "jump")
	_press_action(story, "move_right", 0.30)
	if not story._act_six_archive_blocked_crossed:
		_fail("The collapsed floor section must require and recognize a timed jump.")
		return
	story._act_six_archive_x = 735.0
	_press_action(story, "web_shot")
	story._act_six_archive_x = 1060.0
	_press_action(story, "web_shot")
	if story._stage != story.Stage.ACT_SIX_NORMAN or not story._dialogue_active:
		_fail("Restoring all three relay panels must unlock Norman's meeting.")
		return
	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_SIX_ECHO or not story._dialogue_active:
		_fail("Norman's confession must lead into the original ECHO recording.")
		return
	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_SIX_CALIBRATION_INTRO or not story._dialogue_active:
		_fail("The ECHO explanation must lead into Harry's resonator preparation.")
		return
	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_SIX_CALIBRATION or not story._mission_label.visible:
		_fail("Harry's explanation must open the interactive resonator calibration.")
		return

	for station_x in [320.0, 700.0, 1050.0]:
		story._act_six_calibration_x = station_x
		_press_action(story, "web_shot")
	if story._stage != story.Stage.ACT_SIX_CALIBRATION or story._act_six_calibration_step != 3 or not story._dialogue_active:
		_fail("The three calibration stations must complete a safe test pulse before the checkpoint.")
		return
	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_SIX_READY or story._dialogue_active:
		_fail("Part One must finish at the frequency-locked checkpoint, without removing the power limiter.")
		return
	if not story._dialogue_full_text.contains("ОГРАНИЧИТЕЛЬ МОЩНОСТИ ОСТАЁТСЯ УСТАНОВЛЕННЫМ"):
		_fail("The calibration checkpoint must confirm that the safety limiter remains installed.")
		return
	_press_action(story, "confirm")
	if story._stage != story.Stage.ACT_SIX_RESPONSE or not story._act_six_part_two_mode or not story._dialogue_active:
		_fail("Confirming the frequency-locked checkpoint must continue directly into the new Act VI response scene.")
		return

	story.queue_free()
	await get_tree().process_frame
	print("ACT VI PART ONE TEST PASSED: Act V branch handoff, K-7 traversal, webbed power relays, collapse jump, Norman/ECHO dialogue and safe resonator calibration.")
	get_tree().quit(0)


func _advance_dialogue(story) -> void:
	var guard := 0
	var source_stage = story._stage
	while story._dialogue_active and story._stage == source_stage and guard < 80:
		story._advance_dialogue()
		guard += 1


func _press_action(story, action_name: String, delta: float = 0.02) -> void:
	Input.action_press(action_name)
	story._process(delta)
	Input.action_release(action_name)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
