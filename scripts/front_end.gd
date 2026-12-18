extends Control

const GAME_SCENE := "res://scenes/main.tscn"
const SpiderManScene := preload("res://scenes/spider_man.tscn")
const MENU_SKY_TOP := Color(0.68, 0.57, 0.59)
const MENU_SKY_MID := Color(0.88, 0.59, 0.46)
const MENU_SKY_HORIZON := Color(1.0, 0.68, 0.43)
const SKYLINE_BASELINE := 0.885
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
var _menu_spider_root: Node2D
var _menu_spider: CharacterBody2D


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_base()
	_layout_menu_spider()
	SoundFX.set_music_theme("heroic_city")
	grab_focus()


func _process(delta: float) -> void:
	_clock += delta
	_layout_menu_spider()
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

	# The title character is the real in-game player scene, not a second hand-drawn lookalike.
	_menu_spider_root = Node2D.new()
	_menu_spider_root.z_index = 8
	add_child(_menu_spider_root)
	_menu_spider = SpiderManScene.instantiate() as CharacterBody2D
	_menu_spider.name = "TitleScreenSpiderMan"
	_menu_spider.z_index = 1
	_menu_spider_root.add_child(_menu_spider)
	_menu_spider.configure_menu_showcase()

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


func _layout_menu_spider() -> void:
	if not is_instance_valid(_menu_spider_root):
		return
	var viewport_size := get_viewport_rect().size
	var responsive_scale := minf(viewport_size.x / 1280.0, viewport_size.y / 720.0)
	_menu_spider_root.position = Vector2(viewport_size.x * 0.70, viewport_size.y * 0.91 + sin(_clock * 1.65) * 2.2 * responsive_scale)
	_menu_spider_root.scale = Vector2.ONE * (4.35 * responsive_scale)
	_menu_spider_root.rotation = -0.055 + sin(_clock * 0.62) * 0.018


func _draw() -> void:
	var size := get_viewport_rect().size
	var width := size.x
	var height := size.y
	var responsive_scale := minf(width / 1280.0, height / 720.0)

	# Insomniac-inspired golden-hour sky: pale rose-peach above, luminous orange at the horizon.
	# A single continuous two-stage gradient avoids the visible dark blue late-evening cast.
	for band in range(112):
		var ratio := float(band) / 111.0
		var color: Color
		if ratio <= 0.58:
			color = MENU_SKY_TOP.lerp(MENU_SKY_MID, _smoothstep(0.0, 0.58, ratio))
		else:
			color = MENU_SKY_MID.lerp(MENU_SKY_HORIZON, _smoothstep(0.58, 1.0, ratio))
		# Gentle warm lift keeps the upper sky luminous without washing out the title.
		color = color.lerp(Color(1.0, 0.79, 0.65), _smoothstep(0.18, 0.92, ratio) * 0.12)
		draw_rect(Rect2(0.0, float(band) * height / 112.0, width, height / 112.0 + 1.0), color, true)

	# Soft atmospheric light, placed to frame Peter rather than form a halo behind his head.
	var sun := Vector2(width * 0.585, height * 0.345)
	for ring in range(20, 0, -1):
		var radius := float(ring) * 21.0 * responsive_scale + 28.0 * responsive_scale
		draw_circle(sun, radius, Color(1.0, 0.55, 0.29, 0.010))
	draw_circle(sun, 104.0 * responsive_scale, Color(1.0, 0.62, 0.36, 0.12))
	draw_circle(sun, 66.0 * responsive_scale, Color(1.0, 0.75, 0.52, 0.30))
	draw_circle(sun, 55.0 * responsive_scale, Color(1.0, 0.85, 0.67, 0.94))
	draw_circle(sun, 48.0 * responsive_scale, Color(1.0, 0.91, 0.77, 0.97))
	for ray in range(9):
		var angle := -1.02 + float(ray) * 0.25
		var start := sun + Vector2(cos(angle), sin(angle)) * 78.0 * responsive_scale
		var finish := sun + Vector2(cos(angle), sin(angle)) * (155.0 + float(ray % 3) * 24.0) * responsive_scale
		draw_line(start, finish, Color(1.0, 0.75, 0.57, 0.045), 2.0 * responsive_scale)

	# Soft, layered cloud bands replace the old hard horizontal streaks.
	for cloud in range(7):
		var cloud_x := fposmod(float(cloud) * 295.0 + _clock * (5.0 + float(cloud % 3)), width + 520.0) - 260.0
		var cloud_y := height * (0.18 + float((cloud * 13) % 31) / 100.0)
		var cloud_width := (145.0 + float((cloud * 37) % 100)) * responsive_scale
		var cloud_tint := Color(1.0, 0.79, 0.67, 0.048 if cloud % 2 == 0 else 0.032)
		draw_line(Vector2(cloud_x, cloud_y), Vector2(cloud_x + cloud_width, cloud_y - 4.0 * responsive_scale), cloud_tint, 15.0 * responsive_scale)
		draw_line(Vector2(cloud_x + 28.0 * responsive_scale, cloud_y + 7.0 * responsive_scale), Vector2(cloud_x + cloud_width * 0.78, cloud_y + 4.0 * responsive_scale), cloud_tint, 8.0 * responsive_scale)

	# Every building shares one street datum. The skyline reads as a connected city, not floating strips.
	var skyline_base := SKYLINE_BASELINE
	_draw_city_layer(width, height, skyline_base, 0.10, 0.22, 0.14, 43, 0.12)
	_draw_signature_new_york_tower(width, height, skyline_base, responsive_scale)
	_draw_city_layer(width, height, skyline_base, 0.15, 0.34, 0.31, 31, 0.28)
	_draw_city_layer(width, height, skyline_base, 0.20, 0.47, 0.48, 21, 0.47)

	# Connect the bases into one continuous lower city mass before the rooftop foreground.
	var skyline_y := height * skyline_base
	draw_rect(Rect2(0.0, skyline_y, width, height * 0.035), Color(0.075, 0.064, 0.079), true)
	draw_line(Vector2(0.0, skyline_y), Vector2(width, skyline_y), Color(0.48, 0.30, 0.25, 0.42), 2.0 * responsive_scale)
	for haze in range(7):
		var alpha := 0.026 * (1.0 - float(haze) / 7.0)
		draw_rect(Rect2(0.0, skyline_y - float(haze) * 7.0 * responsive_scale, width, 8.0 * responsive_scale), Color(1.0, 0.58, 0.40, alpha), true)

	# Rooftop deck establishes a clear physical ground plane underneath Peter's feet.
	var roof_y := height * 0.91
	draw_rect(Rect2(0.0, roof_y, width, height - roof_y), Color(0.018, 0.024, 0.039), true)
	draw_rect(Rect2(0.0, roof_y, width, 7.0 * responsive_scale), Color(0.095, 0.12, 0.16), true)
	draw_line(Vector2(0.0, roof_y), Vector2(width, roof_y), Color(0.36, 0.39, 0.43, 0.88), 2.0 * responsive_scale)
	draw_rect(Rect2(0.0, roof_y + 17.0 * responsive_scale, width, 2.0 * responsive_scale), Color(0.07, 0.085, 0.11, 0.9), true)
	var rail_y := roof_y - 22.0 * responsive_scale
	draw_line(Vector2(0.0, rail_y), Vector2(width, rail_y), Color(0.045, 0.055, 0.073, 0.98), 5.0 * responsive_scale)
	draw_line(Vector2(0.0, rail_y - 3.0 * responsive_scale), Vector2(width, rail_y - 3.0 * responsive_scale), Color(0.30, 0.32, 0.36, 0.55), 1.2 * responsive_scale)
	var rail_step := maxi(1, int(310.0 * responsive_scale))
	for x in range(0, int(width) + 1, rail_step):
		draw_line(Vector2(float(x) + 78.0 * responsive_scale, rail_y), Vector2(float(x) + 78.0 * responsive_scale, roof_y + 2.0 * responsive_scale), Color(0.035, 0.045, 0.06, 0.98), 6.0 * responsive_scale)

	# Distant web filaments add depth without crossing the logo or the hero.
	for i in range(5):
		var origin := Vector2(width * 0.91 + float(i) * 17.0 * responsive_scale, 0.0)
		var end := Vector2(width * 0.90 + float(i) * 14.0 * responsive_scale, height * 0.19)
		draw_line(origin, end, Color(0.94, 0.83, 0.77, 0.075), 1.0 * responsive_scale)

	# A quiet vignette and slow dust motes keep the title readable.
	for side in range(18):
		var alpha := 0.018 * float(18 - side) / 18.0
		draw_rect(Rect2(0.0, float(side) * 3.0 * responsive_scale, width, 2.0 * responsive_scale), Color(0.012, 0.022, 0.045, alpha), true)
	for dust in range(18):
		var dx := fposmod(float(dust * 137) + _clock * (4.0 + float(dust % 4)), width)
		var dy := fposmod(float(dust * 71), height * 0.74)
		draw_circle(Vector2(dx, dy), 1.0 * responsive_scale, Color(1.0, 0.79, 0.62, 0.13))


func _smoothstep(edge_a: float, edge_b: float, value: float) -> float:
	var t := clampf((value - edge_a) / (edge_b - edge_a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


func _draw_city_layer(width: float, height: float, baseline: float, min_height: float, max_height: float, color_mix: float, count: int, parallax: float) -> void:
	var base_y := height * baseline
	var segment := (width + 170.0) / float(maxi(1, count))
	for i in range(count):
		var seed := float(i)
		var building_width := segment * (0.53 + fposmod(float(i * 19 + 7), 37.0) / 100.0)
		var raw_height := min_height + fposmod(float(i * 37 + 13), 97.0) / 97.0 * (max_height - min_height)
		var building_height := height * raw_height
		var offset := fposmod(seed * 89.0 + _clock * parallax * 2.2, segment * 0.42) - segment * 0.21
		var x := seed * segment - 50.0 + offset
		var building_color := Color(0.095, 0.075, 0.092).lerp(Color(0.24, 0.12, 0.078), color_mix)
		var body := Rect2(x, base_y - building_height, building_width, building_height)
		draw_rect(body, building_color, true)
		draw_rect(Rect2(x + building_width * 0.76, body.position.y, building_width * 0.24, building_height), building_color.darkened(0.32), true)
		draw_rect(Rect2(x, body.position.y, building_width, 3.0 * height / 720.0), Color(0.38, 0.26, 0.24, 0.46), true)
		if i % 5 == 0:
			draw_rect(Rect2(x + building_width * 0.36, body.position.y - 13.0 * height / 720.0, 5.0 * height / 720.0, 13.0 * height / 720.0), building_color.darkened(0.24), true)
		if i % 7 == 2:
			draw_rect(Rect2(x + building_width * 0.18, body.position.y - 7.0 * height / 720.0, building_width * 0.64, 7.0 * height / 720.0), building_color.lightened(0.10), true)
		var rows := maxi(1, int(building_height / (21.0 * height / 720.0)))
		var columns := maxi(1, int(building_width / (13.0 * height / 720.0)))
		for row in range(rows):
			for column in range(columns):
				var light_phase := sin(_clock * 0.7 + float(i * 11 + row * 5 + column * 3))
				var lit := fposmod(float(i * 13 + row * 7 + column * 3), 6.0) < (2.1 if color_mix < 0.25 else 2.8)
				if lit:
					var light_alpha := (0.19 if color_mix < 0.25 else 0.32) + maxf(0.0, light_phase) * 0.12
					var window_scale := height / 720.0
					var window_pos := Vector2(x + 7.0 * window_scale + float(column) * 13.0 * window_scale, base_y - building_height + 12.0 * window_scale + float(row) * 21.0 * window_scale)
					draw_rect(Rect2(window_pos, Vector2(4.0,7.0) * window_scale), Color(1.0, 0.70, 0.40, light_alpha), true)


func _draw_signature_new_york_tower(width: float, height: float, baseline: float, responsive_scale: float) -> void:
	# Stepped Art Deco silhouette gives the Manhattan skyline a recognizable landmark shape.
	var base_y := height * baseline
	var tower_x := width * 0.405
	var tower_w := 58.0 * responsive_scale
	var tower_h := height * 0.47
	var dark := Color(0.075, 0.075, 0.105)
	draw_rect(Rect2(tower_x, base_y - tower_h, tower_w, tower_h), dark, true)
	draw_rect(Rect2(tower_x + tower_w * 0.72, base_y - tower_h, tower_w * 0.28, tower_h), dark.darkened(0.3), true)
	draw_rect(Rect2(tower_x + 8.0 * responsive_scale, base_y - tower_h - 24.0 * responsive_scale, tower_w - 16.0 * responsive_scale, 24.0 * responsive_scale), dark, true)
	draw_rect(Rect2(tower_x + 17.0 * responsive_scale, base_y - tower_h - 43.0 * responsive_scale, tower_w - 34.0 * responsive_scale, 19.0 * responsive_scale), dark, true)
	draw_rect(Rect2(tower_x + tower_w * 0.47, base_y - tower_h - 82.0 * responsive_scale, 3.0 * responsive_scale, 39.0 * responsive_scale), dark, true)
	for row in range(14):
		for column in range(4):
			var x := tower_x + 8.0 * responsive_scale + float(column) * 12.0 * responsive_scale
			var y := base_y - tower_h + 17.0 * responsive_scale + float(row) * 22.0 * responsive_scale
			draw_rect(Rect2(x, y, 4.0 * responsive_scale, 7.0 * responsive_scale), Color(1.0, 0.64, 0.37, 0.30), true)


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
	root.add_child(_make_label("ГРОМКОСТЬ",0.0,40.0,240.0,28.0,16,Color(0.69,0.87,0.93)))
	var volume_row := HBoxContainer.new()
	volume_row.position = Vector2(0.0,76.0)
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
	fullscreen.position = Vector2(0.0,130.0)
	fullscreen.button_pressed = bool(GameProgress.settings.get("fullscreen",false))
	fullscreen.add_theme_font_size_override("font_size",18)
	fullscreen.toggled.connect(GameProgress.toggle_fullscreen)
	root.add_child(fullscreen)
	root.add_child(_make_label("ПЛОТНОСТЬ ГОРОДСКОЙ ТОЛПЫ",0.0,170.0,360.0,28.0,16,Color(0.69,0.87,0.93)))
	var crowd_density := OptionButton.new()
	crowd_density.position = Vector2(0.0,202.0)
	crowd_density.custom_minimum_size = Vector2(300.0,38.0)
	crowd_density.add_item("НИЗКАЯ  •  МАКСИМУМ FPS",0)
	crowd_density.add_item("СРЕДНЯЯ  •  БАЛАНС",1)
	crowd_density.add_item("ВЫСОКАЯ  •  БОЛЬШЕ ЛЮДЕЙ",2)
	crowd_density.select(clampi(int(GameProgress.settings.get("crowd_density",1)),0,2))
	crowd_density.item_selected.connect(GameProgress.set_crowd_density)
	root.add_child(crowd_density)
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
