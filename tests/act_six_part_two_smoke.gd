extends Node

const StoryScene := preload("res://scenes/story_sequence.tscn")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var story := StoryScene.instantiate() as Control
	var environment_modes: Array[String] = []
	story.act_six_environment_changed.connect(func(mode: String): environment_modes.append(mode))
	add_child(story)
	await get_tree().process_frame
	story.start_act_six_part_two("chase", true)

	if story.DEBUG_STAGE_LABELS.size() != 153 or story.DEBUG_STAGE_ORDER.size() != 153:
		_fail("The F10 catalogue must keep the original 86 entries, then 8 part-two and 8 finale stages.")
		return
	if story.DEBUG_STAGE_ORDER[85] != story.Stage.ACT_SIX_READY or story.DEBUG_STAGE_ORDER[86] != story.Stage.ACT_SIX_RESPONSE or story.DEBUG_STAGE_ORDER[94] != story.Stage.ACT_SIX_LIMITER or story.DEBUG_STAGE_ORDER[101] != story.Stage.ACT_SIX_FINAL_CARD:
		_fail("Part two must append after the existing Act VI checkpoint without shifting previous stages.")
		return
	if story._stage != story.Stage.ACT_SIX_RESPONSE or not story._dialogue_active:
		_fail("Part two must begin with the ECHO test response.")
		return
	if story._dialogue_index != 0 or not story._dialogue_full_text.contains("Что это было?"):
		_fail("Harry must open the short response exchange immediately after the ECHO test pulse.")
		return
	story._advance_dialogue()
	if story._dialogue_index != 1 or not story._dialogue_full_text.contains("Он услышал импульс"):
		_fail("Peter must explain that Venom heard the test pulse in the second line of the exchange.")
		return

	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_SIX_VENOM_ENTRY or not story._dialogue_active:
		_fail("The pulse response must lead into Venom breaking into the archive.")
		return
	if not story._dialogue_full_text.contains("Ты опять пытаешься отнять у нас всё"):
		_fail("Venom's first line must address Peter and keep the planned conflict.")
		return
	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_SIX_CHASE or not story._mission_label.visible:
		_fail("The Venom entrance must transition into the playable lower-level chase.")
		return
	if environment_modes.is_empty() or environment_modes[-1] != "chase":
		_fail("The lower-level chase must request its fixed world-space corridor environment.")
		return
	var chase_start_x := float(story._act_six_chase_x)
	Input.action_press("move_right")
	story._process_act_six_chase(0.25)
	Input.action_release("move_right")
	if float(story._act_six_chase_x) <= chase_start_x + 40.0:
		_fail("Peter must visibly move through the fixed corridor instead of remaining centered while scenery scrolls.")
		return
	story._act_six_chase_x = chase_start_x

	# Peter webs shut all three damaged blast doors behind him.
	for barrier_x in [390.0, 690.0, 990.0]:
		story._act_six_chase_x = barrier_x
		_press_action(story, "web_shot")
	if story._act_six_chase_barriers_closed != 3:
		_fail("The chase must let Peter web three blast doors closed behind him.")
		return
	story._act_six_chase_x = 1130.0
	story._process_act_six_chase(0.02)
	if story._stage != story.Stage.ACT_SIX_CHASE or not story._dialogue_active:
		_fail("Reaching the lower chamber with all three barriers closed must trigger Harry's radio exchange.")
		return
	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_SIX_BOSS_INTRO or not story._dialogue_active:
		_fail("The radio exchange must hand off into the destroyed resonance hall.")
		return
	if environment_modes[-1] != "arena":
		_fail("Venom's boss intro must switch to the dedicated K-7 arena environment.")
		return
	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_SIX_BOSS_FIGHT or story._final_venom_boss == null:
		_fail("The final resonance-hall encounter must use its own new Venom controller.")
		return
	if int(story._final_venom_boss.get("max_hp")) != 900:
		_fail("The new final boss must have its own health pool, independent of the two previous retreat fights.")
		return

	# Force three clear heavy hits through the controller's recovery window:
	# phase one changes into phase two, then the third threshold begins growth.
	story._final_venom_boss.call("force_hit_for_test", 150)
	story._final_venom_boss.call("force_hit_for_test", 150)
	if story._final_venom_boss.get("phase") != 2 or story._act_six_boss_phase != 2:
		_fail("The first health threshold must move the final fight into its faster second phase.")
		return
	story._final_venom_boss.call("force_hit_for_test", 150)
	if int(story._final_venom_boss.get("state")) != 12:
		_fail("The second health threshold must trigger the large third-form transformation.")
		return
	story._final_venom_boss.call("update", 4.5)
	if story._stage != story.Stage.ACT_SIX_NIGHTMARE or story._act_six_boss_phase != 3:
		_fail("The full transformation must enter the tentacle-filled third phase, not a game-over state.")
		return
	if environment_modes[-1] != "nightmare":
		_fail("The third boss phase must transition the world arena into symbiote overgrowth.")
		return

	story._process_act_six_nightmare(7.2)
	if story._stage != story.Stage.ACT_SIX_TRAPPED or not story._dialogue_active:
		_fail("The expanding mass must progressively remove the arena space and trap Peter.")
		return
	if story._act_six_boss_player_hp <= 0:
		_fail("Peter must survive the cliffhanger; part two must not end on a game-over state.")
		return
	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_SIX_PART_TWO_CARD or story._dialogue_active:
		_fail("The trapped-Peter scene must end on the part-two cliffhanger card.")
		return
	_press_action(story, "confirm")
	if not story._act_six_part_two_finished_emitted:
		_fail("Confirming the cliffhanger card must hand off to Main without pretending the story is finished.")
		return
	if environment_modes[-1] != "":
		_fail("Leaving the K-7 chapter must release its world-space environment cleanly.")
		return

	story.queue_free()
	await get_tree().process_frame
	print("ACT VI PART TWO TEST PASSED: ECHO response, Venom break-in, lower-level chase and webbed barriers, final Venom phase one/two, giant third-form transformation and trapped-Peter cliffhanger.")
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
