extends Control

const GAME_SCENE := "res://scenes/main.tscn"
const MENU_ACTIONS := [
	{"id":"continue","label":"ПРОДОЛЖИТЬ"},
	{"id":"new_game","label":"НОВАЯ ИГРА"},
	{"id":"load_game","label":"ЗАГРУЗИТЬ ИГРУ"},
	{"id":"settings","label":"НАСТРОЙКИ"},
	{"id":"credits","label":"АВТОРЫ"},
	{"id":"quit","label":"ВЫХОД"}
]

var _clock := 0.0
var _screen := "splash"
var _subpage := ""
var _transitioning := false
var _menu_buttons: Array[Button] = []
var _content_root: Control
var _press_prompt: Label
var _logo_marvel: Label
var _logo_title: Label
var _fade_rect: ColorRect
var _status_label: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_base()
	SoundFX.set_music_theme("heroic_city")
	grab_focus()


func _process(delta: float) -> void:
	_clock += delta
	queue_redraw()


func _input(event: InputEvent) -> void:
	if _screen != "splash" or _transitioning:
		return
	var accept := false
	if event is InputEventKey:
		var key := event as InputEventKey
		accept = key.pressed and not key.echo
	elif event is InputEventMouseButton:
		accept = (event as InputEventMouseButton).pressed
	elif event is InputEventJoypadButton:
		accept = (event as InputEventJoypadButton).pressed
	if accept:
		_reveal_main_menu()
		get_viewport().set_input_as_handled()


func _build_base() -> void:
	var marvel_badge := ColorRect.new()
	marvel_badge.position = Vector2(86.0,205.0)
	marvel_badge.size = Vector2(142.0,43.0)
	marvel_badge.color = Color(0.88,0.02,0.08,0.98)
	add_child(marvel_badge)

	_logo_marvel = Label.new()
	_logo_marvel.text = "MARVEL"
	_logo_marvel.position = Vector2(86.0, 205.0)
	_logo_marvel.size = Vector2(142.0, 43.0)
	_logo_marvel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_logo_marvel.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_logo_marvel.add_theme_font_size_override("font_size", 29)
	_logo_marvel.add_theme_color_override("font_color", Color.WHITE)
	_logo_marvel.add_theme_color_override("font_outline_color", Color(0.62, 0.02, 0.06))
	_logo_marvel.add_theme_constant_override("outline_size", 3)
	add_child(_logo_marvel)

	_logo_title = Label.new()
	_logo_title.text = "SPIDER-MAN"
	_logo_title.position = Vector2(76.0, 252.0)
	_logo_title.size = Vector2(790.0, 132.0)
	_logo_title.add_theme_font_size_override("font_size", 94)
	_logo_title.add_theme_color_override("font_color", Color(1.0, 0.985, 0.95))
	_logo_title.add_theme_color_override("font_outline_color", Color(0.23, 0.055, 0.07, 0.88))
	_logo_title.add_theme_constant_override("outline_size", 7)
	_logo_title.add_theme_constant_override("shadow_offset_x", 4)
	_logo_title.add_theme_constant_override("shadow_offset_y", 7)
	_logo_title.add_theme_color_override("font_shadow_color", Color(0.12, 0.018, 0.04, 0.88))
	add_child(_logo_title)

	_press_prompt = Label.new()
	_press_prompt.text = "◉   НАЖМИТЕ ЛЮБУЮ КНОПКУ"
	_press_prompt.position = Vector2(94.0, 432.0)
	_press_prompt.size = Vector2(440.0, 48.0)
	_press_prompt.add_theme_font_size_override("font_size", 22)
	_press_prompt.add_theme_color_override("font_color", Color(1.0, 0.94, 0.86))
	_press_prompt.add_theme_color_override("font_outline_color", Color(0.06, 0.04, 0.07, 0.9))
	_press_prompt.add_theme_constant_override("outline_size", 4)
	add_child(_press_prompt)

	_content_root = Control.new()
	_content_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_content_root.mouse_filter = Control.MOUSE_FILTER_PASS
	_content_root.visible = false
	add_child(_content_root)

	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.005, 0.01, 0.025, 0.0)
	_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade_rect)


func _draw() -> void:
	var size := get_viewport_rect().size
	var width := size.x
	var height := size.y
	# Sunset sky: smooth horizontal bands make the hand-painted skyline feel deep.
	for band in range(36):
		var ratio := float(band) / 35.0
		var color := Color(0.045, 0.085, 0.15).lerp(Color(0.87, 0.46, 0.30), ratio)
		color = color.lerp(Color(0.98, 0.72, 0.48), pow(ratio, 2.2) * 0.38)
		draw_rect(Rect2(0.0, float(band) * height / 36.0, width, height / 36.0 + 2.0), color, true)
	# Distant sun and atmospheric glow.
	var sun := Vector2(width * 0.74, height * 0.31)
	for ring in range(9, 0, -1):
		var radius := float(ring) * 40.0 + 28.0
		draw_circle(sun, radius, Color(1.0, 0.72, 0.48, 0.022))
	draw_circle(sun, 66.0, Color(1.0, 0.86, 0.68, 0.84))
	draw_circle(sun, 55.0, Color(1.0, 0.91, 0.78, 0.76))
	# High clouds drift slowly behind the buildings.
	for cloud in range(5):
		var cloud_x := fposmod(float(cloud) * 310.0 + _clock * (7.0 + float(cloud)), width + 440.0) - 220.0
		var cloud_y := 100.0 + float((cloud * 67) % 190)
		var cloud_color := Color(0.98, 0.78, 0.68, 0.055 if cloud % 2 == 0 else 0.035)
		draw_line(Vector2(cloud_x, cloud_y), Vector2(cloud_x + 165.0, cloud_y - 9.0), cloud_color, 13.0)
		draw_line(Vector2(cloud_x + 55.0, cloud_y + 12.0), Vector2(cloud_x + 235.0, cloud_y + 3.0), cloud_color, 8.0)
	# Distant Manhattan layers.
	_draw_city_layer(width, height, 0.63, 0.25, 0.19, 0.26, 19, 0.18)
	_draw_city_layer(width, height, 0.72, 0.16, 0.13, 0.22, 27, 0.36)
	_draw_city_layer(width, height, 0.84, 0.105, 0.095, 0.19, 35, 0.62)
	# Foreground roof and railing frame the character.
	draw_rect(Rect2(0.0, height * 0.91, width, height * 0.09), Color(0.035, 0.042, 0.065))
	draw_rect(Rect2(0.0, height * 0.91, width, 5.0), Color(0.19, 0.23, 0.30))
	draw_line(Vector2(0.0, height * 0.89), Vector2(width, height * 0.89), Color(0.07, 0.09, 0.13), 4.0)
	for x in [80.0, 390.0, 720.0, 1120.0]:
		draw_line(Vector2(x, height * 0.89), Vector2(x, height), Color(0.025, 0.03, 0.05), 8.0)
	# Subtle web strands in the upper-right corner.
	for i in range(7):
		var origin := Vector2(width * 0.81 + float(i) * 19.0, 0.0)
		draw_line(origin, Vector2(width * 0.77 + float(i) * 26.0, height * 0.24), Color(0.91, 0.82, 0.75, 0.13), 1.0)
	draw_arc(Vector2(width * 0.925, 96.0), 155.0, 0.1, 1.65, 42, Color(0.91, 0.82, 0.75, 0.11), 1.0)
	# A stylized, cel-shaded Spider-Man silhouette on the right, gently breathing.
	_draw_menu_spider(Vector2(width * 0.79, height * 0.75), 1.55)
	# Vignette brings the title forward without putting a panel behind it.
	for side in range(12):
		var alpha := 0.016 * float(12 - side) / 12.0
		draw_rect(Rect2(0.0, float(side) * 6.0, width, 2.0), Color(0.015, 0.025, 0.05, alpha), true)
	draw_rect(Rect2(0.0, 0.0, width, height), Color(0.015, 0.02, 0.04, 0.07), false, 1.0)


func _draw_city_layer(width: float, height: float, baseline: float, min_height: float, max_height: float, color_mix: float, count: int, parallax: float) -> void:
	var base_y := height * baseline
	for i in range(count):
		var seed := float(i)
		var building_width := 42.0 + float((i * 19) % 37)
		var raw_height := min_height + fposmod(float(i * 37 + 13), 97.0) / 97.0 * (max_height - min_height)
		var building_height := height * raw_height
		var offset := fposmod(seed * 89.0 + _clock * parallax * 2.5, width + 140.0) - 70.0
		var x := offset + float(i) * (width + 140.0) / float(count)
		var building_color := Color(0.10, 0.12, 0.18).lerp(Color(0.12, 0.075, 0.085), color_mix)
		draw_rect(Rect2(x, base_y - building_height, building_width, building_height), building_color)
		draw_rect(Rect2(x, base_y - building_height, building_width, 4.0), Color(0.24, 0.19, 0.20, 0.72))
		if i % 4 == 0:
			draw_rect(Rect2(x + building_width * 0.42, base_y - building_height - 18.0, 8.0, 18.0), building_color.darkened(0.15))
		var rows := int(building_height / 21.0)
		for row in range(rows):
			for column in range(int(building_width / 13.0)):
				var light_phase := sin(_clock * 1.1 + float(i * 11 + row * 5 + column * 3))
				var lit := fposmod(float(i * 13 + row * 7 + column * 3), 5.0) < 2.6
				if lit:
					var light_alpha := 0.32 + maxf(0.0, light_phase) * 0.14
					draw_rect(Rect2(x + 7.0 + float(column) * 13.0, base_y - building_height + 12.0 + float(row) * 21.0, 4.0, 7.0), Color(1.0, 0.65, 0.36, light_alpha))
	# Low haze softens the transition between skyline and rooftop.
	draw_rect(Rect2(0.0, base_y - 24.0, width, 50.0), Color(0.98, 0.62, 0.43, 0.055), true)


func _draw_menu_spider(anchor: Vector2, scale: float) -> void:
	draw_set_transform(anchor + Vector2(0.0, sin(_clock * 1.7) * 2.8), -0.12 + sin(_clock * 0.65) * 0.018, Vector2(scale, scale))
	var ink := Color(0.016, 0.018, 0.035)
	var red := Color(0.67, 0.075, 0.105)
	var red_light := Color(0.92, 0.18, 0.16)
	var blue := Color(0.045, 0.075, 0.16)
	var blue_light := Color(0.13, 0.20, 0.33)
	# Back arm: hand catches an off-screen web line.
	_draw_hero_limb(Vector2(10.0, -99.0), Vector2(76.0, -127.0), blue, ink, 19.0)
	_draw_hero_limb(Vector2(76.0, -127.0), Vector2(142.0, -171.0), red, ink, 15.0)
	draw_line(Vector2(142.0, -171.0), Vector2(204.0, -212.0), Color(0.95, 0.89, 0.82, 0.55), 1.4)
	# Torso angled towards the camera.
	var torso := PackedVector2Array([
		Vector2(-27.0,-116.0), Vector2(12.0,-130.0), Vector2(43.0,-100.0),
		Vector2(33.0,-33.0), Vector2(9.0,15.0), Vector2(-32.0,-7.0),
		Vector2(-52.0,-58.0)
	])
	draw_polygon(torso, PackedColorArray([red]))
	draw_polygon(PackedVector2Array([
		Vector2(9.0,-126.0), Vector2(37.0,-101.0), Vector2(33.0,-33.0),
		Vector2(9.0,15.0), Vector2(-4.0,-5.0), Vector2(6.0,-49.0)
	]), PackedColorArray([red_light.darkened(0.20)]))
	draw_polyline(PackedVector2Array([torso[0],torso[1],torso[2],torso[3],torso[4],torso[5],torso[6],torso[0]]), ink, 4.0)
	# Chest spider emblem.
	draw_line(Vector2(-4,-75), Vector2(0,-54), Color(0.88,0.85,0.78), 3.0)
	draw_line(Vector2(0,-54), Vector2(-18,-45), Color(0.88,0.85,0.78), 2.0)
	draw_line(Vector2(0,-54), Vector2(18,-45), Color(0.88,0.85,0.78), 2.0)
	# One leg is tucked in, the other extends into the foreground.
	_draw_hero_limb(Vector2(-27.0, -2.0), Vector2(-72.0, 38.0), blue, ink, 22.0)
	_draw_hero_limb(Vector2(-72.0, 38.0), Vector2(-35.0, 86.0), blue_light, ink, 19.0)
	_draw_hero_limb(Vector2(18.0, -3.0), Vector2(63.0, 23.0), blue, ink, 23.0)
	_draw_hero_limb(Vector2(63.0, 23.0), Vector2(121.0, 82.0), red, ink, 20.0)
	# Near arm hangs down from the shoulder to the web-shooter hand.
	_draw_hero_limb(Vector2(-35.0, -98.0), Vector2(-70.0, -49.0), blue, ink, 18.0)
	_draw_hero_limb(Vector2(-70.0, -49.0), Vector2(-57.0, 14.0), red, ink, 14.0)
	# Mask with bold white lenses.
	draw_circle(Vector2(-7.0, -156.0), 34.0, ink)
	draw_circle(Vector2(-7.0, -156.0), 30.0, red)
	draw_polygon(PackedVector2Array([
		Vector2(-30.0,-159.0),Vector2(-19.0,-174.0),Vector2(-7.0,-169.0),
		Vector2(-10.0,-150.0),Vector2(-23.0,-145.0)
	]), PackedColorArray([Color(0.95,0.91,0.83)]))
	draw_polygon(PackedVector2Array([
		Vector2(0.0,-169.0),Vector2(18.0,-177.0),Vector2(31.0,-163.0),
		Vector2(22.0,-146.0),Vector2(7.0,-147.0)
	]), PackedColorArray([Color(0.95,0.91,0.83)]))
	# Subtle web tracery over the mask and chest.
	for i in range(5):
		draw_line(Vector2(-29.0 + float(i) * 11.0, -181.0), Vector2(-24.0 + float(i) * 12.0, -132.0), Color(0.08,0.025,0.035,0.55), 1.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_hero_limb(a: Vector2, b: Vector2, color: Color, outline: Color, width: float) -> void:
	draw_line(a, b, outline, width + 6.0)
	draw_line(a, b, color, width)
	draw_line(a + Vector2(-1.5,-2.0), b + Vector2(-1.5,-2.0), color.lightened(0.18), maxf(1.2, width * 0.12))


func _reveal_main_menu() -> void:
	if _screen != "splash":
		return
	_screen = "menu"
	_press_prompt.visible = false
	_build_menu()
	_content_root.visible = true
	_content_root.modulate.a = 0.0
	_logo_marvel.modulate.a = 0.0
	_logo_title.modulate.a = 0.0
	var tween := create_tween().set_parallel(true)
	tween.tween_property(_content_root, "modulate:a", 1.0, 0.85).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(_logo_marvel, "modulate:a", 1.0, 0.65).set_delay(0.08)
	tween.tween_property(_logo_title, "modulate:a", 1.0, 0.7).set_delay(0.04)
	_logo_title.position.y = 236.0
	tween.tween_property(_logo_title, "position:y", 252.0, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	SoundFX.play_story_sfx("soft_transition", 0.03, -13.0)
	await tween.finished
	if not _menu_buttons.is_empty():
		_menu_buttons[0].grab_focus()


func _build_menu() -> void:
	_clear_content()
	_subpage = ""
	var list := VBoxContainer.new()
	list.position = Vector2(88.0, 420.0)
	list.size = Vector2(460.0, 284.0)
	list.add_theme_constant_override("separation", 1)
	_content_root.add_child(list)
	for item in MENU_ACTIONS:
		var button := _make_menu_button(str(item["label"]))
		button.disabled = str(item["id"]) == "continue" and not GameProgress.has_any_save()
		button.pressed.connect(_on_menu_action.bind(str(item["id"])))
		list.add_child(button)
		_menu_buttons.append(button)
	_style_button_focus_chain(list)
	var hint := _make_label("↑ / ↓  ВЫБОР     ENTER  ПОДТВЕРДИТЬ", 92.0, 680.0, 500.0, 24.0, 13, Color(0.79,0.84,0.9,0.76))
	_content_root.add_child(hint)


func _make_menu_button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(450.0, 46.0)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.flat = true
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", 23)
	button.add_theme_color_override("font_color", Color(0.96,0.96,0.95))
	button.add_theme_color_override("font_hover_color", Color(0.34,0.94,1.0))
	button.add_theme_color_override("font_pressed_color", Color(1.0,0.72,0.56))
	button.add_theme_color_override("font_disabled_color", Color(0.56,0.59,0.64,0.5))
	button.add_theme_stylebox_override("normal", _empty_style())
	button.add_theme_stylebox_override("hover", _hover_style())
	button.add_theme_stylebox_override("pressed", _pressed_style())
	button.add_theme_stylebox_override("focus", _focus_style())
	button.mouse_entered.connect(_on_button_hover)
	return button


func _empty_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0,0,0,0)
	style.content_margin_left = 16.0
	style.content_margin_right = 14.0
	return style


func _hover_style() -> StyleBoxFlat:
	var style := _empty_style()
	style.bg_color = Color(0.035,0.48,0.62,0.13)
	style.border_width_left = 3
	style.border_color = Color(0.24,0.88,1.0,0.9)
	return style


func _pressed_style() -> StyleBoxFlat:
	var style := _empty_style()
	style.bg_color = Color(0.04,0.42,0.58,0.22)
	style.border_width_left = 4
	style.border_color = Color(0.5,0.96,1.0,1.0)
	return style


func _focus_style() -> StyleBoxFlat:
	return _hover_style()


func _style_button_focus_chain(container: VBoxContainer) -> void:
	for i in range(container.get_child_count()):
		var button := container.get_child(i) as Button
		if button == null:
			continue
		if i + 1 < container.get_child_count():
			button.focus_neighbor_bottom = button.get_path_to(container.get_child(i + 1))
		if i > 0:
			button.focus_neighbor_top = button.get_path_to(container.get_child(i - 1))


func _on_button_hover() -> void:
	SoundFX.play_story_sfx("dialogue_tick", 0.02, -19.0)


func _on_menu_action(action: String) -> void:
	if _transitioning:
		return
	match action:
		"continue":
			var latest := GameProgress.get_latest_slot()
			if latest > 0 and GameProgress.load_game_slot(latest):
				_launch_game()
		"new_game":
			_show_slot_screen("new_game")
		"load_game":
			_show_slot_screen("load_game")
		"settings":
			_show_settings()
		"credits":
			_show_credits()
		"quit":
			_confirm_quit()


func _show_slot_screen(mode: String) -> void:
	_subpage = mode
	_clear_content()
	var root := _make_subpage_root("НОВАЯ ИСТОРИЯ" if mode == "new_game" else "ЗАГРУЗКА ИСТОРИИ")
	_content_root.add_child(root)
	var explanation := _make_label(
		"ВЫБЕРИ СЛОТ ДЛЯ НОВОГО ПРОХОЖДЕНИЯ" if mode == "new_game" else "ВЫБЕРИ СОХРАНЕНИЕ",
		0.0, 58.0, 650.0, 32.0, 16, Color(0.63,0.83,0.9)
	)
	root.add_child(explanation)
	for slot in range(1, GameProgress.SLOT_COUNT + 1):
		var info := GameProgress.get_slot_info(slot)
		var caption := ""
		if bool(info.get("exists", false)):
			caption = "СЛОТ %d   •   УРОВЕНЬ %d   •   %s   •   %s" % [
				slot, int(info.get("level",1)), str(info.get("mission","ГОРОД")),
				GameProgress.get_playtime_label(int(info.get("playtime_seconds",0)))
			]
		else:
			caption = "СЛОТ %d   •   ПУСТО" % slot
		var button := _make_menu_button(caption)
		button.custom_minimum_size = Vector2(650.0, 50.0)
		var exists := bool(info.get("exists", false))
		button.disabled = mode == "load_game" and not exists
		button.pressed.connect(_on_slot_selected.bind(slot, mode, exists))
		root.add_child(button)
	var back := _make_menu_button("← НАЗАД")
	back.custom_minimum_size = Vector2(650.0, 44.0)
	back.pressed.connect(_build_menu)
	root.add_child(back)
	back.grab_focus()


func _on_slot_selected(slot: int, mode: String, occupied: bool) -> void:
	if mode == "load_game":
		if GameProgress.load_game_slot(slot):
			_launch_game()
		return
	if occupied:
		_confirm_overwrite(slot)
	else:
		if GameProgress.begin_new_game(slot):
			_launch_game()


func _confirm_overwrite(slot: int) -> void:
	_clear_content()
	var root := _make_subpage_root("ПЕРЕЗАПИСАТЬ СЛОТ %d?" % slot)
	_content_root.add_child(root)
	root.add_child(_make_label("Старое прохождение будет заменено новым.",0.0,60.0,650.0,32.0,16,Color(0.8,0.83,0.88)))
	var yes := _make_menu_button("ПЕРЕЗАПИСАТЬ")
	yes.pressed.connect(func(): 
		if GameProgress.begin_new_game(slot):
			_launch_game()
	)
	root.add_child(yes)
	var no := _make_menu_button("ОТМЕНА")
	no.pressed.connect(func(): _show_slot_screen("new_game"))
	root.add_child(no)
	yes.grab_focus()


func _show_settings() -> void:
	_subpage = "settings"
	_clear_content()
	var root := _make_subpage_root("НАСТРОЙКИ")
	_content_root.add_child(root)
	root.add_child(_make_label("ГРОМКОСТЬ",0.0,64.0,240.0,32.0,16,Color(0.69,0.87,0.93)))
	var volume_row := HBoxContainer.new()
	volume_row.position = Vector2(0.0,108.0)
	volume_row.size = Vector2(590.0,54.0)
	root.add_child(volume_row)
	var volume := HSlider.new()
	volume.min_value = 0.0
	volume.max_value = 1.0
	volume.step = 0.01
	volume.value = float(GameProgress.settings.get("master_volume",0.82))
	volume.custom_minimum_size = Vector2(360.0,42.0)
	volume.value_changed.connect(GameProgress.set_master_volume)
	volume_row.add_child(volume)
	var percent := _make_label("%d%%" % int(volume.value * 100.0),0.0,0.0,100.0,38.0,16,Color.WHITE)
	volume.value_changed.connect(func(value: float): percent.text = "%d%%" % int(value * 100.0))
	volume_row.add_child(percent)
	var fullscreen := CheckButton.new()
	fullscreen.text = "ПОЛНЫЙ ЭКРАН"
	fullscreen.position = Vector2(0.0,174.0)
	fullscreen.button_pressed = bool(GameProgress.settings.get("fullscreen",false))
	fullscreen.add_theme_font_size_override("font_size",18)
	fullscreen.toggled.connect(GameProgress.toggle_fullscreen)
	root.add_child(fullscreen)
	var back := _make_menu_button("← НАЗАД")
	back.position = Vector2(0.0,250.0)
	back.custom_minimum_size = Vector2(590.0,48.0)
	back.pressed.connect(_build_menu)
	root.add_child(back)
	back.grab_focus()


func _show_credits() -> void:
	_subpage = "credits"
	_clear_content()
	var root := _make_subpage_root("АВТОРЫ")
	_content_root.add_child(root)
	root.add_child(_make_label("НЕЗАВИСИМЫЙ ФАН-ПРОЕКТ",0.0,66.0,620.0,30.0,16,Color(0.62,0.84,0.92)))
	root.add_child(_make_label("Разработка и сценарий\nТворческая команда Spider-Man: Comic Chaos",0.0,112.0,680.0,82.0,21,Color(0.96,0.95,0.91)))
	root.add_child(_make_label("Создано на Godot Engine.\nMarvel и Spider-Man принадлежат их правообладателям.",0.0,216.0,680.0,56.0,14,Color(0.68,0.73,0.8)))
	var back := _make_menu_button("← НАЗАД")
	back.position = Vector2(0.0,300.0)
	back.custom_minimum_size = Vector2(590.0,48.0)
	back.pressed.connect(_build_menu)
	root.add_child(back)
	back.grab_focus()


func _confirm_quit() -> void:
	_clear_content()
	var root := _make_subpage_root("ВЫЙТИ ИЗ ИГРЫ?")
	_content_root.add_child(root)
	root.add_child(_make_label("Прогресс сохранён в выбранном слоте.",0.0,60.0,650.0,30.0,16,Color(0.75,0.82,0.88)))
	var yes := _make_menu_button("ВЫХОД")
	yes.pressed.connect(get_tree().quit)
	root.add_child(yes)
	var no := _make_menu_button("ОСТАТЬСЯ")
	no.pressed.connect(_build_menu)
	root.add_child(no)
	no.grab_focus()


func _make_subpage_root(title_text: String) -> VBoxContainer:
	var root := VBoxContainer.new()
	root.position = Vector2(90.0,390.0)
	root.size = Vector2(700.0,320.0)
	root.add_theme_constant_override("separation",8)
	var title := _make_label(title_text,0.0,0.0,700.0,48.0,30,Color(1.0,0.96,0.91))
	root.add_child(title)
	return root


func _make_label(caption: String, x: float, y: float, width: float, height: float, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = caption
	label.position = Vector2(x,y)
	label.size = Vector2(width,height)
	label.custom_minimum_size = Vector2(width,height)
	label.add_theme_font_size_override("font_size",font_size)
	label.add_theme_color_override("font_color",color)
	label.add_theme_color_override("font_outline_color",Color(0.015,0.02,0.035,0.85))
	label.add_theme_constant_override("outline_size",3)
	return label


func _clear_content() -> void:
	_menu_buttons.clear()
	for child in _content_root.get_children():
		child.queue_free()


func _launch_game() -> void:
	if _transitioning:
		return
	_transitioning = true
	_fade_rect.color.a = 0.0
	var tween := create_tween()
	tween.tween_property(_fade_rect, "color:a", 1.0, 0.72).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	SoundFX.play_story_sfx("soft_transition",0.02,-17.0)
	await tween.finished
	get_tree().change_scene_to_file(GAME_SCENE)
