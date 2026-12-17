extends Control

signal closed

const SkillTreeScene := preload("res://scenes/skill_tree.tscn")
const ATLAS_PATH := "res://assets/gadgets/gadget_atlas.svg"

var main_scene: Node = null
var _atlas: Texture2D
var _selected_id := "web_shooters"
var _selected_sprite: TextureRect
var _title_label: Label
var _name_label: Label
var _description_label: Label
var _role_label: Label
var _level_label: Label
var _token_label: Label
var _status_label: Label
var _buy_button: Button
var _select_button: Button
var _upgrade_button: Button
var _item_buttons: Dictionary = {}
var _stat_labels: Array[Label] = []
var _stat_bars: Array[ColorRect] = []
var _spin_angle := 0.0
var _dragging := false
var _last_drag_x := 0.0
var _is_closing := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_atlas = load(ATLAS_PATH) as Texture2D
	_selected_id = GameProgress.get_selected_gadget()
	_build_interface()
	GameProgress.profile_changed.connect(_refresh_interface)
	_refresh_interface()
	modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _exit_tree() -> void:
	if GameProgress.profile_changed.is_connected(_refresh_interface):
		GameProgress.profile_changed.disconnect(_refresh_interface)


func _process(delta: float) -> void:
	if not is_instance_valid(_selected_sprite) or _dragging:
		return
	_spin_angle += delta * 0.42
	var depth := absf(cos(_spin_angle))
	_selected_sprite.scale.x = (0.22 + depth * 0.78) * (-1.0 if cos(_spin_angle) < 0.0 else 1.0)
	_selected_sprite.modulate = Color(0.72 + depth * 0.28, 0.76 + depth * 0.24, 0.82 + depth * 0.18, 1.0)


func _draw() -> void:
	var viewport_size := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, viewport_size), Color(0.005, 0.012, 0.025, 0.97))
	for y in range(0, int(viewport_size.y), 34):
		for x in range(0, int(viewport_size.x), 34):
			var alpha := 0.024 if ((x / 34 + y / 34) % 2 == 0) else 0.010
			draw_circle(Vector2(float(x), float(y)), 1.1, Color(0.23, 0.72, 0.88, alpha))
	for ring in range(5):
		draw_arc(Vector2(555.0, 393.0), 142.0 + float(ring) * 36.0, 0.0, TAU, 96, Color(0.10, 0.72, 0.92, 0.035), 1.0)
	draw_line(Vector2(68.0, 151.0), Vector2(1210.0, 151.0), Color(0.17, 0.78, 0.92, 0.27), 1.0)
	draw_line(Vector2(68.0, 618.0), Vector2(1210.0, 618.0), Color(0.17, 0.78, 0.92, 0.19), 1.0)


func _build_interface() -> void:
	var heading := _make_label("SPIDER-MAN  /  GADGET LAB", Vector2(70.0, 34.0), Vector2(650.0, 48.0), 30, Color(0.94, 0.98, 1.0))
	heading.add_theme_color_override("font_outline_color", Color(0.02, 0.16, 0.25))
	heading.add_theme_constant_override("outline_size", 3)
	add_child(heading)

	_token_label = _make_label("", Vector2(870.0, 42.0), Vector2(320.0, 34.0), 18, Color(1.0, 0.79, 0.32))
	_token_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_token_label)

	var close_button := _make_button("×", Vector2(1170.0, 30.0), Vector2(50.0, 46.0), 27)
	close_button.pressed.connect(_close)
	add_child(close_button)

	var gadgets_tab := _make_button("01  /  GADGETS", Vector2(70.0, 98.0), Vector2(206.0, 42.0), 16)
	gadgets_tab.pressed.connect(_show_gadgets)
	add_child(gadgets_tab)
	var skills_tab := _make_button("02  /  ДРЕВО НАВЫКОВ", Vector2(286.0, 98.0), Vector2(245.0, 42.0), 15)
	skills_tab.pressed.connect(_open_skill_tree)
	add_child(skills_tab)

	_add_panel(Vector2(68.0, 166.0), Vector2(270.0, 438.0), Color(0.018, 0.045, 0.072, 0.94), Color(0.14, 0.58, 0.72, 0.50))
	_add_panel(Vector2(354.0, 166.0), Vector2(414.0, 438.0), Color(0.014, 0.032, 0.052, 0.95), Color(0.12, 0.68, 0.82, 0.56))
	_add_panel(Vector2(784.0, 166.0), Vector2(428.0, 438.0), Color(0.018, 0.045, 0.072, 0.94), Color(0.14, 0.58, 0.72, 0.50))

	add_child(_make_label("ДОСТУПНОЕ СНАРЯЖЕНИЕ", Vector2(88.0, 184.0), Vector2(232.0, 28.0), 13, Color(0.55, 0.83, 0.91)))
	for index in range(GameProgress.GADGET_DEFS.size()):
		var definition: Dictionary = GameProgress.GADGET_DEFS[index]
		var gadget_id := str(definition["id"])
		var button := _make_button("", Vector2(84.0, 222.0 + float(index) * 88.0), Vector2(238.0, 74.0), 13)
		button.icon = _get_gadget_texture(gadget_id)
		button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.expand_icon = true
		button.pressed.connect(_select_item.bind(gadget_id))
		_item_buttons[gadget_id] = button
		add_child(button)

	_title_label = _make_label("GADGET", Vector2(387.0, 186.0), Vector2(346.0, 34.0), 23, Color(0.96, 0.99, 1.0))
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_title_label)

	_selected_sprite = TextureRect.new()
	_selected_sprite.position = Vector2(422.0, 236.0)
	_selected_sprite.size = Vector2(280.0, 240.0)
	_selected_sprite.pivot_offset = _selected_sprite.size * 0.5
	_selected_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_selected_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_selected_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_selected_sprite.mouse_filter = Control.MOUSE_FILTER_STOP
	_selected_sprite.gui_input.connect(_on_sprite_gui_input)
	add_child(_selected_sprite)

	_name_label = _make_label("", Vector2(382.0, 486.0), Vector2(358.0, 30.0), 16, Color(0.78, 0.92, 1.0))
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_name_label)
	var rotate_hint := _make_label("ПОВОРАЧИВАЙ: ← / →  ИЛИ ПЕРЕТАСКИВАЙ", Vector2(382.0, 536.0), Vector2(358.0, 24.0), 11, Color(0.43, 0.66, 0.76))
	rotate_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(rotate_hint)

	add_child(_make_label("ХАРАКТЕРИСТИКИ", Vector2(810.0, 185.0), Vector2(360.0, 28.0), 13, Color(0.55, 0.83, 0.91)))
	_role_label = _make_label("", Vector2(810.0, 219.0), Vector2(370.0, 24.0), 11, Color(0.34, 0.85, 0.94))
	add_child(_role_label)
	_description_label = _make_label("", Vector2(810.0, 247.0), Vector2(370.0, 72.0), 13, Color(0.78, 0.85, 0.92))
	_description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_description_label)
	_level_label = _make_label("УРОВЕНЬ 0 / 5", Vector2(810.0, 324.0), Vector2(370.0, 26.0), 15, Color(1.0, 0.81, 0.37))
	add_child(_level_label)

	for row in range(3):
		var y := 361.0 + float(row) * 42.0
		var label := _make_label("", Vector2(810.0, y), Vector2(370.0, 20.0), 12, Color(0.83, 0.90, 0.96))
		add_child(label)
		_stat_labels.append(label)
		var back := ColorRect.new()
		back.position = Vector2(810.0, y + 22.0)
		back.size = Vector2(370.0, 5.0)
		back.color = Color(0.045, 0.10, 0.15)
		back.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(back)
		var fill := ColorRect.new()
		fill.position = back.position
		fill.size = Vector2(0.0, 5.0)
		fill.color = Color(0.22, 0.82, 0.92)
		fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(fill)
		_stat_bars.append(fill)

	_status_label = _make_label("", Vector2(810.0, 493.0), Vector2(370.0, 21.0), 11, Color(0.66, 0.76, 0.84))
	add_child(_status_label)
	_buy_button = _make_button("КУПИТЬ", Vector2(810.0, 520.0), Vector2(370.0, 42.0), 15)
	_buy_button.pressed.connect(_buy_selected)
	add_child(_buy_button)
	_select_button = _make_button("ВЫБРАТЬ", Vector2(810.0, 520.0), Vector2(178.0, 42.0), 14)
	_select_button.pressed.connect(_equip_selected)
	add_child(_select_button)
	_upgrade_button = _make_button("УЛУЧШИТЬ", Vector2(1002.0, 520.0), Vector2(178.0, 42.0), 13)
	_upgrade_button.pressed.connect(_upgrade_selected)
	add_child(_upgrade_button)

	var footer := _make_label("R — ПРИМЕНИТЬ ГАДЖЕТ     TAB / ESC — ЗАКРЫТЬ     F2 — СМЕНИТЬ ГЕРОЯ", Vector2(70.0, 638.0), Vector2(1140.0, 28.0), 12, Color(0.55, 0.70, 0.79))
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(footer)


func _get_gadget_texture(gadget_id: String) -> Texture2D:
	if not is_instance_valid(_atlas):
		return null
	var region := Vector2.ZERO
	match gadget_id:
		"web_shooters": region = Vector2(0.0, 0.0)
		"web_bomb": region = Vector2(256.0, 0.0)
		"impact_web": region = Vector2(0.0, 256.0)
		"spider_drone": region = Vector2(256.0, 256.0)
	var texture := AtlasTexture.new()
	texture.atlas = _atlas
	texture.region = Rect2(region, Vector2(256.0, 256.0))
	return texture


func _refresh_interface() -> void:
	if not is_instance_valid(_token_label):
		return
	_token_label.text = "БАНДИТСКИЕ ТОКЕНЫ  %d" % GameProgress.get_bandit_tokens()
	for definition_value in GameProgress.GADGET_DEFS:
		var definition: Dictionary = definition_value
		var gadget_id := str(definition["id"])
		var button: Button = _item_buttons.get(gadget_id)
		if not is_instance_valid(button):
			continue
		var owned := GameProgress.is_gadget_owned(gadget_id)
		var level := GameProgress.get_gadget_level(gadget_id)
		var selected := GameProgress.get_selected_gadget() == gadget_id
		var state_text := "УРОВЕНЬ %d" % level if owned else "ЗАКРЫТО"
		var marker := "ВЫБРАНО" if selected else ("ДОСТУПНО" if owned else "%d ТОКЕНОВ" % int(definition["cost"]))
		button.text = "%s\n%s  •  %s" % [str(definition["title"]), state_text, marker]
		button.add_theme_color_override("font_color", Color(0.98, 0.84, 0.48) if selected else (Color(0.88, 0.95, 1.0) if owned else Color(0.52, 0.62, 0.70)))

	var definition := GameProgress.get_gadget_definition(_selected_id)
	if definition.is_empty():
		return
	var owned := GameProgress.is_gadget_owned(_selected_id)
	var level := GameProgress.get_gadget_level(_selected_id)
	_title_label.text = str(definition["title"])
	_name_label.text = str(definition["name"])
	_role_label.text = str(definition["role"])
	_description_label.text = str(definition["description"])
	_level_label.text = "УРОВЕНЬ %d / 5" % level if owned else "НЕ ПРИОБРЕТЁН"
	_selected_sprite.texture = _get_gadget_texture(_selected_id)
	var maxed := level >= GameProgress.MAX_GADGET_LEVEL
	_status_label.text = ("ГОТОВ К ПРИМЕНЕНИЮ" if GameProgress.get_selected_gadget() == _selected_id else "НАЗНАЧЬ ЕГО НА КНОПКУ R") if owned else "ПОКУПКА ОТКРОЕТ ДОСТУП К ГАДЖЕТУ"
	_buy_button.visible = not owned
	_select_button.visible = owned
	_upgrade_button.visible = owned
	_select_button.text = "ВЫБРАНО" if GameProgress.get_selected_gadget() == _selected_id else "ВЫБРАТЬ"
	_select_button.disabled = GameProgress.get_selected_gadget() == _selected_id
	var upgrade_cost := GameProgress.get_gadget_upgrade_cost(_selected_id)
	_upgrade_button.text = "МАКС. УРОВЕНЬ" if maxed else "УЛУЧШИТЬ  •  %d" % upgrade_cost
	_upgrade_button.disabled = maxed or GameProgress.get_bandit_tokens() < upgrade_cost
	_buy_button.text = "КУПИТЬ  •  %d ТОКЕНОВ" % int(definition["cost"])
	_buy_button.disabled = GameProgress.get_bandit_tokens() < int(definition["cost"])

	var stat_names: Array[String]
	var stat_values: Array[float]
	match _selected_id:
		"web_shooters":
			stat_names = ["СКОРОСТЬ СНАРЯДА", "ПЕРЕЗАРЯДКА", "ДЛИТЕЛЬНОСТЬ СКОВЫВАНИЯ"]
			stat_values = [GameProgress.get_gadget_stat(_selected_id, "speed"), GameProgress.get_gadget_stat(_selected_id, "cooldown"), GameProgress.get_gadget_stat(_selected_id, "web_duration")]
		"web_bomb":
			stat_names = ["УРОН", "РАДИУС ВЗРЫВА", "ПЕРЕЗАРЯДКА"]
			stat_values = [GameProgress.get_gadget_stat(_selected_id, "damage"), GameProgress.get_gadget_stat(_selected_id, "radius"), GameProgress.get_gadget_stat(_selected_id, "cooldown")]
		"impact_web":
			stat_names = ["УРОН", "СКОРОСТЬ СНАРЯДА", "ПЕРЕЗАРЯДКА"]
			stat_values = [GameProgress.get_gadget_stat(_selected_id, "damage"), GameProgress.get_gadget_stat(_selected_id, "speed"), GameProgress.get_gadget_stat(_selected_id, "cooldown")]
		_:
			stat_names = ["УРОН ИМПУЛЬСА", "ВРЕМЯ РАБОТЫ", "ИНТЕРВАЛ АТАКИ"]
			stat_values = [GameProgress.get_gadget_stat(_selected_id, "damage"), GameProgress.get_gadget_stat(_selected_id, "duration"), GameProgress.get_gadget_stat(_selected_id, "interval")]
	for i in range(3):
		var value := stat_values[i]
		var ratio := 0.0
		var suffix := ""
		match _selected_id:
			"web_shooters":
				ratio = (value - (0.42 if i == 1 else (1.75 if i == 2 else 900.0))) / (0.42 if i == 1 else (0.8 if i == 2 else 210.0))
				suffix = "с" if i > 0 else " px/s"
			"web_bomb":
				ratio = (value - [21.0, 142.0, 8.5][i]) / [15.0, 35.0, 2.3][i]
				suffix = "с" if i == 2 else (" px" if i == 1 else "")
			"impact_web":
				ratio = (value - [34.0, 980.0, 5.8][i]) / [20.0, 240.0, 1.55][i]
				suffix = "с" if i == 2 else (" px/s" if i == 1 else "")
			_:
				ratio = (value - [6.0, 4.6, 0.62][i]) / [8.0, 1.4, 0.24][i]
				suffix = "с"
		ratio = clampf(ratio, 0.0, 1.0)
		_stat_labels[i].text = "%s     %.1f%s" % [stat_names[i], value, suffix]
		_stat_bars[i].size.x = 370.0 * ratio


func _select_item(gadget_id: String) -> void:
	_selected_id = gadget_id
	_spin_angle = 0.0
	_refresh_interface()


func _buy_selected() -> void:
	if GameProgress.purchase_gadget(_selected_id):
		_status_label.text = "ГАДЖЕТ ПРИОБРЕТЁН  ✓"
		_refresh_interface()


func _equip_selected() -> void:
	if GameProgress.select_gadget(_selected_id):
		_status_label.text = "НАЗНАЧЕН НА КНОПКУ R"
		_refresh_interface()


func _upgrade_selected() -> void:
	if GameProgress.upgrade_gadget(_selected_id):
		_status_label.text = "УЛУЧШЕНИЕ УСТАНОВЛЕНО  ✓"
		_refresh_interface()


func _show_gadgets() -> void:
	visible = true
	_refresh_interface()


func _open_skill_tree() -> void:
	var tree := SkillTreeScene.instantiate() as Control
	tree.return_to_pause = true
	tree.closed.connect(_on_skill_tree_closed)
	visible = false
	get_parent().add_child(tree)


func _on_skill_tree_closed() -> void:
	visible = true
	_refresh_interface()


func _on_sprite_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		_last_drag_x = event.position.x
		accept_event()
	elif event is InputEventMouseMotion and _dragging:
		var motion := event as InputEventMouseMotion
		_spin_angle += (motion.position.x - _last_drag_x) * 0.014
		_last_drag_x = motion.position.x
		accept_event()


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return
	if key.keycode in [KEY_ESCAPE, KEY_TAB]:
		_close()
		get_viewport().set_input_as_handled()
	elif key.keycode == KEY_LEFT:
		_spin_angle -= 0.55
		get_viewport().set_input_as_handled()
	elif key.keycode == KEY_RIGHT:
		_spin_angle += 0.55
		get_viewport().set_input_as_handled()


func _close() -> void:
	if _is_closing:
		return
	_is_closing = true
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.14)
	await tween.finished
	closed.emit()
	queue_free()


func _make_label(caption: String, pos: Vector2, dimensions: Vector2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = caption
	label.position = pos
	label.size = dimensions
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.005, 0.012, 0.025, 0.92))
	label.add_theme_constant_override("outline_size", 2)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _make_button(caption: String, pos: Vector2, dimensions: Vector2, font_size: int) -> Button:
	var button := Button.new()
	button.text = caption
	button.position = pos
	button.size = dimensions
	button.custom_minimum_size = dimensions
	button.flat = true
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", Color(0.88, 0.96, 1.0))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color(0.56, 0.94, 1.0))
	button.add_theme_stylebox_override("normal", _button_style(false))
	button.add_theme_stylebox_override("hover", _button_style(true))
	button.add_theme_stylebox_override("pressed", _button_style(true))
	button.add_theme_stylebox_override("focus", _button_style(true))
	return button


func _button_style(hovered: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.15, 0.22, 0.72 if hovered else 0.35)
	style.border_color = Color(0.19, 0.84, 0.96, 0.95 if hovered else 0.40)
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 5.0
	style.content_margin_bottom = 5.0
	return style


func _add_panel(pos: Vector2, dimensions: Vector2, fill: Color, edge: Color) -> void:
	var panel := Panel.new()
	panel.position = pos
	panel.size = dimensions
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
	style.shadow_size = 10
	panel.add_theme_stylebox_override("panel", style)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
