extends Node

const StoryScene := preload("res://scenes/story_sequence.tscn")

func _ready() -> void:
	call_deferred("_run_test")

func _run_test() -> void:
	var story := StoryScene.instantiate() as Control
	add_child(story)
	await get_tree().process_frame
	if story.DEBUG_STAGE_LABELS.size() != 153 or story.DEBUG_STAGE_ORDER.size() != 153:
		_fail("Act VII must append six F9 checkpoints without removing the earlier 102.")
		return
	if story.DEBUG_STAGE_ORDER[94] != story.Stage.ACT_SIX_LIMITER or story.DEBUG_STAGE_ORDER[101] != story.Stage.ACT_SIX_FINAL_CARD:
		_fail("The previous Act VI debug indexes must stay unchanged.")
		return
	var checkpoints := [
		["opening", story.Stage.ACT_SEVEN_OPENING],
		["investigation", story.Stage.ACT_SEVEN_INVESTIGATION],
		["countermeasure", story.Stage.ACT_SEVEN_COUNTERMEASURE],
		["boss_gate", story.Stage.ACT_SEVEN_BOSS_GATE],
		["epilogue", story.Stage.ACT_SEVEN_EPILOGUE]
	]
	for checkpoint in checkpoints:
		story.start_act_seven_story(checkpoint[0])
		if story._stage != checkpoint[1]:
			_fail("The Act VII story part did not enter the expected checkpoint: %s." % checkpoint[0])
			return
		if story._dialogue_lines.is_empty():
			_fail("Every Act VII story checkpoint must have authored dialogue: %s." % checkpoint[0])
			return
	if not story.has_signal("act_seven_story_finished") or not story.has_signal("act_seven_boss_requested"):
		_fail("Act VII story must expose explicit campaign handoff signals.")
		return
	print("ACT VII STORY TEST PASSED: six appended developer stages, Act VI index stability and all five narrative segments.")
	get_tree().quit(0)

func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
