extends Control

var main_scene: Node
var player: CharacterBody2D
var dummy: Node2D

var _courses: Array[Dictionary] = []
var _course_buttons: Array[Button] = []
var _selected_id := ""
var _active_id := ""
var _running := false
var _expected_step := 1
var _web_phase := 0
var _description: Label
var _status: Label
var _progress: Label
var _start_button: Button
var _points_label: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_courses()
	_build_interface()
	if is_instance_valid(player) and player.has_signal("combat_action_performed"):
		var callback := Callable(self, "_on_player_action")
		if not player.is_connected("combat_action_performed", callback):
			player.connect("combat_action_performed", callback)
	if not _courses.is_empty():
		_select_course(str(_courses[0]["id"]))


func _process(_delta: float) -> void:
	if _running and _active_id == "spider_air" and is_instance_valid(player) and is_instance_valid(dummy):
		# Keep the training target at the player's striking height so the three-hit
		# aerial chain can be practised repeatedly without a one-hit-only target.
		var facing := int(player.get("facing"))
		dummy.global_position = player.global_position + Vector2(float(facing) * 92.0, 0.0)
	if is_instance_valid(main_scene) and main_scene.has_method("update_academy_camera"):
		main_scene.call("update_academy_camera")


func _build_courses() -> void:
	_courses.clear()
	if not is_instance_valid(player):
		return
	var hero_id := str(player.get("hero_id"))
	if hero_id == "iron_man":
		_courses = [
			{"id":"iron_ground","title":"01  •  КОМБО БРОНИ","description":"Подойди к манекену и трижды нажми J / Z / ЛКМ. Третий удар — тяжёлый SMASH!","target_offset":Vector2(92.0,0.0),"goal":3},
			{"id":"iron_repulsor","title":"02  •  РЕПУЛЬСОР","description":"Наведи Железного человека на цель и нажми K / X / ПКМ. Нужно попасть снарядом.","target_offset":Vector2(300.0,0.0),"goal":1},
			{"id":"iron_dash","title":"03  •  JET DASH","description":"Нажми C / L / Shift, чтобы пронестись через манекен и пробить его тараном.","target_offset":Vector2(110.0,0.0),"goal":1},
			{"id":"iron_missile","title":"04  •  МИКРОРАКЕТА","description":"Нажми E / Q, чтобы запустить ракету. В Академии рядом нет предметов, поэтому сработает ракетный режим.","target_offset":Vector2(300.0,0.0),"goal":1},
			{"id":"iron_unibeam","title":"05  •  UNIBEAM","description":"Шкала Хайпа заряжена. Нажми F / U и накрой манекен лучом.","target_offset":Vector2(150.0,0.0),"goal":1}
		]
	else:
		_courses = [
			{"id":"spider_ground","title":"01  •  НАЗЕМНОЕ КОМБО","description":"Подойди к цели и трижды нажми J / Z / ЛКМ: POW → BAM → WHAM.","target_offset":Vector2(92.0,0.0),"goal":3},
			{"id":"spider_air","title":"02  •  ВОЗДУШНОЕ КОМБО","description":"Прыгни Space. На подъёме трижды попади J / Z / ЛКМ: UPPER → KICK → SKY-SLAM. Попадания подбрасывают тебя снова.","target_offset":Vector2(92.0,0.0),"goal":3},
			{"id":"spider_web","title":"03  •  ПАУТИНА И ТЯГА","description":"Сначала попади паутиной K / X / ПКМ. Затем нажми E / Q, чтобы подтянуть опутанную цель.","target_offset":Vector2(300.0,0.0),"goal":2},
			{"id":"spider_counter","title":"04  •  SPIDER-SENSE","description":"Манекен готовит удар. Когда появится предупреждение Spider-Sense, нажми C / L / Shift для идеального уклонения-контратаки.","target_offset":Vector2(110.0,0.0),"goal":1},
			{"id":"spider_storm","title":"05  •  WEB STORM","description":"Хайп заранее заряжен на 100%. Нажми F / U и накрой цель паутинным штормом.","target_offset":Vector2(150.0,0.0),"goal":1}
		]
		if bool(player.get("symbiote_suit")):
			_courses.append({"id":"spider_tendril","title":"06  •  ЩУПАЛЬЦЕ СИМБИОТА","description":"Нажми V, чтобы ударить цель щупальцем. Это упражнение доступно в чёрном костюме.","target_offset":Vector2(210.0,0.0),"goal":1})


func _build_interface() -> void:
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.002,0.008,0.019,0.20)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	var panel := ColorRect.new()
	panel.position = Vector2(24.0,34.0)
	panel.size = Vector2(438.0,650.0)
	panel.color = Color(0.012,0.035,0.061,0.95)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(panel)

	var stripe := ColorRect.new()
	stripe.position = Vector2(0.0,0.0)
	stripe.size = Vector2(4.0,panel.size.y)
	stripe.color = Color(0.17,0.83,0.98)
	stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(stripe)

	add_child(_label("БОЕВАЯ АКАДЕМИЯ",Vector2(54.0,58.0),Vector2(360.0,42.0),28,Color(0.94,0.98,1.0)))
	add_child(_label("ПРАКТИКА • НАСТОЯЩИЕ ПРИЁМЫ • НАГРАДЫ XP",Vector2(56.0,105.0),Vector2(370.0,24.0),11,Color(0.32,0.84,0.94)))
	add_child(_label("ВЫБЕРИ УПРАЖНЕНИЕ",Vector2(56.0,148.0),Vector2(350.0,24.0),14,Color(0.73,0.84,0.92)))

	var course_list := VBoxContainer.new()
	course_list.position = Vector2(54.0,180.0)
	course_list.size = Vector2(378.0,286.0)
	course_list.add_theme_constant_override("separation",4)
	add_child(course_list)

	for course in _courses:
		var course_id := str(course["id"])
		var completed := GameProgress.has_completed_training_drill(course_id)
		var button := Button.new()
		button.text = str(course["title"]) + ("   ✓" if completed else "")
		button.custom_minimum_size = Vector2(370.0,42.0)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.focus_mode = Control.FOCUS_ALL
		button.flat = true
		button.add_theme_font_size_override("font_size",14)
		button.add_theme_color_override("font_color",Color(0.87,0.94,1.0))
		button.add_theme_color_override("font_hover_color",Color(0.33,0.93,1.0))
		button.add_theme_stylebox_override("normal",_course_style(false))
		button.add_theme_stylebox_override("hover",_course_style(true))
		button.add_theme_stylebox_override("pressed",_course_style(true))
		button.pressed.connect(_select_course.bind(course_id))
		course_list.add_child(button)
		_course_buttons.append(button)

	_description = _label("Выбери упражнение.",Vector2(56.0,480.0),Vector2(375.0,76.0),14,Color(0.78,0.87,0.94))
	_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_description)

	_status = _label("Манекен и окружающие противники пока неподвижны.",Vector2(56.0,560.0),Vector2(375.0,26.0),12,Color(0.45,0.84,0.90))
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_status)

	_progress = _label("ПОПАДАНИЯ: 0 / 0",Vector2(56.0,590.0),Vector2(375.0,22.0),12,Color(0.79,0.85,0.92))
	add_child(_progress)
	_points_label = _label("ОЧКИ НАВЫКОВ: %d" % int(GameProgress.profile.get("skill_points",0)),Vector2(56.0,613.0),Vector2(220.0,20.0),11,Color(0.79,0.68,1.0))
	add_child(_points_label)

	_start_button = _make_button("НАЧАТЬ УПРАЖНЕНИЕ",Vector2(54.0,644.0),Vector2(220.0,38.0))
	_start_button.pressed.connect(_start_drill)
	add_child(_start_button)
	var exit_button := _make_button("ВЫЙТИ  [ESC]",Vector2(286.0,644.0),Vector2(146.0,38.0))
	exit_button.pressed.connect(_exit_academy)
	add_child(exit_button)

	var is_iron := str(player.get("hero_id")) == "iron_man"
	var tip_text := "A / D — движение     SPACE — прыжок / парение\nJ — комбо     K — репульсор     C — Jet Dash\nE — предмет / ракета     F — Unibeam" if is_iron else "A / D — движение     SPACE — прыжок\nJ — удар     K — паутина     C — рывок\nE — тяга / бросок     F — Web Storm"
	var tip := _label(tip_text,Vector2(520.0,72.0),Vector2(650.0,100.0),18,Color(0.84,0.91,0.97))
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(tip)
	var note := _label("Совет: для воздушной серии бей на подъёме. Если удар попал, Питер отскакивает вверх и может продолжить цепочку.",Vector2(520.0,182.0),Vector2(670.0,70.0),14,Color(0.48,0.75,0.86))
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(note)


func _select_course(course_id: String) -> void:
	_selected_id = course_id
	_active_id = ""
	_running = false
	if is_instance_valid(dummy) and dummy.has_method("set_winding_up"):
		dummy.call("set_winding_up",false)
	for course in _courses:
		if str(course["id"]) != course_id:
			continue
		var goal := int(course["goal"])
		var completed := GameProgress.has_completed_training_drill(course_id)
		_description.text = str(course["description"])
		_status.text = "УПРАЖНЕНИЕ УЖЕ ПРОЙДЕНО • МОЖНО ТРЕНИРОВАТЬСЯ ПОВТОРНО" if completed else "Награда за первое прохождение: +50 XP"
		_progress.text = "ПОПАДАНИЯ: 0 / %d" % goal
		_start_button.text = "ПОВТОРИТЬ УПРАЖНЕНИЕ" if completed else "НАЧАТЬ УПРАЖНЕНИЕ"
		break
	queue_redraw()


func _start_drill() -> void:
	if _selected_id.is_empty() or not is_instance_valid(player) or not is_instance_valid(dummy):
		_status.text = "СНАЧАЛА ВЫБЕРИ УПРАЖНЕНИЕ"
		return
	var course: Dictionary = {}
	for item in _courses:
		if str(item["id"]) == _selected_id:
			course = item
			break
	if course.is_empty():
		return

	_active_id = _selected_id
	_running = true
	_expected_step = 1
	_web_phase = 0
	dummy.call("reset_training_state")
	var side := int(player.get("facing"))
	if side == 0:
		side = 1
	var offset: Vector2 = course["target_offset"]
	dummy.global_position = player.global_position + Vector2(offset.x * float(side), offset.y)
	if dummy.has_method("set_winding_up"):
		dummy.call("set_winding_up",_active_id == "spider_counter")
	_reset_player_cooldowns()
	if _active_id in ["spider_storm","iron_unibeam"]:
		player.set("hype",int(player.get("max_hype")))
		_emit_player_stats()
	_status.text = "ВПЕРЁД! ПОПАДАНИЯ ЗАСЧИТЫВАЮТСЯ ТОЛЬКО ПО МАНЕКЕНУ."
	_progress.text = "ПОПАДАНИЯ: 0 / %d" % int(course["goal"])
	_start_button.text = "НАЧАТЬ ЗАНОВО"
	if _active_id == "spider_counter":
		_status.text = "МАНЕКЕН ТЕЛЕГРАФИРУЕТ УДАР. ДОЖДИСЬ ЗНАЧКА И НАЖМИ C / SHIFT."


func _reset_player_cooldowns() -> void:
	if not is_instance_valid(player):
		return
	for property_name in [
		"_attack_cooldown","_attack_timer","_combo_step","_air_combo_step","_combo_reset_timer",
		"_web_cooldown","_zip_cooldown","_pull_cooldown","_tendril_cooldown",
		"_repulsor_cooldown","_dash_cooldown","_missile_cooldown"
	]:
		if _has_property(player,property_name):
			player.set(property_name,0.0 if property_name.ends_with("cooldown") or property_name.ends_with("timer") else 0)


func _has_property(target: Object, property_name: String) -> bool:
	for property in target.get_property_list():
		if str(property.get("name","")) == property_name:
			return true
	return false


func _emit_player_stats() -> void:
	if not is_instance_valid(player) or not player.has_signal("stats_changed"):
		return
	player.emit_signal(
		"stats_changed",
		int(player.get("hp")),
		int(player.get("max_hp")),
		int(player.get("_hit_combo_count")),
		int(player.get("hype")),
		int(player.get("max_hype"))
	)


func _on_player_action(action_id: String, step: int, confirmed: bool) -> void:
	if not _running or _active_id.is_empty():
		return
	if not confirmed:
		_status.text = "ПРОМАХ! ПОДОЙДИ БЛИЖЕ И ПОВТОРИ."
		return

	match _active_id:
		"spider_ground","iron_ground":
			if action_id == "ground_attack" and step == _expected_step:
				_expected_step += 1
				_advance_progress(3)
		"spider_air":
			if action_id == "air_attack" and step == _expected_step:
				_expected_step += 1
				_advance_progress(3)
		"spider_web":
			if action_id == "web_hit" and _web_phase == 0:
				_web_phase = 1
				_status.text = "ЕСТЬ! ЦЕЛЬ ОПУТАНА. ТЕПЕРЬ НАЖМИ E / Q."
				_advance_progress(2,false)
			elif action_id == "web_pull" and _web_phase == 1:
				_web_phase = 2
				_advance_progress(2)
		"spider_counter":
			if action_id == "spider_counter":
				_advance_progress(1)
		"spider_storm":
			if action_id == "ultimate":
				_advance_progress(1)
		"spider_tendril":
			if action_id == "symbiote_tendril":
				_advance_progress(1)
		"iron_repulsor":
			if action_id == "repulsor_hit":
				_advance_progress(1)
		"iron_dash":
			if action_id == "jet_dash_hit":
				_advance_progress(1)
		"iron_missile":
			if action_id == "missile_hit":
				_advance_progress(1)
		"iron_unibeam":
			if action_id == "unibeam_hit":
				_advance_progress(1)


func _advance_progress(goal: int, show_step: bool = true) -> void:
	var course: Dictionary = {}
	for item in _courses:
		if str(item["id"]) == _active_id:
			course = item
			break
	if course.is_empty():
		return
	var done := 1
	if _active_id in ["spider_ground","iron_ground","spider_air"]:
		done = _expected_step - 1
	elif _active_id == "spider_web":
		done = _web_phase
	_progress.text = "ПОПАДАНИЯ: %d / %d" % [mini(done,int(course["goal"])),int(course["goal"])]
	if show_step and done < int(course["goal"]):
		_status.text = "ОТЛИЧНО! ПРОДОЛЖАЙ СЕРИЮ."
	if done >= int(course["goal"]):
		_complete_drill()


func _complete_drill() -> void:
	_running = false
	var rewarded := GameProgress.complete_training_drill(_active_id,50)
	_status.text = "УПРАЖНЕНИЕ ПРОЙДЕНО!  +50 XP" if rewarded else "ОТЛИЧНО! УПРАЖНЕНИЕ ПОВТОРЕНО БЕЗ ДОПОЛНИТЕЛЬНОЙ НАГРАДЫ."
	_start_button.text = "ПОВТОРИТЬ УПРАЖНЕНИЕ"
	_points_label.text = "ОЧКИ НАВЫКОВ: %d" % int(GameProgress.profile.get("skill_points",0))
	for button in _course_buttons:
		if button.text.begins_with(_course_title(_active_id)):
			if not button.text.ends_with("✓"):
				button.text += "   ✓"


func _course_title(course_id: String) -> String:
	for course in _courses:
		if str(course["id"]) == course_id:
			return str(course["title"])
	return ""


func _exit_academy() -> void:
	if is_instance_valid(main_scene) and main_scene.has_method("end_combat_academy"):
		main_scene.call("end_combat_academy")
	else:
		queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key := event as InputEventKey
		if key.pressed and not key.echo and key.keycode == KEY_ESCAPE:
			_exit_academy()
			get_viewport().set_input_as_handled()


func _make_button(caption: String, at: Vector2, dimensions: Vector2) -> Button:
	var button := Button.new()
	button.text = caption
	button.position = at
	button.size = dimensions
	button.custom_minimum_size = dimensions
	button.flat = true
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size",13)
	button.add_theme_color_override("font_color",Color(0.92,0.98,1.0))
	button.add_theme_color_override("font_hover_color",Color(0.26,0.93,1.0))
	button.add_theme_stylebox_override("normal",_course_style(false))
	button.add_theme_stylebox_override("hover",_course_style(true))
	button.add_theme_stylebox_override("pressed",_course_style(true))
	return button


func _course_style(hovered: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025,0.15,0.21,0.74 if hovered else 0.40)
	style.border_color = Color(0.15,0.78,0.92,0.9 if hovered else 0.34)
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	style.content_margin_left = 10.0
	style.content_margin_right = 8.0
	return style


func _label(caption: String, at: Vector2, dimensions: Vector2, font_size: int, tint: Color) -> Label:
	var label := Label.new()
	label.text = caption
	label.position = at
	label.size = dimensions
	label.add_theme_font_size_override("font_size",font_size)
	label.add_theme_color_override("font_color",tint)
	label.add_theme_color_override("font_outline_color",Color(0.005,0.014,0.03,0.92))
	label.add_theme_constant_override("outline_size",3)
	return label


func _course_color() -> Color:
	return Color(0.29,0.90,1.0)
