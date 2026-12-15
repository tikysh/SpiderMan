extends Control

signal closed

const BRANCH_NAMES := ["АКРОБАТ","БОЕЦ","ИЗОБРЕТАТЕЛЬ"]
const BRANCH_COLORS := [
	Color(0.20,0.88,1.0),
	Color(1.0,0.32,0.29),
	Color(0.70,0.49,1.0)
]
const NODE_ORIGIN := Vector2(185.0, 286.0)
const NODE_BRANCH_GAP := 224.0
const NODE_TIER_GAP := 112.0

var return_to_pause := false
var _selected_skill := ""
var _node_buttons: Dictionary = {}
var _detail_root: VBoxContainer
var _detail_title: Label
var _detail_branch: Label
var _detail_description: Label
var _detail_status: Label
var _detail_cost: Label
var _unlock_button: Button
var _points_label: Label
var _level_label: Label
var _main_scene: Node
var _is_closing := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if not return_to_pause:
		get_tree().paused = true
	_main_scene = get_tree().get_first_node_in_group("main_game")
	_build_interface()
	GameProgress.profile_changed.connect(_refresh_interface)
	GameProgress.skill_unlocked.connect(_on_skill_unlocked)
	modulate.a = 0.0
	scale = Vector2(1.015,1.015)
	pivot_offset = get_viewport_rect().size * 0.5
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self,"modulate:a",1.0,0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(self,"scale",Vector2.ONE,0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if not GameProgress.SKILL_DEFS.is_empty():
		_selected_skill = str(GameProgress.SKILL_DEFS[0]["id"])
	_refresh_interface()


func _draw() -> void:
	var size := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO,size),Color(0.004,0.012,0.027,0.965),true)
	for y in range(0,int(size.y),36):
		for x in range(0,int(size.x),36):
			var alpha := 0.018 if ((x/36 + y/36) % 2 == 0) else 0.009
			draw_circle(Vector2(float(x),float(y)),1.0,Color(0.24,0.65,0.82,alpha))
	# Wide, low-opacity energy rings keep the backdrop technical rather than flat.
	for ring in range(6):
		var radius := 120.0 + float(ring) * 58.0
		draw_arc(Vector2(430.0,360.0),radius,0.0,TAU,100,Color(0.08,0.55,0.72,0.04),1.0)
	# Root node and branch rails.
	var root := Vector2(430.0,150.0)
	draw_line(root,Vector2(185.0,242.0),Color(0.13,0.72,0.84,0.45),3.0)
	draw_line(root,Vector2(409.0,242.0),Color(0.13,0.72,0.84,0.45),3.0)
	draw_line(root,Vector2(633.0,242.0),Color(0.13,0.72,0.84,0.45),3.0)
	for branch in range(3):
		var x := NODE_ORIGIN.x + float(branch) * NODE_BRANCH_GAP
		var tint: Color = BRANCH_COLORS[branch]
		draw_line(Vector2(x,242.0),Vector2(x,592.0),Color(tint.r,tint.g,tint.b,0.22),2.2)
		for tier in range(2):
			draw_line(_node_position(branch,tier),_node_position(branch,tier+1),Color(tint.r,tint.g,tint.b,0.44),3.0)
	# Central pulse node.
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.002)
	draw_circle(root,39.0 + pulse * 3.0,Color(0.10,0.75,0.91,0.07))
	draw_circle(root,26.0,Color(0.03,0.18,0.27,0.92))
	draw_arc(Rect2(root.x-27.0,root.y-27.0,54.0,54.0),0.0,TAU,48,Color(0.24,0.91,1.0,0.92),2.0)
	draw_string(ThemeDB.fallback_font,root+Vector2(-10.0,6.0),"✦",HORIZONTAL_ALIGNMENT_LEFT,28.0,20,Color(0.68,0.98,1.0))
	# Branch footers and category brackets.
	for branch in range(3):
		var x := NODE_ORIGIN.x + float(branch) * NODE_BRANCH_GAP
		var tint: Color = BRANCH_COLORS[branch]
		draw_line(Vector2(x-60.0,628.0),Vector2(x+60.0,628.0),Color(tint.r,tint.g,tint.b,0.55),2.0)


func _node_position(branch: int, tier: int) -> Vector2:
	return NODE_ORIGIN + Vector2(float(branch) * NODE_BRANCH_GAP,float(tier) * NODE_TIER_GAP)


func _build_interface() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.003,0.009,0.02,0.28)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	var header := Label.new()
	header.text = "ДРЕВО НАВЫКОВ"
	header.position = Vector2(70.0,38.0)
	header.size = Vector2(540.0,54.0)
	header.add_theme_font_size_override("font_size",32)
	header.add_theme_color_override("font_color",Color(0.91,0.97,1.0))
	header.add_theme_color_override("font_outline_color",Color(0.02,0.15,0.23))
	header.add_theme_constant_override("outline_size",4)
	add_child(header)

	_level_label = _label("УРОВЕНЬ 1",Vector2(72.0,94.0),Vector2(180.0,26.0),15,Color(0.56,0.78,0.86))
	add_child(_level_label)
	_points_label = _label("ОЧКИ НАВЫКОВ  0",Vector2(270.0,94.0),Vector2(260.0,26.0),15,Color(0.25,0.91,1.0))
	add_child(_points_label)

	var panel := ColorRect.new()
	panel.position = Vector2(835.0,115.0)
	panel.size = Vector2(385.0,530.0)
	panel.color = Color(0.015,0.045,0.075,0.92)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	draw_panel_accent(panel)

	_detail_root = VBoxContainer.new()
	_detail_root.position = Vector2(867.0,148.0)
	_detail_root.size = Vector2(320.0,455.0)
	_detail_root.add_theme_constant_override("separation",12)
	add_child(_detail_root)

	_detail_branch = _label("ВЕТКА",Vector2.ZERO,Vector2(320.0,24.0),13,Color(0.28,0.88,1.0))
	_detail_root.add_child(_detail_branch)
	_detail_title = _label("ВЫБЕРИ НАВЫК",Vector2.ZERO,Vector2(320.0,68.0),25,Color(0.97,0.98,1.0))
	_detail_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_root.add_child(_detail_title)
	_detail_description = _label("",Vector2.ZERO,Vector2(320.0,160.0),16,Color(0.72,0.81,0.89))
	_detail_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_root.add_child(_detail_description)
	_detail_status = _label("",Vector2.ZERO,Vector2(320.0,26.0),14,Color(0.32,0.93,1.0))
	_detail_root.add_child(_detail_status)
	_detail_cost = _label("",Vector2.ZERO,Vector2(320.0,30.0),15,Color(0.84,0.91,0.96))
	_detail_root.add_child(_detail_cost)
	_unlock_button = _make_action_button("ОТКРЫТЬ НАВЫК")
	_unlock_button.custom_minimum_size = Vector2(315.0,50.0)
	_unlock_button.pressed.connect(_unlock_selected)
	_detail_root.add_child(_unlock_button)

	var close_button := _make_action_button("×")
	close_button.position = Vector2(1174.0,38.0)
	close_button.size = Vector2(54.0,48.0)
	close_button.custom_minimum_size = Vector2(54.0,48.0)
	close_button.add_theme_font_size_override("font_size",28)
	close_button.pressed.connect(_close)
	add_child(close_button)

	for branch in range(3):
		var branch_label := _label(GameProgress.SKILL_DEFS[branch * 3]["branch"].to_upper(),Vector2(NODE_ORIGIN.x-85.0+float(branch)*NODE_BRANCH_GAP,650.0),Vector2(170.0,24.0),12,BRANCH_COLORS[branch])
		branch_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(branch_label)
	for index in range(GameProgress.SKILL_DEFS.size()):
		var skill: Dictionary = GameProgress.SKILL_DEFS[index]
		var branch := _branch_index(str(skill["branch"]))
		var tier := int(skill["tier"])
		var center := _node_position(branch,tier)
		var button := _make_node_button(skill)
		button.position = center - Vector2(34.0,34.0)
		button.pressed.connect(_select_skill.bind(str(skill["id"])))
		add_child(button)
		_node_buttons[str(skill["id"])] = button

	var footer := _label("N / ESC  •  ЗАКРЫТЬ",Vector2(72.0,678.0),Vector2(260.0,22.0),12,Color(0.54,0.65,0.74))
	add_child(footer)


func draw_panel_accent(panel: ColorRect) -> void:
	var accent := ColorRect.new()
	accent.position = Vector2(0.0,0.0)
	accent.size = Vector2(3.0,panel.size.y)
	accent.color = Color(0.12,0.79,0.93)
	accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(accent)


func _branch_index(branch: String) -> int:
	match branch:
		"acrobat": return 0
		"fighter": return 1
		"inventor": return 2
	return 0


func _make_node_button(skill: Dictionary) -> Button:
	var id := str(skill["id"])
	var button := Button.new()
	button.text = str(skill.get("icon","✦"))
	button.custom_minimum_size = Vector2(68.0,68.0)
	button.size = Vector2(68.0,68.0)
	button.flat = true
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size",24)
	button.add_theme_color_override("font_color",Color(0.8,0.96,1.0))
	button.add_theme_stylebox_override("normal",_node_style(Color(0.02,0.09,0.14),Color(0.12,0.46,0.62)))
	button.add_theme_stylebox_override("hover",_node_style(Color(0.03,0.25,0.34),Color(0.26,0.92,1.0)))
	button.add_theme_stylebox_override("pressed",_node_style(Color(0.02,0.36,0.44),Color(0.62,0.98,1.0)))
	button.add_theme_stylebox_override("focus",_node_style(Color(0.03,0.25,0.34),Color(0.26,0.92,1.0)))
	button.tooltip_text = str(skill["name"]) + "\n" + str(skill["description"])
	button.mouse_entered.connect(func(): SoundFX.play_story_sfx("dialogue_tick",0.02,-21.0))
	return button


func _node_style(fill: Color, outline: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = outline
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.content_margin_left = 4.0
	style.content_margin_right = 4.0
	style.content_margin_top = 4.0
	style.content_margin_bottom = 4.0
	return style


func _make_action_button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.flat = true
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size",17)
	button.add_theme_color_override("font_color",Color(0.9,0.98,1.0))
	button.add_theme_color_override("font_hover_color",Color(0.23,0.93,1.0))
	button.add_theme_stylebox_override("normal",_action_style(false))
	button.add_theme_stylebox_override("hover",_action_style(true))
	button.add_theme_stylebox_override("pressed",_action_style(true))
	return button


func _action_style(hovered: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.02,0.18,0.25,0.62 if hovered else 0.24)
	style.border_color = Color(0.20,0.85,1.0,0.90 if hovered else 0.36)
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	return style


func _label(caption: String, pos: Vector2, dimensions: Vector2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = caption
	label.position = pos
	label.size = dimensions
	label.custom_minimum_size = dimensions
	label.add_theme_font_size_override("font_size",font_size)
	label.add_theme_color_override("font_color",color)
	label.add_theme_color_override("font_outline_color",Color(0.005,0.02,0.035,0.85))
	label.add_theme_constant_override("outline_size",2)
	return label


func _refresh_interface() -> void:
	if not is_inside_tree():
		return
	_level_label.text = "УРОВЕНЬ  %d   •   XP %d / %d" % [
		int(GameProgress.profile.get("level",1)),
		int(GameProgress.profile.get("xp",0)),
		GameProgress.xp_to_next_level()
	]
	_points_label.text = "ОЧКИ НАВЫКОВ  %d" % int(GameProgress.profile.get("skill_points",0))
	for skill_id in _node_buttons.keys():
		var button: Button = _node_buttons[skill_id]
		var skill := GameProgress.get_skill(skill_id)
		var unlocked := GameProgress.has_skill(skill_id)
		var available := GameProgress.can_unlock_skill(skill_id)
		var branch_color: Color = BRANCH_COLORS[_branch_index(str(skill.get("branch","acrobat")))]
		var fill := Color(0.02,0.34,0.42) if unlocked else (Color(0.025,0.20,0.28) if available else Color(0.02,0.075,0.12))
		var outline := branch_color if unlocked or available else Color(0.12,0.31,0.40)
		button.add_theme_stylebox_override("normal",_node_style(fill,outline))
		button.add_theme_color_override("font_color",Color(0.94,1.0,1.0) if unlocked or available else Color(0.35,0.52,0.6))
		if skill_id == _selected_skill:
			button.add_theme_stylebox_override("normal",_node_style(fill,Color(0.85,0.99,1.0)))
	if _selected_skill.is_empty():
		return
	var selected := GameProgress.get_skill(_selected_skill)
	if selected.is_empty():
		return
	var branch_index := _branch_index(str(selected["branch"]))
	_detail_branch.text = BRANCH_NAMES[branch_index] + "  /  ВЕТКА"
	_detail_branch.add_theme_color_override("font_color",BRANCH_COLORS[branch_index])
	_detail_title.text = str(selected["name"])
	_detail_description.text = str(selected["description"])
	var unlocked := GameProgress.has_skill(_selected_skill)
	var available := GameProgress.can_unlock_skill(_selected_skill)
	if unlocked:
		_detail_status.text = "✓   НАВЫК ИЗУЧЕН"
		_detail_status.add_theme_color_override("font_color",Color(0.32,0.96,0.74))
		_unlock_button.text = "ИЗУЧЕНО"
		_unlock_button.disabled = true
	elif available:
		_detail_status.text = "ДОСТУПНО ДЛЯ ИЗУЧЕНИЯ"
		_detail_status.add_theme_color_override("font_color",Color(0.28,0.93,1.0))
		_unlock_button.text = "ОТКРЫТЬ НАВЫК"
		_unlock_button.disabled = false
	else:
		var enough_points := int(GameProgress.profile.get("skill_points",0)) >= int(selected["cost"])
		_detail_status.text = "НУЖЕН ПРЕДЫДУЩИЙ НАВЫК" if enough_points else "НЕДОСТАТОЧНО ОЧКОВ"
		_detail_status.add_theme_color_override("font_color",Color(0.92,0.63,0.40))
		_unlock_button.text = "НЕДОСТУПНО"
		_unlock_button.disabled = true
	_detail_cost.text = "СТОИМОСТЬ  •  %d ОЧК." % int(selected["cost"])


func _select_skill(skill_id: String) -> void:
	_selected_skill = skill_id
	SoundFX.play_story_sfx("dialogue_tick",0.02,-16.0)
	_refresh_interface()
	queue_redraw()


func _unlock_selected() -> void:
	if _selected_skill.is_empty() or not GameProgress.unlock_skill(_selected_skill):
		return
	SoundFX.play_story_sfx("soft_transition",0.03,-12.0)
	_refresh_interface()


func _on_skill_unlocked(_skill_id: String) -> void:
	SoundFX.play_sfx("pizza",0.02)
	_refresh_interface()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key := event as InputEventKey
		if key.pressed and not key.echo and key.keycode in [KEY_ESCAPE,KEY_N]:
			_close()
			get_viewport().set_input_as_handled()


func _close() -> void:
	if _is_closing:
		return
	_is_closing = true
	var tween := create_tween()
	tween.tween_property(self,"modulate:a",0.0,0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await tween.finished
	closed.emit()
	if not return_to_pause:
		get_tree().paused = false
	queue_free()
