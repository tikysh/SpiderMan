extends Control

const SkillTreeScene := preload("res://scenes/skill_tree.tscn")

var main_scene: Node
var _status_label: Label
var _save_button: Button
var _closing := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_interface()
	modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(self,"modulate:a",1.0,0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _draw() -> void:
	var size := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO,size),Color(0.003,0.009,0.022,0.88),true)
	for i in range(12):
		var alpha := 0.022 * float(12-i)/12.0
		draw_line(Vector2(650.0+float(i)*44.0,0.0),Vector2(1030.0+float(i)*44.0,size.y),Color(0.17,0.67,0.82,alpha),1.0)
	draw_line(Vector2(84.0,155.0),Vector2(1190.0,155.0),Color(0.17,0.78,0.92,0.32),1.0)
	draw_line(Vector2(84.0,625.0),Vector2(1190.0,625.0),Color(0.17,0.78,0.92,0.20),1.0)


func _build_interface() -> void:
	var heading := _label("SPIDER-MAN",Vector2(84.0,50.0),Vector2(490.0,68.0),42,Color(0.96,0.97,1.0))
	heading.add_theme_color_override("font_outline_color",Color(0.32,0.035,0.07,0.9))
	heading.add_theme_constant_override("outline_size",5)
	add_child(heading)
	add_child(_label("ИГРА ПРИОСТАНОВЛЕНА",Vector2(88.0,122.0),Vector2(460.0,26.0),14,Color(0.31,0.85,0.94)))

	var menu := VBoxContainer.new()
	menu.position = Vector2(90.0,214.0)
	menu.size = Vector2(420.0,340.0)
	menu.add_theme_constant_override("separation",10)
	add_child(menu)

	var resume := _make_button("ПРОДОЛЖИТЬ")
	resume.pressed.connect(_resume)
	menu.add_child(resume)
	var skills := _make_button("ДРЕВО НАВЫКОВ")
	skills.pressed.connect(_open_skills)
	menu.add_child(skills)

	var academy := _make_button("АКАДЕМИЯ БОЯ")
	academy.pressed.connect(_open_academy)
	menu.add_child(academy)

	_save_button = _make_button("СОХРАНИТЬ ИГРУ")
	_save_button.disabled = not _can_save_now()
	_save_button.pressed.connect(_save)
	menu.add_child(_save_button)

	var main_menu := _make_button("В ГЛАВНОЕ МЕНЮ")
	main_menu.pressed.connect(_return_to_front_end)
	menu.add_child(main_menu)

	_status_label = _label(
		"СОХРАНЕНИЕ ДОСТУПНО" if _can_save_now() else "СОХРАНЕНИЕ — В БЕЗОПАСНОЙ ТОЧКЕ",
		Vector2(92.0,570.0),Vector2(590.0,28.0),14,
		Color(0.30,0.89,0.82) if _can_save_now() else Color(0.91,0.66,0.42)
	)
	add_child(_status_label)

	var level := int(GameProgress.profile.get("level",1))
	var xp := int(GameProgress.profile.get("xp",0))
	var points := int(GameProgress.profile.get("skill_points",0))
	var panel := ColorRect.new()
	panel.position = Vector2(700.0,220.0)
	panel.size = Vector2(470.0,315.0)
	panel.color = Color(0.012,0.045,0.074,0.84)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	var panel_title := _label("ПРОФИЛЬ ПИТЕРА",Vector2(735.0,250.0),Vector2(390.0,34.0),20,Color(0.93,0.98,1.0))
	add_child(panel_title)
	add_child(_label("УРОВЕНЬ   %d" % level,Vector2(735.0,316.0),Vector2(390.0,32.0),19,Color(0.25,0.9,1.0)))
	add_child(_label("ОПЫТ       %d / %d XP" % [xp,GameProgress.xp_to_next_level()],Vector2(735.0,360.0),Vector2(390.0,28.0),15,Color(0.78,0.86,0.92)))
	add_child(_label("ОЧКИ НАВЫКОВ   %d" % points,Vector2(735.0,405.0),Vector2(390.0,28.0),15,Color(0.83,0.70,1.0)))
	add_child(_label("N  •  ДРЕВО НАВЫКОВ\nАКАДЕМИЯ БОЯ  •  ТРЕНИРОВКА\nESC  •  ПРОДОЛЖИТЬ\nA / D  •  ДВИЖЕНИЕ\nJ  •  УДАР     K  •  ПАУТИНА",Vector2(735.0,462.0),Vector2(390.0,86.0),13,Color(0.57,0.68,0.78)))

	var close := _make_button("×")
	close.position = Vector2(1148.0,50.0)
	close.size = Vector2(56.0,52.0)
	close.custom_minimum_size = Vector2(56.0,52.0)
	close.add_theme_font_size_override("font_size",28)
	close.pressed.connect(_resume)
	add_child(close)
	resume.grab_focus()


func _can_save_now() -> bool:
	if not GameProgress.has_active_slot() or not is_instance_valid(main_scene):
		return false
	if main_scene.has_method("_can_save_now"):
		return bool(main_scene.call("_can_save_now"))
	return false


func _save() -> void:
	if not _can_save_now():
		_status_label.text = "СОХРАНИТЬ МОЖНО В ГОРОДЕ, ВНЕ БОЯ И СЮЖЕТА"
		return
	var snapshot: Dictionary = main_scene.call("_capture_save_state")
	if GameProgress.save_game(snapshot):
		_status_label.text = "ИГРА СОХРАНЕНА  ✓"
		_status_label.add_theme_color_override("font_color",Color(0.30,0.96,0.78))
		SoundFX.play_story_sfx("soft_transition",0.02,-15.0)
	else:
		_status_label.text = "НЕ УДАЛОСЬ СОХРАНИТЬ ИГРУ"
		_status_label.add_theme_color_override("font_color",Color(1.0,0.36,0.33))


func _open_skills() -> void:
	var tree := SkillTreeScene.instantiate() as Control
	tree.return_to_pause = true
	tree.closed.connect(_on_skill_tree_closed)
	visible = false
	get_parent().add_child(tree)


func _open_academy() -> void:
	if _closing or not is_instance_valid(main_scene):
		return
	if main_scene.has_method("open_combat_academy"):
		main_scene.call("open_combat_academy")


func _on_skill_tree_closed() -> void:
	if not _closing:
		visible = true
		_save_button.disabled = not _can_save_now()


func _resume() -> void:
	if _closing:
		return
	_closing = true
	var tween := create_tween()
	tween.tween_property(self,"modulate:a",0.0,0.16)
	await tween.finished
	get_tree().paused = false
	queue_free()


func _return_to_front_end() -> void:
	if _can_save_now():
		var snapshot: Dictionary = main_scene.call("_capture_save_state")
		GameProgress.save_game(snapshot)
	if _closing:
		return
	_closing = true
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/front_end.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key := event as InputEventKey
		if key.pressed and not key.echo and key.keycode == KEY_ESCAPE:
			_resume()
			get_viewport().set_input_as_handled()
		elif key.pressed and not key.echo and key.keycode == KEY_N:
			_open_skills()
			get_viewport().set_input_as_handled()


func _make_button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(410.0,56.0)
	button.flat = true
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size",21)
	button.add_theme_color_override("font_color",Color(0.91,0.96,1.0))
	button.add_theme_color_override("font_hover_color",Color(0.28,0.93,1.0))
	button.add_theme_stylebox_override("normal",_button_style(false))
	button.add_theme_stylebox_override("hover",_button_style(true))
	button.add_theme_stylebox_override("pressed",_button_style(true))
	return button


func _button_style(hovered: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.02,0.15,0.22,0.45 if hovered else 0.0)
	style.border_color = Color(0.18,0.86,1.0,0.9 if hovered else 0.0)
	style.border_width_left = 3 if hovered else 0
	style.set_corner_radius_all(2)
	style.content_margin_left = 15.0
	return style


func _label(caption: String, pos: Vector2, dimensions: Vector2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = caption
	label.position = pos
	label.size = dimensions
	label.custom_minimum_size = dimensions
	label.add_theme_font_size_override("font_size",font_size)
	label.add_theme_color_override("font_color",color)
	label.add_theme_color_override("font_outline_color",Color(0.002,0.01,0.02,0.84))
	label.add_theme_constant_override("outline_size",2)
	return label
