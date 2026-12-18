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

	var peter_skin := Color(0.87, 0.65, 0.52)
	var peter_old_shadow := Color(0.59, 0.38, 0.29)
	var clean_face_shadow: Color = story._human_face_shadow_color(peter_skin, peter_old_shadow)
	if clean_face_shadow.get_luminance() <= peter_old_shadow.get_luminance() + 0.06 or clean_face_shadow.get_luminance() >= peter_skin.get_luminance():
		_fail("Peter and Harry's cheek shadow must remain visible but be much softer than the old muddy shade.")
		return

	var peter_hair: PackedVector2Array = story._peter_hair_shape()
	var hair_top := 0.0
	for point in peter_hair:
		hair_top = minf(hair_top, point.y)
	if hair_top < -24.0 or hair_top > -22.0:
		_fail("Peter's hair silhouette must be lowered to a compact peak.")
		return

	var left_boot: PackedVector2Array = story._get_human_boot_outline(Vector2(-12.0, -1.0))
	var right_boot: PackedVector2Array = story._get_human_boot_outline(Vector2(12.0, -1.0))
	if left_boot.size() != 9 or right_boot.size() != 9:
		_fail("Human shoes must use the new nine-point shaped boot silhouette.")
		return
	for i in range(left_boot.size()):
		if not is_equal_approx(left_boot[i].x, -right_boot[i].x) or not is_equal_approx(left_boot[i].y, right_boot[i].y):
			_fail("Left and right shoes must be mirrored symmetrically.")
			return
	if left_boot[5].x >= left_boot[1].x or right_boot[5].x <= right_boot[1].x:
		_fail("Both shoes must have a clearly projecting toe like the Spider-Man combat feet.")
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

	print("HUMAN CHARACTER MOTION TEST PASSED: clean cel-shaded faces, lowered Peter hair, shaped mirrored footwear, emotion-driven eyelids and Harry tie sway.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
