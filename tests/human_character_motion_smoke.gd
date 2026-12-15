extends Node

const StoryScene := preload("res://scenes/story_sequence.tscn")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var story := StoryScene.instantiate() as Control
	add_child(story)
	await get_tree().process_frame

	story._dialogue_active = true
	story._dialogue_full_text = "Мне страшно. Это опасно."
	if story._get_human_expression(2, false) != "worried":
		_fail("Peter and Harry must widen their eyes and raise their upper lids on worried dialogue.")
		return

	story._dialogue_full_text = "Я виноват. Прости меня."
	if story._get_human_expression(1, true) != "sad":
		_fail("Apologetic dialogue must produce a sad, lowered-lid expression.")
		return

	story._dialogue_full_text = "Он за это заплатит. Я не потерплю такого."
	if story._get_human_expression(1, true) != "angry":
		_fail("Angry dialogue must produce a narrowed, lowered upper eyelid.")
		return

	story._dialogue_full_text = "Я знаю план и готов действовать."
	if story._get_human_expression(2, true) != "confident":
		_fail("Confident dialogue must change the brow and upper-eyelid pose.")
		return

	var worried_pose: Vector2 = story._human_eye_pose("worried")
	var angry_pose: Vector2 = story._human_eye_pose("angry")
	if worried_pose.x <= angry_pose.x or worried_pose.y >= angry_pose.y:
		_fail("The upper-eyelid poses must visibly separate surprise from a narrowed angry squint.")
		return

	story._dialogue_active = false
	story._clock = 0.0
	var tie_at_rest: float = float(story._get_harry_tie_sway())
	story._clock = 0.83
	var tie_in_motion: float = float(story._get_harry_tie_sway())
	if absf(tie_at_rest - tie_in_motion) < 0.35:
		_fail("Harry's tie must visibly sway during idle breathing.")
		return

	story._clock = 0.2
	var idle_tie: float = float(story._get_harry_tie_sway())
	story._dialogue_active = true
	story._speaker_label.text = "ГАРРИ ОСБОРН"
	var speaking_tie: float = float(story._get_harry_tie_sway())
	if absf(idle_tie - speaking_tie) < 0.15:
		_fail("Harry's tie must react more strongly while he is speaking.")
		return

	print("HUMAN CHARACTER MOTION TEST PASSED: emotion-driven upper eyelids, brow poses and idle/speaking Harry tie sway.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
