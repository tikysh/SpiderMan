extends Node

const StorySequenceScene := preload("res://scenes/story_sequence.tscn")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var story := StorySequenceScene.instantiate()
	add_child(story)
	await get_tree().process_frame

	if not story._dialogue_active or story._dialogue_lines.size() < 5:
		_fail("Story must begin with the Oscorp rooftop conversation.")
		return
	if story._stage != 0:
		_fail("Story did not begin at the rooftop scene.")
		return

	story._enter_stage(story.STAGE_STEALTH)
	if story._stage != story.STAGE_STEALTH or story._dialogue_panel.visible:
		_fail("Night infiltration gameplay stage did not initialize.")
		return
	if not story._mission_label.visible or not story._alert_back.visible:
		_fail("Stealth objective or security alert meter is missing.")
		return

	story._peter_x = 1080.0
	story._process_stealth(0.016)
	if not story._tank_near:
		_fail("Peter should be able to reach the containment tank.")
		return

	story._enter_stage(story.STAGE_TANK_BREAK)
	if story._stage != story.STAGE_TANK_BREAK:
		_fail("Tank break story beat did not initialize.")
		return
	story._symbiote_attached = true
	story._enter_stage(10)
	if not story._dialogue_active or not story._symbiote_attached:
		_fail("Symbiote infection aftermath did not initialize.")
		return

	story._enter_stage(story.STAGE_ACT_ONE)
	if story._dialogue_active or not story._dialogue_panel.visible:
		_fail("Act I title card did not initialize.")
		return

	print("STORY SEQUENCE TEST PASSED: Oscorp rooftop, Norman/Harry scenes, playable night infiltration, broken reservoir and Act I title card.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
