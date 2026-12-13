extends Node

const StorySequenceScene := preload("res://scenes/story_sequence.tscn")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var story := StorySequenceScene.instantiate()
	add_child(story)
	await get_tree().process_frame

	if story.DEBUG_STAGE_LABELS.size() != 47:
		_fail("The developer picker should list all 47 story stages.")
		return

	story.start_act_two_story("home")
	if story._stage != story.Stage.ACT_TWO_HOME or not story._dialogue_active:
		_fail("Act II should open with Peter confronting his guilt and the symbiote.")
		return
	if story._dialogue_lines.size() < 5:
		_fail("The apartment scene should contain the full Peter/Venom exchange.")
		return

	story.start_act_two_story("eddie")
	if story._stage != story.Stage.ACT_TWO_EDDIE or not story._dialogue_active:
		_fail("Eddie's investigation should be a playable story-sequence segment.")
		return

	story.start_act_two_story("harry")
	if story._stage != story.Stage.ACT_TWO_HARRY or not story._dialogue_active:
		_fail("Harry's confrontation should be a playable story-sequence segment.")
		return

	story.start_act_two_story("church")
	if story._stage != story.Stage.ACT_TWO_CHURCH or not story._dialogue_active:
		_fail("The church sequence should begin with the acoustic weakness reveal.")
		return
	if story._dialogue_after != story.Stage.ACT_TWO_BELL_PROMPT:
		_fail("The church dialogue should lead into an interactive bell strike.")
		return

	story._enter_stage(story.Stage.ACT_TWO_BELL_PROMPT)
	if not story._stealth_hint_label.visible or not story._stealth_hint_label.text.contains("УДАРИТЬ ПО КОЛОКОЛУ"):
		_fail("The player should receive a clear interactive bell prompt.")
		return
	story._enter_stage(story.Stage.ACT_TWO_BELL_RING)
	story._enter_stage(story.Stage.ACT_TWO_SYMBIOTE_ESCAPE)
	story._enter_stage(story.Stage.ACT_TWO_VENOM_BIRTH)
	if not story._dialogue_active or story._dialogue_lines.size() < 5:
		_fail("Eddie and the symbiote should meet in the Venom birth scene.")
		return
	story._enter_stage(story.Stage.ACT_TWO_CARD)
	if not story._dialogue_full_text.contains("РОЖДЕНИЕ ВЕНОМА"):
		_fail("The Act II finale card should reveal Venom's birth.")
		return

	print("ACT TWO STORY TEST PASSED: Peter's guilt, Eddie's investigation, Harry confrontation, church bell and Venom birth.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
