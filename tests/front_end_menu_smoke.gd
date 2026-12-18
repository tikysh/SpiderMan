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
	var title_spider := front.get("_menu_spider") as CharacterBody2D
	if not is_instance_valid(title_spider):
		_fail("The title screen must instantiate the real SpiderMan gameplay scene.")
		return
	if not bool(title_spider.get("menu_showcase_mode")) or title_spider.collision_layer != 0 or title_spider.collision_mask != 0:
		_fail("The title-screen player must use the dedicated collision-free showcase mode.")
		return
	if front.has_method("_draw_menu_spider"):
		_fail("The title screen must not keep the obsolete hand-drawn Spider-Man lookalike.")
		return
	if not is_equal_approx(float(front.get("SKYLINE_BASELINE")), 0.885):
		_fail("All skyline layers must share one fixed ground datum.")
		return
	var sky_top: Color = front.get("MENU_SKY_TOP")
	var sky_mid: Color = front.get("MENU_SKY_MID")
	var sky_horizon: Color = front.get("MENU_SKY_HORIZON")
	if sky_top.r <= sky_top.b or sky_mid.r <= sky_mid.b or sky_horizon.r <= sky_horizon.b:
		_fail("The main-menu sky must keep a warm golden-hour palette rather than a blue late-evening cast.")
		return
	if sky_horizon.r < 0.95 or sky_horizon.g < 0.60:
		_fail("The skyline horizon must stay bright and orange like the Insomniac title-screen reference.")
		return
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
	if tree.get("_node_buttons").size() != 20:
		_fail("The expanded skill tree must show all twenty connected upgrade nodes across four branches.")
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
	print("FRONT-END AND MENU TEST PASSED: cinematic splash, real gameplay Spider-Man showcase, warm golden-hour sky, shared skyline datum, six menu actions, twenty skill nodes across four branches and pause/save controls.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
