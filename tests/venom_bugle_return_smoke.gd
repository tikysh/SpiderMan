extends Node

const StorySequenceScene := preload("res://scenes/story_sequence.tscn")

var _finish_count := 0


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var story = StorySequenceScene.instantiate()
	add_child(story)
	await get_tree().process_frame
	story.venom_bugle_story_finished.connect(_on_bugle_finished)

	story.start_venom_bugle_story()
	if story._stage != story.Stage.VENOM_LAST_STAND or not story._dialogue_active:
		_fail("The pre-Bugle Venom scene did not start.")
		return
	for i in range(story._dialogue_lines.size()):
		story._advance_dialogue()
	if story._stage != story.Stage.VENOM_PROMPT:
		_fail("The Venom moral choice should lead into the kill prompt.")
		return

	story._enter_stage(story.Stage.VENOM_KILL)
	story._process(1.7)
	if story._stage != story.Stage.VENOM_REALIZATION or not story._dialogue_active:
		_fail("The Venom aftermath should lead into Peter's realization.")
		return
	for i in range(story._dialogue_lines.size()):
		story._advance_dialogue()
	if story._stage != story.Stage.BUGLE_ENTRY:
		_fail("Peter should enter the Daily Bugle after his realization.")
		return

	story._process(2.9)
	if story._stage != story.Stage.BUGLE_SCENE or not story._dialogue_active:
		_fail("The Bugle conversation should begin after the entrance beat.")
		return
	for i in range(story._dialogue_lines.size()):
		story._advance_dialogue()
	if story._stage != story.Stage.BUGLE_EXIT:
		_fail("Finishing Jameson's conversation should advance to the exit scene.")
		return
	if story._prompt_label.text.find("ВЕРНУТЬСЯ В ГОРОД") < 0 or not story._dialogue_panel.visible or not story._return_city_button.visible:
		_fail("The Bugle exit should show a visible return prompt and a working return button.")
		return

	story._process(3.21)
	if _finish_count != 1:
		_fail("The Bugle exit must reliably emit the city-return signal.")
		return
	story._process(5.0)
	if _finish_count != 1:
		_fail("The Bugle exit signal must be one-shot.")
		return

	story._venom_bugle_finished_emitted = false
	story._enter_stage(story.Stage.BUGLE_EXIT)
	await _click_return_button(story)
	if _finish_count != 2:
		_fail("A real GUI click on the visible return button should leave the Bugle.")
		return

	story._venom_bugle_finished_emitted = false
	story._enter_stage(story.Stage.BUGLE_EXIT)
	var enter := InputEventKey.new()
	enter.keycode = KEY_ENTER
	enter.pressed = true
	story._input(enter)
	if _finish_count != 3:
		_fail("Enter should immediately return to the city.")
		return

	story._venom_bugle_finished_emitted = false
	story._enter_stage(story.Stage.BUGLE_EXIT)
	await _click_return_button(story)
	if _finish_count != 4:
		_fail("The return button should continue receiving real GUI clicks after re-entry.")
		return

	print("VENOM / DAILY BUGLE RETURN TEST PASSED: full story route, timer, keyboard and real GUI button clicks.")
	get_tree().quit(0)


func _on_bugle_finished() -> void:
	_finish_count += 1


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
