extends Node

const StorySequenceScene := preload("res://scenes/story_sequence.tscn")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var story := StorySequenceScene.instantiate()
	add_child(story)
	await get_tree().process_frame

	if story.DEBUG_STAGE_LABELS.size() != 51:
		_fail("The developer picker should list all 51 story stages.")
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
	if story._dialogue_active:
		_fail("Venom's birth should begin as an uninterrupted animated transformation.")
		return
	var first_phase: int = story._venom_transform_phase_at(0.2)
	var legs_phase: int = story._venom_transform_phase_at(2.0)
	var body_phase: int = story._venom_transform_phase_at(3.4)
	var mask_phase: int = story._venom_transform_phase_at(5.2)
	var reveal_phase: int = story._venom_transform_phase_at(7.2)
	if first_phase == legs_phase or legs_phase == body_phase or body_phase == mask_phase or mask_phase == reveal_phase:
		_fail("Eddie's transformation should have distinct staged body phases.")
		return
	story._process(7.9)
	if not story._dialogue_active or story._dialogue_lines.size() < 6 or not story._venom_birth_revealed:
		_fail("The full Venom form should be revealed before the dialogue starts.")
		return
	story._enter_stage(story.Stage.ACT_TWO_CARD)
	if not story._dialogue_full_text.contains("РОЖДЕНИЕ ВЕНОМА"):
		_fail("The Act II finale card should reveal Venom's birth.")
		return

	story.start_act_three_story()
	if story._stage != story.Stage.ACT_THREE_HUNT:
		_fail("Act III should open with Venom stalking Peter across the city.")
		return
	story._process(2.9)
	if not story._dialogue_active or story._dialogue_lines.size() < 4:
		_fail("The first Venom encounter should reveal how Eddie and the symbiote joined.")
		return
	for i in range(story._dialogue_lines.size()):
		story._advance_dialogue()
	if story._stage != story.Stage.ACT_THREE_AMBUSH:
		_fail("Venom should launch an interactive ambush after the reveal.")
		return
	story._ambush_dodged = true
	story._enter_stage(story.Stage.ACT_THREE_STANDOFF)
	story._process(3.2)
	if not story._dialogue_active or story._dialogue_lines.size() < 5:
		_fail("The ambush should lead into a dramatic first standoff.")
		return
	for i in range(story._dialogue_lines.size()):
		story._advance_dialogue()
	if story._stage != story.Stage.ACT_THREE_CARD or not story._dialogue_full_text.contains("АКТ III"):
		_fail("The cinematic should lead into the Act III: Hunt title card.")
		return

	print("ACT II / III STORY TEST PASSED: Eddie's trail to the church, staged Venom birth, first hunt, dodge and standoff.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
