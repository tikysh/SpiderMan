extends Node

const StorySequenceScene := preload("res://scenes/story_sequence.tscn")

var _act_two_finish_count := 0
var _bugle_finish_count := 0


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var story := StorySequenceScene.instantiate()
	add_child(story)
	await get_tree().process_frame
	story.act_two_story_finished.connect(_on_act_two_story_finished)
	story.venom_bugle_story_finished.connect(_on_bugle_story_finished)

	if story.DEBUG_STAGE_LABELS.size() != 58:
		_fail("The developer picker should list all 58 story stages.")
		return

	story.start_act_two_story("home")
	if story._stage != story.Stage.ACT_TWO_HOME or not story._dialogue_active:
		_fail("Act II should open with Peter confronting his guilt and the symbiote.")
		return
	if story._dialogue_lines.size() < 5:
		_fail("The apartment scene should contain the full Peter/Venom exchange.")
		return
	var home_line_count: int = story._dialogue_lines.size()
	Input.action_press("confirm")
	story._process(0.016)
	Input.action_release("confirm")
	if story._dialogue_label.visible_characters != story._dialogue_full_text.length():
		_fail("The first Enter press should reveal the whole dialogue line.")
		return
	Input.action_press("confirm")
	story._process(0.016)
	Input.action_release("confirm")
	if story._dialogue_index != 1:
		_fail("A second Enter press should advance after instant text reveal.")
		return
	for i in range(home_line_count - 1):
		story._advance_dialogue()
	if _act_two_finish_count != 0 or story._stage != story.Stage.ACT_TWO_CARD or not story._return_city_button.visible:
		_fail("Peter's home scene should end on a visible Act II return card.")
		return
	Input.action_press("confirm")
	story._process(0.016)
	Input.action_release("confirm")
	if _act_two_finish_count != 1:
		_fail("The Peter/Venom return card should return to the city with Enter.")
		return

	story.start_act_two_story("eddie")
	if story._stage != story.Stage.ACT_TWO_EDDIE or not story._dialogue_active:
		_fail("Eddie's investigation should be a playable story-sequence segment.")
		return
	var eddie_line_count: int = story._dialogue_lines.size()
	for i in range(eddie_line_count):
		story._advance_dialogue()
	if _act_two_finish_count != 1 or story._stage != story.Stage.ACT_TWO_CARD or not story._return_city_button.visible:
		_fail("Eddie's investigation should end on a visible Act II return card.")
		return
	await _click_return_button(story)
	if _act_two_finish_count != 2:
		_fail("Eddie's investigation should return to the city with the return button.")
		return

	story.start_act_two_story("harry")
	if story._stage != story.Stage.ACT_TWO_HARRY or not story._dialogue_active:
		_fail("Harry's confrontation should be a playable story-sequence segment.")
		return
	var harry_line_count: int = story._dialogue_lines.size()
	for i in range(harry_line_count):
		story._advance_dialogue()
	if _act_two_finish_count != 2 or story._stage != story.Stage.ACT_TWO_CARD or not story._return_city_button.visible:
		_fail("Harry's confrontation should end on a visible Act II return card.")
		return
	var enter_harry := InputEventKey.new()
	enter_harry.keycode = KEY_ENTER
	enter_harry.pressed = true
	story._input(enter_harry)
	if _act_two_finish_count != 3:
		_fail("Harry's conversation should return to the city with Enter.")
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
	var birth_line_count: int = story._dialogue_lines.size()
	for i in range(birth_line_count):
		story._advance_dialogue()
	if story._stage != story.Stage.ACT_TWO_CARD or _act_two_finish_count != 3:
		_fail("The Act II finale card should appear once, only after Venom's birth.")
		return
	if not story._dialogue_full_text.contains("РОЖДЕНИЕ ВЕНОМА"):
		_fail("The Act II finale card should reveal Venom's birth.")
		return
	Input.action_press("attack")
	story._process(0.016)
	Input.action_release("attack")
	if _act_two_finish_count != 4:
		_fail("The final Act II card should be skippable with the attack input / left mouse click.")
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

	story._enter_stage(story.Stage.BUGLE_EXIT)
	Input.action_press("attack")
	story._process(0.016)
	Input.action_release("attack")
	if _bugle_finish_count != 1:
		_fail("The Daily Bugle exit should be skippable with J / left click.")
		return

	print("ACT II / III STORY TEST PASSED: dialogue input, skippable Bugle exit, Eddie's trail, staged Venom birth and first hunt.")
	get_tree().quit(0)


func _on_act_two_story_finished() -> void:
	_act_two_finish_count += 1


func _on_bugle_story_finished() -> void:
	_bugle_finish_count += 1


func _click_return_button(story) -> void:
	await get_tree().process_frame
	var button: Button = story._return_city_button
	var center: Vector2 = button.get_global_rect().get_center()
	var pressed := InputEventMouseButton.new()
	pressed.button_index = MOUSE_BUTTON_LEFT
	pressed.pressed = true
	pressed.position = center
	pressed.global_position = center
	story.get_viewport().push_input(pressed)
	await get_tree().process_frame
	var released := InputEventMouseButton.new()
	released.button_index = MOUSE_BUTTON_LEFT
	released.pressed = false
	released.position = center
	released.global_position = center
	story.get_viewport().push_input(released)
	await get_tree().process_frame


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
