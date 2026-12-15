extends Node

const FrontEndScene := preload("res://scenes/front_end.tscn")
const SkillTreeScene := preload("res://scenes/skill_tree.tscn")
const PauseMenuScene := preload("res://scenes/pause_menu.tscn")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	if ProjectSettings.get_setting("application/run/main_scene") != "res://scenes/front_end.tscn":
		_fail("The cinematic front end must be the project's main scene.")
		return
	var front := FrontEndScene.instantiate() as Control
	add_child(front)
	await get_tree().process_frame
	if str(front.get("_screen")) != "splash":
		_fail("The front end must start on its cinematic splash screen.")
		return
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_SPACE
	front.call("_input",key)
	await get_tree().create_timer(0.95).timeout
	if str(front.get("_screen")) != "menu" or front.get("_menu_buttons").size() != 6:
		_fail("Any key must reveal the six-item main menu.")
		return

	var tree := SkillTreeScene.instantiate() as Control
	tree.return_to_pause = true
	add_child(tree)
	await get_tree().process_frame
	if tree.get("_node_buttons").size() != 9:
		_fail("The skill tree must show all nine connected upgrade nodes.")
		return
	if not is_instance_valid(tree.get("_unlock_button")):
		_fail("The skill detail panel must expose its real purchase control.")
		return

	var pause := PauseMenuScene.instantiate() as Control
	add_child(pause)
	await get_tree().process_frame
	if not is_instance_valid(pause.get("_save_button")) or not is_instance_valid(pause.get("_status_label")):
		_fail("Pause menu must include manual save and clear save availability feedback.")
		return

	front.queue_free()
	tree.queue_free()
	pause.queue_free()
	print("FRONT-END AND MENU TEST PASSED: cinematic splash handoff, six main actions, nine-node skill tree and pause/save controls.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
