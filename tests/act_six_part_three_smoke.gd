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
	story.start_act_six_part_three()

	if story.DEBUG_STAGE_LABELS.size() != 102 or story.DEBUG_STAGE_ORDER.size() != 102:
		_fail("The F10 catalogue must append all eight final Act VI stages without moving prior entries.")
		return
	if story.DEBUG_STAGE_ORDER[94] != story.Stage.ACT_SIX_LIMITER or story.DEBUG_STAGE_ORDER[101] != story.Stage.ACT_SIX_FINAL_CARD:
		_fail("The final eight debug entries must cover the limiter decision through the Act VI end card.")
		return
	if story._stage != story.Stage.ACT_SIX_LIMITER or story._dialogue_lines.size() != 4:
		_fail("Part three must begin with Harry's four-line warning about the safety limiter.")
		return
	if environment_modes.is_empty() or environment_modes[-1] != "nightmare":
		_fail("The finale must resume inside the transformed K-7 world arena.")
		return
	if not story._dialogue_full_text.contains("Ограничитель не просто так стоит"):
		_fail("Harry's limiter warning must be explicit.")
		return

	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_SIX_EDDIE_REVEAL or story._dialogue_lines.size() != 2:
		_fail("The safety warning must lead to the short final exchange with Eddie.")
		return
	if not story._dialogue_full_text.contains("Я... просто хотел, чтобы меня услышали"):
		_fail("Eddie must speak in his own voice before the resonator is activated.")
		return
	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_SIX_UNLOCK:
		_fail("The final exchange must lead into the close-up limiter-removal animation.")
		return

	story._process(3.40)
	if story._stage != story.Stage.ACT_SIX_IMPULSE or story._act_six_boss_player_hp != 1:
		_fail("Activating the tuned resonator must start the pulse and leave Peter at exactly 1 HP.")
		return
	story._process(1.50)
	if not story._act_six_symbiote_destroyed or story._final_venom_boss != null:
		_fail("The pulse must permanently remove the active Venom controller and mark the remains inert.")
		return
	story._process(2.40)
	if story._stage != story.Stage.ACT_SIX_AFTER_SILENCE or not story._dialogue_active:
		_fail("The flash must resolve into the quiet aftermath, not a game-over screen.")
		return
	if environment_modes[-1] != "":
		_fail("The destroyed Venom arena must release when the final aftermath begins.")
		return
	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_SIX_RESPONDERS:
		_fail("The aftermath must confirm no residual activity, Eddie alive and emergency services en route.")
		return
	if not str(story._dialogue_lines).contains("передаю всё следователям"):
		_fail("Norman must hand over the ECHO recording and Oscorp archives to investigators.")
		return
	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_SIX_HOSPITAL or story._dialogue_lines.size() != 13:
		_fail("The K-7 response scene must lead to the full hospital epilogue.")
		return
	if not story._dialogue_full_text.contains("Его состояние стабилизировалось"):
		_fail("The hospital epilogue must establish Eddie's recovery before custody.")
		return
	_advance_dialogue(story)
	if story._stage != story.Stage.ACT_SIX_FINAL_CARD or story._dialogue_active:
		_fail("The quiet hospital conversation must end on the final Act VI card.")
		return
	if not story._dialogue_full_text.contains("История Венома завершена"):
		_fail("The ending must close the symbiote story without teasing another threat.")
		return
	_press_action(story, "confirm")
	if not story._act_six_final_finished_emitted:
		_fail("The end card must signal the final campaign handoff.")
		return

	story.queue_free()
	await get_tree().process_frame
	print("ACT VI PART THREE TEST PASSED: limiter warning, Eddie's last words, resonator pulse, 1 HP survival, inert symbiote remains, K-7 responders, Norman's archive handover, Eddie's recovery and final hospital epilogue.")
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
