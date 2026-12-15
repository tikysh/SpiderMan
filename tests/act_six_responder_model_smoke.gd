extends Node

const StorySequenceScene := preload("res://scenes/story_sequence.tscn")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var story := StorySequenceScene.instantiate()
	add_child(story)
	await get_tree().process_frame

	var anchor: Vector2 = story.call("_human_head_anchor", Vector2(200.0, 600.0), 1.1, 2.0)
	var expected := Vector2(200.0, 483.2)
	if anchor.distance_to(expected) > 0.02:
		_fail("Responder heads must be anchored using the same body scale; expected %s, got %s." % [expected, anchor])
		return

	var styles: Array[int] = []
	for index in range(4):
		styles.append(int(story.call("_responder_hair_style", index)))
	var unique_styles: Array[int] = []
	for style in styles:
		if not unique_styles.has(style):
			unique_styles.append(style)
	if unique_styles.size() != 4:
		_fail("The four Act VI responders must receive four distinct hairstyle silhouettes.")
		return

	story.queue_free()
	await get_tree().process_frame
	print("ACT VI RESPONDER MODEL TEST PASSED: head anchor follows the torso and four medics receive distinct hairstyles.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
