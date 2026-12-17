extends Node

func _enter_tree() -> void:
	_setup_actions()


func _setup_actions() -> void:
	_bind_keys("move_left", [KEY_A, KEY_LEFT])
	_bind_keys("move_right", [KEY_D, KEY_RIGHT])
	_bind_keys("move_up", [KEY_W, KEY_UP])
	_bind_keys("move_down", [KEY_S, KEY_DOWN])
	_bind_keys("jump", [KEY_W, KEY_UP, KEY_SPACE])
	_bind_keys("attack", [KEY_J, KEY_Z])
	_bind_mouse("attack", MOUSE_BUTTON_LEFT)
	_bind_keys("web_shot", [KEY_K, KEY_X])
	_bind_mouse("web_shot", MOUSE_BUTTON_RIGHT)
	_bind_keys("act_six_close_door", [KEY_Y])
	_bind_keys("web_zip", [KEY_C, KEY_L, KEY_SHIFT])
	_bind_keys("fisk_qte_dodge", [KEY_C])
	_bind_keys("web_pull", [KEY_E, KEY_Q])
	_bind_keys("ultimate", [KEY_F, KEY_U])
	_bind_keys("focus_heal", [KEY_H])
	_bind_keys("focus_boost", [KEY_T])
	_bind_keys("symbiote_tendril", [KEY_V])
	_bind_keys("symbiote_shield", [KEY_B])
	_bind_keys("switch_hero", [KEY_F2])
	_bind_keys("gadget_menu", [KEY_TAB])
	_bind_keys("gadget_use", [KEY_R])
	_bind_keys("select_1", [KEY_1])
	_bind_keys("select_2", [KEY_2])
	_bind_keys("select_3", [KEY_3])
	_bind_keys("select_4", [KEY_4])
	_bind_keys("confirm", [KEY_ENTER, KEY_KP_ENTER])
	_bind_keys("investigate", [KEY_G])
	_bind_keys("skill_tree", [KEY_N])
	_bind_keys("pause_menu", [KEY_ESCAPE])


func _bind_keys(action_name: String, keys: Array) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	for key in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = key
		InputMap.action_add_event(action_name, ev)


func _bind_mouse(action_name: String, button: MouseButton) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	InputMap.action_add_event(action_name, ev)
