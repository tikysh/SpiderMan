extends Control

signal act_one_started

enum Stage { PLAZA, SWING_AWAY, PETER_ROOFTOP, RETURN_TO_OSCORP, LOBBY, OFFICE, LAB, EVENING, NIGHT_ENTRY, STEALTH, TANK_BREAK, PANIC, ESCAPE, ACT_ONE }

const STAGE_STEALTH := Stage.STEALTH
const STAGE_TANK_BREAK := Stage.TANK_BREAK
const STAGE_ACT_ONE := Stage.ACT_ONE
const VIEW_SIZE := Vector2(1280.0, 720.0)

const PLAZA_LINES := [
	{"speaker":"НОРМАН ОСБОРН","text":"Человек-паук. От имени Oscorp — спасибо. Октавиус угрожал моим сотрудникам и всему зданию. Вы остановили его."},
	{"speaker":"ГАРРИ ОСБОРН","text":"И, если честно, спасли нам всем очень длинную ночь. Служба безопасности уже проверяет крышу."},
	{"speaker":"НОРМАН ОСБОРН","text":"Гарри прав. Я обязан вам. Oscorp не забудет, что вы сделали сегодня."},
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Главное, чтобы в следующий раз ваши учёные не пытались захватить Нью-Йорк до обеда."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Я говорил ему, что лаборатории нужен замок покрепче."},
	{"speaker":"НОРМАН ОСБОРН","text":"Берегите себя. И ещё раз — спасибо."},
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Всегда пожалуйста. А теперь мне пора. Город не спасёт себя сам."}
]
const LOBBY_LINES := [
	{"speaker":"СЕКРЕТАРЬ OSCORP","text":"Мистер Паркер? Мистер Осборн ожидает вас. Лифт уже вызван."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Спасибо. Надеюсь, я не опоздал."}
]
const OFFICE_LINES := [
	{"speaker":"ГАРРИ ОСБОРН","text":"Ты обещал, что больше не будешь показывать образец посторонним."},
	{"speaker":"НОРМАН ОСБОРН","text":"Питер не посторонний. И после сегодняшнего дня я доверяю ему больше, чем половине совета директоров."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Эм... я вовремя?"},
	{"speaker":"НОРМАН ОСБОРН","text":"Питер! Рад, что ты пришёл. Гарри, мы продолжим позже."},
	{"speaker":"ГАРРИ ОСБОРН","text":"Конечно. Увидимся, Питер. И удачи с папиными сюрпризами."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Звучит так, будто мне стоит насторожиться."},
	{"speaker":"НОРМАН ОСБОРН","text":"Ничего опасного. Я хочу показать тебе одну находку. Пойдём, это в исследовательском блоке."}
]
const LAB_LINES := [
	{"speaker":"НОРМАН ОСБОРН","text":"Образец доставили вместе с обломками исследовательского модуля. Мы до сих пор не знаем, откуда он взялся."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Это похоже на нефть... только она движется против силы тяжести."},
	{"speaker":"НОРМАН ОСБОРН","text":"Он реагирует на тепло, звук и электрические импульсы. Иногда датчики фиксируют ответ ещё до того, как мы включаем стимуляцию."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"То есть он будто понимает, что происходит вокруг?"},
	{"speaker":"НОРМАН ОСБОРН","text":"Именно поэтому резервуар герметичен. Сейчас образец стабилен и никому не угрожает."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Я бы не выпускал его из поля зрения. И точно не стал бы трогать."},
	{"speaker":"НОРМАН ОСБОРН","text":"Согласен. Я хотел услышать мнение человека, который не раз сталкивался с необъяснимым."},
	{"speaker":"ПИТЕР ПАРКЕР","text":"Тогда мой совет — не торопитесь с экспериментами."},
	{"speaker":"НОРМАН ОСБОРН","text":"Обещаю. На сегодня всё. Спасибо, Питер."}
]
const NIGHT_LINES := [
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"01:43. Я знаю, что обещал не трогать образец... но хочу проверить одну вещь."},
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Только посмотрю на показания. Никаких прикосновений. Пять минут — и домой."}
]
const PANIC_LINES := [
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Нет! Нет-нет-нет... Что происходит?"},
	{"speaker":"ЧЕЛОВЕК-ПАУК","text":"Оно на мне?! Слезь! СЛЕЗЬ!"},
	{"speaker":"НЕИЗВЕСТНЫЙ ГОЛОС","text":"..."}
]

var _stage: Stage = Stage.PLAZA
var _dialogue_lines: Array = []
var _dialogue_index := 0
var _dialogue_after: Stage = Stage.SWING_AWAY
var _dialogue_active := false
var _dialogue_full_text := ""
var _typewriter_progress := 0.0
var _typewriter_last_tick := 0
var _title_type_progress := 0.0
var _stage_timer := 0.0
var _clock := 0.0
var _fade_alpha := 1.0

var _peter_x := 118.0
var _peter_crouched := false
var _peter_moving := false
var _scanner_time := 0.0
var _scanner_alert := 0.0
var _scanner_cooldown := 0.0
var _notice_timer := 0.0
var _footstep_cooldown := 0.0
var _tank_near := false
var _symbiote_attached := false
var _ending_acknowledged := false
var _office_peter_entry_started := false
var _office_peter_entry_progress := 0.0
var _office_harry_exit_started := false
var _office_harry_exit_progress := 0.0

var _dialogue_panel: ColorRect
var _speaker_label: Label
var _dialogue_label: Label
var _prompt_label: Label
var _chapter_label: Label
var _mission_label: Label
var _notice_label: Label
var _alert_back: ColorRect
var _alert_fill: ColorRect
var _stealth_hint_label: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	_set_story_ambience("city")
	_begin_dialogue(Stage.PLAZA, PLAZA_LINES, Stage.SWING_AWAY)
	queue_redraw()


func _build_ui() -> void:
	_chapter_label = Label.new()
	_chapter_label.position = Vector2(34.0, 22.0)
	_chapter_label.size = Vector2(900.0, 30.0)
	_chapter_label.add_theme_font_size_override("font_size", 18)
	_chapter_label.add_theme_color_override("font_color", Color(0.62, 0.9, 1.0))
	_chapter_label.add_theme_color_override("font_outline_color", Color(0.015, 0.02, 0.04))
	_chapter_label.add_theme_constant_override("outline_size", 5)
	add_child(_chapter_label)

	_mission_label = Label.new()
	_mission_label.position = Vector2(34.0, 60.0)
	_mission_label.size = Vector2(900.0, 28.0)
	_mission_label.add_theme_font_size_override("font_size", 17)
	_mission_label.add_theme_color_override("font_color", Color(0.95, 0.92, 0.77))
	_mission_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_mission_label.add_theme_constant_override("outline_size", 4)
	_mission_label.visible = false
	add_child(_mission_label)

	_notice_label = Label.new()
	_notice_label.position = Vector2(270.0, 128.0)
	_notice_label.size = Vector2(740.0, 38.0)
	_notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice_label.add_theme_font_size_override("font_size", 19)
	_notice_label.add_theme_color_override("font_color", Color(1.0, 0.36, 0.25))
	_notice_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_notice_label.add_theme_constant_override("outline_size", 5)
	_notice_label.visible = false
	add_child(_notice_label)

	_dialogue_panel = ColorRect.new()
	_dialogue_panel.name = "DialoguePanel"
	_dialogue_panel.anchor_left = 0.0
	_dialogue_panel.anchor_right = 1.0
	_dialogue_panel.anchor_top = 1.0
	_dialogue_panel.anchor_bottom = 1.0
	_dialogue_panel.offset_left = 28.0
	_dialogue_panel.offset_top = -170.0
	_dialogue_panel.offset_right = -28.0
	_dialogue_panel.offset_bottom = -14.0
	_dialogue_panel.color = Color(0.018, 0.03, 0.058, 0.96)
	_dialogue_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dialogue_panel)

	var rule := ColorRect.new()
	rule.size = Vector2(1224.0, 5.0)
	rule.color = Color(0.9, 0.22, 0.18)
	_dialogue_panel.add_child(rule)

	_speaker_label = Label.new()
	_speaker_label.position = Vector2(24.0, 15.0)
	_speaker_label.size = Vector2(1140.0, 27.0)
	_speaker_label.add_theme_font_size_override("font_size", 18)
	_speaker_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.28))
	_speaker_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_speaker_label.add_theme_constant_override("outline_size", 4)
	_dialogue_panel.add_child(_speaker_label)

	_dialogue_label = Label.new()
	_dialogue_label.position = Vector2(24.0, 51.0)
	_dialogue_label.size = Vector2(1140.0, 68.0)
	_dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialogue_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_dialogue_label.add_theme_font_size_override("font_size", 21)
	_dialogue_label.add_theme_color_override("font_color", Color(0.94, 0.96, 1.0))
	_dialogue_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_dialogue_label.add_theme_constant_override("outline_size", 2)
	_dialogue_panel.add_child(_dialogue_label)

	_prompt_label = Label.new()
	_prompt_label.position = Vector2(24.0, 124.0)
	_prompt_label.size = Vector2(1140.0, 22.0)
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_prompt_label.add_theme_font_size_override("font_size", 14)
	_prompt_label.add_theme_color_override("font_color", Color(0.64, 0.75, 0.88))
	_dialogue_panel.add_child(_prompt_label)

	_alert_back = ColorRect.new()
	_alert_back.position = Vector2(34.0, 108.0)
	_alert_back.size = Vector2(180.0, 9.0)
	_alert_back.color = Color(0.08, 0.1, 0.14, 0.9)
	_alert_back.visible = false
	add_child(_alert_back)

	_alert_fill = ColorRect.new()
	_alert_fill.position = Vector2(36.0, 110.0)
	_alert_fill.size = Vector2(0.0, 5.0)
	_alert_fill.color = Color(1.0, 0.22, 0.14)
	_alert_fill.visible = false
	add_child(_alert_fill)

	_stealth_hint_label = Label.new()
	_stealth_hint_label.position = Vector2(30.0, 653.0)
	_stealth_hint_label.size = Vector2(1220.0, 34.0)
	_stealth_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stealth_hint_label.add_theme_font_size_override("font_size", 17)
	_stealth_hint_label.add_theme_color_override("font_color", Color(0.9, 0.94, 1.0))
	_stealth_hint_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_stealth_hint_label.add_theme_constant_override("outline_size", 5)
	_stealth_hint_label.visible = false
	add_child(_stealth_hint_label)


func _process(delta: float) -> void:
	_clock += delta
	_stage_timer += delta
	_fade_alpha = move_toward(_fade_alpha, 0.0, delta * 2.8)
	_footstep_cooldown = maxf(0.0, _footstep_cooldown - delta)
	if _stage == Stage.OFFICE:
		if _office_peter_entry_started:
			_office_peter_entry_progress = minf(1.0, _office_peter_entry_progress + delta / 0.9)
		if _office_harry_exit_started:
			_office_harry_exit_progress = minf(1.0, _office_harry_exit_progress + delta / 0.85)
	if _notice_timer > 0.0:
		_notice_timer = maxf(0.0, _notice_timer - delta)
		_notice_label.visible = _notice_timer > 0.0

	if _dialogue_active:
		_update_typewriter(delta)
		if Input.is_action_just_pressed("confirm"):
			if _dialogue_label.visible_characters < _dialogue_full_text.length():
				_dialogue_label.visible_characters = -1
				_typewriter_last_tick = _dialogue_full_text.length()
			else:
				_advance_dialogue()
	else:
		match _stage:
			Stage.SWING_AWAY:
				if _stage_timer >= 3.25: _enter_stage(Stage.PETER_ROOFTOP)
			Stage.PETER_ROOFTOP:
				if _stage_timer >= 4.7: _enter_stage(Stage.RETURN_TO_OSCORP)
			Stage.RETURN_TO_OSCORP:
				if _stage_timer >= 2.9: _enter_stage(Stage.LOBBY)
			Stage.EVENING:
				if _stage_timer >= 2.9: _enter_stage(Stage.NIGHT_ENTRY)
			Stage.STEALTH:
				_process_stealth(delta)
			Stage.TANK_BREAK:
				if _stage_timer >= 3.8:
					_symbiote_attached = true
					_enter_stage(Stage.PANIC)
			Stage.ESCAPE:
				if _stage_timer >= 2.9: _enter_stage(Stage.ACT_ONE)
			Stage.ACT_ONE:
				_update_title_typewriter(delta)
				if Input.is_action_just_pressed("confirm") and not _ending_acknowledged:
					_ending_acknowledged = true
					_dialogue_label.visible_characters = -1
					_prompt_label.text = "АКТ I НАЧАЛСЯ  •  R — начать игру заново"
					act_one_started.emit()
	queue_redraw()


func _update_typewriter(delta: float) -> void:
	var total := _dialogue_full_text.length()
	if total <= 0 or _dialogue_label.visible_characters >= total: return
	_typewriter_progress = minf(float(total), _typewriter_progress + delta * 43.0)
	var target := int(_typewriter_progress)
	if target > maxi(0, _dialogue_label.visible_characters):
		_dialogue_label.visible_characters = target
		if target >= _typewriter_last_tick + 3:
			_play_story_sfx("dialogue_tick", 0.04, -24.0)
			_typewriter_last_tick = target


func _update_title_typewriter(delta: float) -> void:
	var total := _dialogue_full_text.length()
	if total <= 0 or _dialogue_label.visible_characters >= total: return
	_title_type_progress = minf(float(total), _title_type_progress + delta * 30.0)
	var target := int(_title_type_progress)
	_dialogue_label.visible_characters = target
	if target >= _typewriter_last_tick + 4:
		_play_story_sfx("dialogue_tick", 0.03, -26.0)
		_typewriter_last_tick = target


func _begin_dialogue(visual_stage: Stage, lines: Array, after_stage: Stage) -> void:
	_stage = visual_stage
	_stage_timer = 0.0
	_dialogue_lines = lines
	_dialogue_index = 0
	_dialogue_after = after_stage
	_dialogue_active = true
	_dialogue_panel.visible = true
	_stealth_hint_label.visible = false
	_mission_label.visible = false
	_alert_back.visible = false
	_alert_fill.visible = false
	_prompt_label.text = "ENTER — продолжить"
	_set_chapter_title()
	_show_dialogue_line()


func _show_dialogue_line() -> void:
	if _dialogue_index < 0 or _dialogue_index >= _dialogue_lines.size(): return
	var line: Dictionary = _dialogue_lines[_dialogue_index]
	_speaker_label.text = String(line.get("speaker", ""))
	_dialogue_full_text = String(line.get("text", ""))
	_dialogue_label.text = _dialogue_full_text
	_dialogue_label.visible_characters = 0
	_typewriter_progress = 0.0
	_typewriter_last_tick = 0
	# Character blocking is a one-shot cue, not part of the typewriter animation.
	if _stage == Stage.OFFICE:
		if _dialogue_index >= 2 and not _office_peter_entry_started:
			_office_peter_entry_started = true
			_office_peter_entry_progress = 0.0
		if _dialogue_index >= 4 and not _office_harry_exit_started:
			_office_harry_exit_started = true
			_office_harry_exit_progress = 0.0


func _advance_dialogue() -> void:
	if not _dialogue_active: return
	_dialogue_index += 1
	if _dialogue_index < _dialogue_lines.size():
		_show_dialogue_line()
	else:
		_dialogue_active = false
		_enter_stage(_dialogue_after)


func _enter_stage(next_stage: Stage) -> void:
	_stage = next_stage
	_stage_timer = 0.0
	_dialogue_active = false
	_dialogue_panel.visible = false
	_stealth_hint_label.visible = false
	_notice_label.visible = false
	_notice_timer = 0.0
	_fade_alpha = 0.92
	_set_chapter_title()
	match _stage:
		Stage.PLAZA:
			_set_story_ambience("city")
			_begin_dialogue(Stage.PLAZA, PLAZA_LINES, Stage.SWING_AWAY)
		Stage.SWING_AWAY:
			_set_story_ambience("city")
			_play_story_sfx("web_swing", 0.02, -7.0)
			_play_story_sfx("web_release", 0.02, -14.0)
			_mission_label.visible = true
			_mission_label.text = "ЧЕЛОВЕК-ПАУК  |  УЛЕТАЕТ С ПЛОЩАДИ OSCORP"
		Stage.PETER_ROOFTOP:
			_play_story_sfx("cloth", 0.02, -12.0)
			_mission_label.visible = true
			_mission_label.text = "КРЫША СОСЕДНЕГО ДОМА  |  Питер снимает костюм"
		Stage.RETURN_TO_OSCORP:
			_play_story_sfx("web_swing", 0.03, -8.0)
			_play_story_sfx("web_release", 0.04, -15.0)
			_mission_label.visible = true
			_mission_label.text = "ПИТЕР ПАРКЕР  |  ВОЗВРАЩАЕТСЯ В OSCORP"
		Stage.LOBBY:
			_play_story_sfx("door_open", 0.04, -9.0)
			_set_story_ambience("city")
			_begin_dialogue(Stage.LOBBY, LOBBY_LINES, Stage.OFFICE)
		Stage.OFFICE:
			_office_peter_entry_started = false
			_office_peter_entry_progress = 0.0
			_office_harry_exit_started = false
			_office_harry_exit_progress = 0.0
			_begin_dialogue(Stage.OFFICE, OFFICE_LINES, Stage.LAB)
		Stage.LAB:
			_play_story_sfx("door_close", 0.04, -11.0)
			_set_story_ambience("lab")
			_begin_dialogue(Stage.LAB, LAB_LINES, Stage.EVENING)
		Stage.EVENING:
			_play_story_sfx("door_close", 0.04, -13.0)
			_set_story_ambience("city")
			_mission_label.visible = true
			_mission_label.text = "ПОЗЖЕ ВЕЧЕРОМ  |  Питер покидает Oscorp"
		Stage.NIGHT_ENTRY:
			_set_story_ambience("lab")
			_begin_dialogue(Stage.NIGHT_ENTRY, NIGHT_LINES, Stage.STEALTH)
		Stage.STEALTH:
			_peter_x = 118.0
			_peter_crouched = false
			_peter_moving = false
			_scanner_time = 0.0
			_scanner_alert = 0.0
			_scanner_cooldown = 0.0
			_tank_near = false
			_mission_label.visible = true
			_mission_label.text = "ЦЕЛЬ: пройти сканер и добраться до резервуара"
			_stealth_hint_label.text = "A / D — ДВИЖЕНИЕ     S / ↓ — ПРИГНУТЬСЯ     E — ОСМОТРЕТЬ РЕЗЕРВУАР"
			_stealth_hint_label.visible = true
			_alert_back.visible = true
			_alert_fill.visible = true
		Stage.TANK_BREAK:
			_play_story_sfx("metal_clang", 0.02, -6.0)
			_play_story_sfx("glass_break", 0.02, -6.0)
			_mission_label.visible = true
			_mission_label.text = "ОШИБКА: РЕЗЕРВУАР ПОВРЕЖДЁН"
		Stage.PANIC:
			_play_story_sfx("symbiote", 0.02, -6.0)
			_begin_dialogue(Stage.PANIC, PANIC_LINES, Stage.ESCAPE)
		Stage.ESCAPE:
			_play_story_sfx("web_swing", 0.06, -8.0)
			_mission_label.visible = true
			_mission_label.text = "НЕИЗВЕСТНЫЙ ОБРАЗЕЦ ПОКИНУЛ РЕЗЕРВУАР"
		Stage.ACT_ONE:
			_set_story_ambience("none")
			_dialogue_panel.visible = true
			_speaker_label.text = "ПРОДОЛЖЕНИЕ СЛЕДУЕТ"
			_dialogue_full_text = "Питер выбрался из Oscorp. Но теперь внутри его костюма есть нечто, чего там раньше не было."
			_dialogue_label.text = _dialogue_full_text
			_dialogue_label.visible_characters = 0
			_title_type_progress = 0.0
			_typewriter_last_tick = 0
			_prompt_label.text = "ENTER — завершить пролог"
			_mission_label.visible = false


func _set_chapter_title() -> void:
	match _stage:
		Stage.PLAZA, Stage.SWING_AWAY:
			_chapter_label.text = "ПОСЛЕ БИТВЫ  •  ПЛОЩАДЬ OSCORP"
		Stage.PETER_ROOFTOP:
			_chapter_label.text = "НЕМНОГО СПУСТЯ  •  КРЫША СОСЕДНЕГО ДОМА"
		Stage.LOBBY:
			_chapter_label.text = "OSCORP TOWER  •  ГЛАВНЫЙ ХОЛЛ"
		Stage.OFFICE:
			_chapter_label.text = "OSCORP TOWER  •  КАБИНЕТ НОРМАНА ОСБОРНА"
		Stage.LAB:
			_chapter_label.text = "OSCORP  •  ЛАБОРАТОРИЯ ИССЛЕДОВАНИЙ"
		Stage.EVENING:
			_chapter_label.text = "ПОЗЖЕ ВЕЧЕРОМ  •  МАНХЭТТЕН"
		Stage.NIGHT_ENTRY, Stage.STEALTH, Stage.TANK_BREAK, Stage.PANIC, Stage.ESCAPE:
			_chapter_label.text = "01:43 AM  •  OSCORP / RESTRICTED LAB"
		Stage.ACT_ONE:
			_chapter_label.text = "ЧЕЛОВЕК-ПАУК  •  НОВАЯ ГЛАВА"


func _process_stealth(delta: float) -> void:
	_scanner_time += delta
	_scanner_cooldown = maxf(0.0, _scanner_cooldown - delta)
	var direction := 0.0
	if Input.is_action_pressed("move_left"): direction -= 1.0
	if Input.is_action_pressed("move_right"): direction += 1.0
	_peter_moving = not is_zero_approx(direction)
	_peter_crouched = Input.is_action_pressed("move_down")
	var speed := 108.0 if _peter_crouched else 190.0
	_peter_x = clampf(_peter_x + direction * speed * delta, 90.0, 1130.0)
	if _peter_moving and _footstep_cooldown <= 0.0:
		_play_story_sfx("footstep", 0.12, -16.0 if _peter_crouched else -12.0)
		_footstep_cooldown = 0.56 if _peter_crouched else 0.38

	var scanner_x := _scanner_x()
	var inside_beam := absf(_peter_x - scanner_x) < 52.0
	if inside_beam and not _peter_crouched and _scanner_cooldown <= 0.0:
		_scanner_alert = minf(1.0, _scanner_alert + delta * 3.1)
	else:
		_scanner_alert = maxf(0.0, _scanner_alert - delta * 2.4)
	if _scanner_alert >= 1.0:
		_peter_x = maxf(110.0, _peter_x - 245.0)
		_scanner_alert = 0.0
		_scanner_cooldown = 1.5
		_notice_label.text = "СКАНЕР ОБНАРУЖИЛ ДВИЖЕНИЕ! Отойди и пережди луч."
		_notice_timer = 1.8
		_notice_label.visible = true
		_play_story_sfx("security_alert", 0.02, -8.0)
	_alert_fill.size.x = 176.0 * _scanner_alert

	if _peter_x >= 1030.0:
		_tank_near = true
		_stealth_hint_label.text = "E / Q — ОСМОТРЕТЬ РЕЗЕРВУАР     ENTER — ТОЖЕ ПОДОЙДЁТ"
		if Input.is_action_just_pressed("web_pull") or Input.is_action_just_pressed("confirm"):
			_enter_stage(Stage.TANK_BREAK)
	else:
		_tank_near = false
		_stealth_hint_label.text = "A / D — ДВИЖЕНИЕ     S / ↓ — ПРИГНУТЬСЯ     ПРЯЧЬСЯ ОТ КРАСНОГО ЛУЧА"


func _scanner_x() -> float:
	return 270.0 + (sin(_scanner_time * 1.22) + 1.0) * 355.0


func _is_speaking(speaker: String) -> bool:
	return _dialogue_active and is_instance_valid(_speaker_label) and _speaker_label.text == speaker


func _play_story_sfx(sfx_name: String, pitch: float = 0.04, volume: float = -9.0) -> void:
	var fx := get_node_or_null("/root/SoundFX")
	if fx != null and fx.has_method("play_story_sfx"):
		fx.play_story_sfx(sfx_name, pitch, volume)


func _set_story_ambience(ambience_name: String) -> void:
	var fx := get_node_or_null("/root/SoundFX")
	if fx != null and fx.has_method("set_story_ambience"):
		fx.set_story_ambience(ambience_name)


func _draw() -> void:
	match _stage:
		Stage.PLAZA, Stage.SWING_AWAY:
			_draw_plaza()
		Stage.PETER_ROOFTOP:
			_draw_neighbor_roof()
		Stage.LOBBY:
			_draw_lobby()
		Stage.OFFICE:
			_draw_office()
		Stage.LAB:
			_draw_lab(false)
		Stage.EVENING:
			_draw_evening()
		Stage.NIGHT_ENTRY:
			_draw_night_lab()
			_draw_spider_person(Vector2(160.0, 548.0), 1.0, false, false, true)
		Stage.STEALTH: _draw_stealth()
		Stage.TANK_BREAK:
			_draw_night_lab()
			_draw_broken_tank()
			_draw_spider_person(Vector2(820.0, 548.0), 1.0, _symbiote_attached)
		Stage.PANIC:
			_draw_night_lab()
			_draw_broken_tank()
			_draw_spider_person(Vector2(825.0, 548.0), 1.05, true, false, true)
		Stage.ESCAPE:
			_draw_night_lab()
			_draw_broken_tank()
			var escape_t := clampf(_stage_timer / 2.9, 0.0, 1.0)
			_draw_spider_swing_pose(Vector2(840.0 + escape_t * 420.0, 530.0 - escape_t * 255.0), -0.45 + escape_t * 0.7, 1.0, escape_t)
		Stage.ACT_ONE:
			_draw_act_one()
	if _fade_alpha > 0.001:
		draw_rect(Rect2(Vector2.ZERO, VIEW_SIZE), Color(0.0, 0.0, 0.015, _fade_alpha))


func _draw_plaza() -> void:
	_draw_city_backdrop(Color(0.08, 0.12, 0.23), Color(0.34, 0.17, 0.22))
	# The thank-you scene is at street level outside Oscorp, not on a rooftop.
	draw_polygon(PackedVector2Array([Vector2(735,132),Vector2(1124,132),Vector2(1178,547),Vector2(682,547)]), PackedColorArray([Color(0.025,0.075,0.12)]))
	draw_polyline(PackedVector2Array([Vector2(735,132),Vector2(1124,132),Vector2(1178,547),Vector2(682,547),Vector2(735,132)]), Color(0.006,0.012,0.026), 7.0)
	for x in [782.0,858.0,934.0,1010.0,1086.0]:
		draw_line(Vector2(x,145),Vector2(x-30,543),Color(0.28,0.53,0.63,0.72),5.0)
	for y in [235.0,335.0,435.0]:
		draw_line(Vector2(720,y),Vector2(1160,y),Color(0.2,0.4,0.52,0.65),3.0)
	draw_rect(Rect2(792,164,292,70),Color(0.02,0.045,0.075))
	draw_rect(Rect2(792,164,292,70),Color(0.006,0.014,0.028),false,4.0)
	draw_string(ThemeDB.fallback_font,Vector2(844,213),"OSCORP",HORIZONTAL_ALIGNMENT_LEFT,-1.0,42,Color(0.55,0.88,0.98))
	draw_arc(Vector2(936,198),48.0,0.0,TAU,48,Color(0.28,0.79,0.93,0.78),3.0)
	draw_circle(Vector2(936,198),58.0,Color(0.2,0.72,0.9,0.07))
	draw_rect(Rect2(0,548,1280,172),Color(0.14,0.17,0.21))
	draw_line(Vector2(0,548),Vector2(1280,548),Color(0.006,0.012,0.025),7.0)
	draw_line(Vector2(0,553),Vector2(1280,553),Color(0.55,0.61,0.67),2.0)
	for x in range(-80,1400,120):
		draw_line(Vector2(float(x),556),Vector2(float(x+40),720),Color(0.055,0.075,0.1),2.0)
	for y in [605.0,665.0]:
		draw_line(Vector2(0,y),Vector2(1280,y),Color(0.08,0.1,0.13),2.0)
	_draw_halftone(Rect2(12,110,330,370),Color(0.75,0.8,0.95,0.12),17.0,1.0)

	if _stage == Stage.PLAZA:
		_draw_norman(Vector2(350,548),1.0)
		_draw_harry(Vector2(590,548),1.0)
		_draw_spider_person(Vector2(920,548),1.04,false,false,sin(_clock*2.1)>0.65)
	else:
		var t := clampf(_stage_timer/3.25,0.0,1.0)
		var pos := Vector2(925.0+t*490.0,430.0-sin(t*PI*0.92)*315.0)
		var swing_angle := lerpf(-0.56,0.34,t)
		var hand := pos+Vector2(10.0,-80.0).rotated(swing_angle)
		var anchor := Vector2(1060.0+sin(t*PI)*110.0,-40.0)
		var control := (hand+anchor)*0.5+Vector2(-85.0,35.0)
		var rope := PackedVector2Array()
		for i in range(17):
			var k := float(i)/16.0
			rope.append(hand.lerp(control,k).lerp(control.lerp(anchor,k),k))
		draw_polyline(rope,Color(0.005,0.012,0.025),5.0)
		draw_polyline(rope,Color(0.94,0.97,1.0),2.2)
		_draw_spider_swing_pose(pos,swing_angle,1.04,t)
		for i in range(6):
			var y := 332.0+float(i)*33.0
			draw_line(Vector2(1120.0-float(i)*22.0,y),Vector2(1270,y-20.0),Color(0.85,0.92,1.0,0.22),2.0)


func _draw_neighbor_roof() -> void:
	_draw_city_backdrop(Color(0.035,0.065,0.14),Color(0.18,0.13,0.23))
	draw_rect(Rect2(0,558,1280,162),Color(0.105,0.12,0.16))
	draw_line(Vector2(0,558),Vector2(1280,558),Color(0.006,0.012,0.025),7.0)
	draw_rect(Rect2(0,516,1280,42),Color(0.16,0.19,0.24))
	draw_rect(Rect2(0,516,1280,42),Color(0.006,0.012,0.025),false,4.0)
	draw_rect(Rect2(128,420,164,96),Color(0.15,0.18,0.23))
	draw_rect(Rect2(128,420,164,96),Color(0.006,0.012,0.025),false,4.0)
	for i in range(4):
		draw_line(Vector2(145,440+float(i)*17),Vector2(276,440+float(i)*17),Color(0.42,0.49,0.57),3.0)
	draw_rect(Rect2(970,300,120,214),Color(0.11,0.14,0.18))
	draw_rect(Rect2(970,300,120,214),Color(0.006,0.012,0.025),false,4.0)
	draw_rect(Rect2(950,282,160,25),Color(0.21,0.25,0.3))
	draw_line(Vector2(950,282),Vector2(1110,282),Color(0.006,0.012,0.025),5.0)
	for x in [990.0,1030.0,1070.0]:
		draw_line(Vector2(x,306),Vector2(x,505),Color(0.035,0.055,0.08),5.0)
	_draw_halftone(Rect2(720,360,220,150),Color(0.62,0.72,0.86,0.12),16.0,1.0)
	var p := clampf(_stage_timer/4.7,0.0,1.0)
	if p < 0.50:
		_draw_spider_person(Vector2(625,558),1.12,false,p>0.25,false)
	elif p < 0.66:
		var flash := sin(clampf((p-0.50)/0.16,0.0,1.0)*PI)
		_draw_spider_person(Vector2(625,558),1.12,false,true)
		_draw_peter_person(Vector2(625,558),1.12,true)
		draw_circle(Vector2(625,410),110.0+flash*40.0,Color(0.96,0.98,1.0,flash*0.3))
		draw_line(Vector2(540,410),Vector2(700,410),Color(0.92,0.96,1.0,flash*0.75),3.0)
	else:
		_draw_peter_person(Vector2(625,558),1.12,true)
		draw_rect(Rect2(720,487,106,65),Color(0.035,0.055,0.085))
		draw_rect(Rect2(720,487,106,65),Color(0.006,0.012,0.025),false,4.0)
		draw_rect(Rect2(738,500,68,38),Color(0.08,0.13,0.19))
		draw_string(ThemeDB.fallback_font,Vector2(730,477),"BACKPACK",HORIZONTAL_ALIGNMENT_LEFT,-1.0,13,Color(0.72,0.83,0.92))


func _draw_peter_return_swing() -> void:
	_draw_city_backdrop(Color(0.06, 0.10, 0.20), Color(0.30, 0.16, 0.22))
	# Oscorp is now the destination. Peter is already in civilian clothes;
	# a second web arc carries him toward its upper entrance.
	draw_polygon(PackedVector2Array([
		Vector2(890, 76), Vector2(1155, 76), Vector2(1210, 558), Vector2(825, 558)
	]), PackedColorArray([Color(0.025, 0.075, 0.12)]))
	draw_polyline(PackedVector2Array([
		Vector2(890, 76), Vector2(1155, 76), Vector2(1210, 558), Vector2(825, 558), Vector2(890, 76)
	]), Color(0.006, 0.012, 0.026), 7.0)
	for x in [920.0, 990.0, 1060.0, 1130.0]:
		draw_line(Vector2(x, 90), Vector2(x - 24, 555), Color(0.27, 0.49, 0.6, 0.7), 4.0)
	for y in [190.0, 290.0, 390.0]:
		draw_line(Vector2(868, y), Vector2(1185, y), Color(0.2, 0.4, 0.52, 0.6), 3.0)
	draw_rect(Rect2(924, 125, 220, 57), Color(0.02, 0.045, 0.075))
	draw_rect(Rect2(924, 125, 220, 57), Color(0.006, 0.012, 0.026), false, 4.0)
	draw_string(ThemeDB.fallback_font, Vector2(956, 164), "OSCORP", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 32, Color(0.55, 0.88, 0.98))
	draw_rect(Rect2(0, 558, 1280, 162), Color(0.12, 0.14, 0.18))
	draw_line(Vector2(0, 558), Vector2(1280, 558), Color(0.006, 0.012, 0.025), 6.0)

	var t := clampf(_stage_timer / 2.9, 0.0, 1.0)
	var pos := Vector2(185.0 + t * 830.0, 440.0 - sin(t * PI) * 270.0)
	var angle := lerpf(-0.55, 0.32, t)
	var hand := pos + Vector2(28.0, -49.0).rotated(angle)
	var anchor := Vector2(1070.0 + sin(t * PI) * 75.0, -24.0)
	var control := (hand + anchor) * 0.5 + Vector2(-60.0, 18.0)
	var rope := PackedVector2Array()
	for i in range(17):
		var k := float(i) / 16.0
		rope.append(hand.lerp(control, k).lerp(control.lerp(anchor, k), k))
	draw_polyline(rope, Color(0.005, 0.012, 0.025), 5.0)
	draw_polyline(rope, Color(0.94, 0.97, 1.0), 2.2)
	_draw_peter_swing_pose(pos, angle, 1.0, t)
	for i in range(5):
		var y := 335.0 + float(i) * 35.0
		draw_line(Vector2(600.0 - float(i) * 18.0, y), Vector2(770.0, y - 25.0), Color(0.85, 0.92, 1.0, 0.20), 2.0)


func _draw_peter_swing_pose(position: Vector2, angle: float, scale: float, progress: float) -> void:
	draw_set_transform(position, angle, Vector2(scale, scale))
	var ink := Color(0.012, 0.018, 0.03)
	var jacket := Color(0.12, 0.17, 0.23)
	var jacket_light := Color(0.23, 0.30, 0.38)
	var pants := Color(0.08, 0.11, 0.17)
	var skin := Color(0.85, 0.64, 0.51)
	var hip := Vector2(0, -39)
	var shoulder := Vector2(0, -77)
	var rear_knee := Vector2(-19.0 - sin(progress * PI) * 4.0, -27.0)
	var rear_foot := Vector2(-31.0, -18.0)
	var front_knee := Vector2(17.0, -34.0 + sin(progress * PI) * 5.0)
	var front_foot := Vector2(29.0, -24.0)
	_draw_limb(hip + Vector2(-4, 0), rear_knee, pants, ink, 9.2)
	_draw_limb(rear_knee, rear_foot, pants, ink, 7.4)
	_draw_boot(rear_foot, ink)
	_draw_limb(hip + Vector2(4, 0), front_knee, pants, ink, 9.2)
	_draw_limb(front_knee, front_foot, pants, ink, 7.4)
	_draw_boot(front_foot, ink)

	var torso := PackedVector2Array([
		Vector2(-12.5, -81), Vector2(12.5, -81), Vector2(10.5, -43), Vector2(-10.5, -43)
	])
	draw_polygon(torso, PackedColorArray([jacket]))
	draw_polyline(PackedVector2Array([torso[0], torso[1], torso[2], torso[3], torso[0]]), ink, 3.0)
	draw_polygon(PackedVector2Array([
		Vector2(-7, -78), Vector2(7, -78), Vector2(5, -46), Vector2(-5, -46)
	]), PackedColorArray([Color(0.48, 0.55, 0.62)]))
	draw_line(Vector2(-11, -78), Vector2(-6, -45), jacket_light, 2.0)
	draw_line(Vector2(11, -78), Vector2(6, -45), jacket_light, 2.0)

	var trailing_shoulder := Vector2(-8, -75)
	var trailing_elbow := trailing_shoulder + Vector2(-16, -2)
	var trailing_hand := trailing_elbow + Vector2(-17, -8)
	_draw_limb(trailing_shoulder, trailing_elbow, jacket, ink, 7.2)
	_draw_limb(trailing_elbow, trailing_hand, jacket_light, ink, 5.9)
	draw_circle(trailing_hand, 3.8, skin)
	var web_shoulder := Vector2(8, -75)
	var web_elbow := web_shoulder + Vector2(13, -20)
	var web_hand := web_elbow + Vector2(11, -25)
	_draw_limb(web_shoulder, web_elbow, jacket_light, ink, 7.4)
	_draw_limb(web_elbow, web_hand, jacket, ink, 6.0)
	draw_circle(web_hand, 4.0, skin)
	_draw_oval(Vector2(2, -96), 12.0, 14.0, skin, ink, 2.4)
	draw_polygon(PackedVector2Array([
		Vector2(-11, -98), Vector2(-10, -110), Vector2(-4, -115),
		Vector2(4, -113), Vector2(12, -105), Vector2(10, -99),
		Vector2(3, -104), Vector2(-4, -102)
	]), PackedColorArray([Color(0.16, 0.085, 0.045)]))
	draw_line(Vector2(-6, -96), Vector2(-1, -97), ink, 1.5)
	draw_line(Vector2(3, -97), Vector2(8, -96), ink, 1.5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_lobby() -> void:
	_draw_comic_interior(Color(0.045,0.075,0.13),Color(0.14,0.2,0.28))
	for x in [75.0,285.0,495.0,705.0,915.0,1125.0]:
		draw_rect(Rect2(x,75,150,430),Color(0.13,0.25,0.34,0.65))
		draw_rect(Rect2(x,75,150,430),Color(0.006,0.014,0.028),false,5.0)
		draw_line(Vector2(x+75,80),Vector2(x+75,500),Color(0.48,0.66,0.75,0.55),3.0)
		draw_line(Vector2(x+10,90),Vector2(x+10,490),Color(0.72,0.83,0.9,0.28),2.0)
	draw_rect(Rect2(0,520,1280,200),Color(0.12,0.15,0.19))
	for x in range(-40,1350,125):
		draw_line(Vector2(float(x),520),Vector2(float(x+65),720),Color(0.035,0.05,0.07),2.0)
	draw_rect(Rect2(865,392,325,96),Color(0.04,0.11,0.17))
	draw_rect(Rect2(865,392,325,96),Color(0.006,0.014,0.028),false,5.0)
	draw_string(ThemeDB.fallback_font,Vector2(918,450),"OSCORP  •  RECEPTION",HORIZONTAL_ALIGNMENT_LEFT,-1.0,22,Color(0.56,0.83,0.94))
	draw_circle(Vector2(1050,438),25.0,Color(0.2,0.75,0.9,0.12))
	_draw_peter_person(Vector2(lerpf(-80.0,330.0,clampf(_stage_timer*0.9,0.0,1.0)),548),1.02,false,true)
	_draw_human_reception(Vector2(980,548),0.94)


func _draw_office() -> void:
	_draw_comic_interior(Color(0.035,0.065,0.11),Color(0.12,0.12,0.18))
	for i in range(8):
		var x := float(i)*165.0+20.0
		draw_rect(Rect2(x,58,142,390),Color(0.025,0.06,0.1))
		draw_rect(Rect2(x,58,142,390),Color(0.006,0.014,0.028),false,5.0)
		for row in range(4):
			for col in range(2):
				draw_rect(Rect2(x+18.0+float(col)*62.0,94.0+float(row)*75.0,15,23),Color(0.88,0.72,0.44,0.25))
		var h := 55.0+float((i*37)%115)
		draw_rect(Rect2(x+7.0,448.0-h,128,h),Color(0.025,0.045,0.08))
		for row in range(2):
			draw_rect(Rect2(x+24.0,456.0-h+float(row)*25.0,8,10),Color(0.9,0.66,0.31,0.38))
	draw_rect(Rect2(0,520,1280,200),Color(0.11,0.1,0.12))
	draw_polygon(PackedVector2Array([Vector2(520,438),Vector2(1140,438),Vector2(1190,486),Vector2(470,486)]),PackedColorArray([Color(0.1,0.18,0.13)]))
	draw_polyline(PackedVector2Array([Vector2(520,438),Vector2(1140,438),Vector2(1190,486),Vector2(470,486),Vector2(520,438)]),Color(0.006,0.014,0.024),6.0)
	draw_rect(Rect2(560,486,24,75),Color(0.055,0.095,0.07))
	draw_rect(Rect2(1080,486,24,75),Color(0.055,0.095,0.07))
	draw_rect(Rect2(870,365,150,70),Color(0.015,0.03,0.045))
	draw_rect(Rect2(880,375,130,52),Color(0.12,0.24,0.27))
	draw_line(Vector2(900,390),Vector2(994,390),Color(0.38,0.72,0.76),2.0)
	draw_line(Vector2(900,404),Vector2(976,404),Color(0.38,0.72,0.76),2.0)
	_draw_norman(Vector2(770,548),1.0)
	if _dialogue_index < 4:
		_draw_harry(Vector2(1050,548),0.98)
	elif _office_harry_exit_progress < 1.0:
		var exit_x := lerpf(1050.0, 1320.0, _office_harry_exit_progress)
		_draw_harry(Vector2(exit_x,548),0.98)
	if _dialogue_index >= 2 and _office_peter_entry_started:
		var peter_entry_x := lerpf(-90.0, 330.0, _office_peter_entry_progress)
		_draw_peter_person(Vector2(peter_entry_x,548),1.02,false,_office_peter_entry_progress < 1.0)


func _draw_lab(night: bool) -> void:
	var top := Color(0.045,0.08,0.13) if night else Color(0.34,0.45,0.52)
	var bottom := Color(0.09,0.11,0.17) if night else Color(0.72,0.76,0.75)
	_draw_comic_interior(top,bottom)
	for x in [90.0,260.0,430.0,600.0,770.0,940.0,1110.0]:
		draw_rect(Rect2(x,70,7,430),Color(0.06,0.14,0.19),true)
		draw_rect(Rect2(x+7.0,70,3,430),Color(0.55,0.75,0.8,0.55))
	for y in [145.0,240.0,335.0,430.0]:
		draw_line(Vector2(0,y),Vector2(1280,y),Color(0.08,0.18,0.23,0.48),2.0)
	for x in [70.0,390.0,760.0]:
		draw_rect(Rect2(x,420,115,100),Color(0.1,0.17,0.21))
		draw_rect(Rect2(x,420,115,100),Color(0.006,0.014,0.028),false,4.0)
		draw_rect(Rect2(x+12.0,434,90,40),Color(0.025,0.17,0.22))
		draw_line(Vector2(x+18.0,445),Vector2(x+92.0,445),Color(0.3,0.81,0.9,0.8),2.0)
		draw_line(Vector2(x+18.0,456),Vector2(x+70.0,456),Color(0.3,0.81,0.9,0.6),2.0)
	_draw_reservoir(night,false)
	if not night:
		_draw_peter_person(Vector2(315,548),1.05,false,true)
		_draw_norman(Vector2(710,548),1.05)
		_draw_halftone(Rect2(260,365,560,130),Color(0.9,0.94,1.0,0.06),16.0,0.9)


func _draw_reservoir(night: bool, broken: bool) -> void:
	var glass := Color(0.14,0.57,0.69,0.30) if not night else Color(0.13,0.55,0.72,0.36)
	var rim := Color(0.62,0.83,0.89) if not night else Color(0.26,0.74,0.9)
	draw_rect(Rect2(1005,186,178,376),Color(0.035,0.07,0.09))
	draw_rect(Rect2(1005,186,178,376),Color(0.006,0.014,0.028),false,7.0)
	draw_rect(Rect2(1017,198,154,350),glass)
	draw_rect(Rect2(1017,198,154,350),rim,false,5.0)
	draw_rect(Rect2(1028,208,132,329),Color(0.005,0.012,0.022,0.35))
	var pulse := sin(_clock*2.8)*12.0
	var wobble := sin(_clock*3.4+0.7)*9.0
	var points := PackedVector2Array([
		Vector2(1029,408+pulse),Vector2(1051,395-wobble*0.4),Vector2(1070,414+wobble),
		Vector2(1096,381-pulse),Vector2(1121,410+wobble*0.35),Vector2(1158,397+pulse*0.6),
		Vector2(1158,537),Vector2(1029,537)
	])
	draw_polygon(points,PackedColorArray([Color(0.008,0.012,0.02)]))
	draw_polyline(PackedVector2Array([points[0],points[1],points[2],points[3],points[4],points[5]]),Color(0.12,0.24,0.29),3.0)
	var blob := Vector2(1083.0+sin(_clock*1.5)*24.0,465.0+cos(_clock*2.1)*34.0)
	draw_circle(blob,18.0+sin(_clock*4.0)*2.0,Color(0.012,0.022,0.034))
	draw_circle(blob+Vector2(5,-4),5.0,Color(0.08,0.17,0.2))
	draw_line(Vector2(1090,198),Vector2(1090,154),rim,6.0)
	draw_rect(Rect2(1048,145,86,17),Color(0.12,0.2,0.23))
	draw_rect(Rect2(1048,145,86,17),Color(0.006,0.014,0.028),false,3.0)
	draw_rect(Rect2(993,548,203,19),Color(0.1,0.17,0.21))
	draw_rect(Rect2(993,548,203,19),rim,false,3.0)
	for x in [1035.0,1154.0]:
		draw_circle(Vector2(x,192),5.0,Color(0.8,0.9,0.92))
	if broken:
		draw_polyline(PackedVector2Array([Vector2(1112,190),Vector2(1094,248),Vector2(1121,284),Vector2(1088,340),Vector2(1122,379),Vector2(1104,428)]),Color(0.9,0.97,1.0),5.0)
		draw_polyline(PackedVector2Array([Vector2(1113,275),Vector2(1150,302),Vector2(1130,356)]),Color(0.9,0.97,1.0),3.0)
		draw_polyline(PackedVector2Array([Vector2(1090,350),Vector2(1058,375),Vector2(1075,415)]),Color(0.9,0.97,1.0),2.5)


func _draw_evening() -> void:
	_draw_city_backdrop(Color(0.11,0.07,0.14),Color(0.32,0.13,0.17))
	draw_circle(Vector2(1010,180),64.0,Color(0.98,0.45,0.27,0.65))
	draw_rect(Rect2(0,558,1280,162),Color(0.12,0.14,0.18))
	draw_line(Vector2(0,558),Vector2(1280,558),Color(0.006,0.012,0.025),6.0)
	_draw_peter_person(Vector2(240.0+clampf(_stage_timer/2.9,0.0,1.0)*700.0,558),1.0,false,true)


func _draw_night_lab() -> void:
	_draw_lab(true)
	for x in [160.0,480.0,790.0,1180.0]:
		draw_circle(Vector2(x,74),22.0,Color(0.2,0.72,0.85,0.08))
		draw_circle(Vector2(x,74),6.0,Color(0.25,0.78,0.91,0.85))
	draw_rect(Rect2(0,0,1280,720),Color(0.005,0.012,0.028,0.34))


func _draw_stealth() -> void:
	_draw_night_lab()
	var x := _scanner_x()
	draw_rect(Rect2(x-30.0,185,60,400),Color(1.0,0.12,0.08,0.075))
	draw_line(Vector2(x,190),Vector2(x,580),Color(1.0,0.18,0.12,0.9),4.0)
	draw_circle(Vector2(x,188),9.0,Color(1.0,0.22,0.16))
	draw_circle(Vector2(x,188),15.0,Color(1.0,0.22,0.16,0.13))
	_draw_spider_person(Vector2(_peter_x,548),1.0,false,_peter_crouched,_peter_moving)
	if _tank_near:
		draw_circle(Vector2(1090,380),105.0,Color(0.0,0.8,1.0,0.07))
		draw_arc(Vector2(1090,380),105.0,0.0,TAU,50,Color(0.2,0.8,0.95,0.82),3.0)


func _draw_broken_tank() -> void:
	_draw_reservoir(true,true)
	var progress := clampf(_stage_timer/3.8,0.0,1.0)
	var black := Color(0.008,0.012,0.022)
	var cart_x := 820.0+progress*150.0
	draw_rect(Rect2(cart_x,500,96,55),Color(0.13,0.17,0.21))
	draw_rect(Rect2(cart_x,500,96,55),Color(0.006,0.014,0.026),false,4.0)
	draw_rect(Rect2(cart_x+12,487,70,14),Color(0.38,0.46,0.51))
	draw_circle(Vector2(cart_x+18,560),10.0,Color(0.02,0.025,0.035))
	draw_circle(Vector2(cart_x+78,560),10.0,Color(0.02,0.025,0.035))
	draw_line(Vector2(cart_x+96,510),Vector2(cart_x+134,492),Color(0.42,0.49,0.55),5.0)
	var end := Vector2(1010.0-progress*225.0,426.0+sin(_clock*7.0)*24.0)
	draw_line(Vector2(1090,445),Vector2(1050,462),black,21.0)
	draw_line(Vector2(1050,462),Vector2(1010,447),black,15.0)
	draw_line(Vector2(1010,447),end,black,10.0)
	draw_circle(end,13.0+progress*7.0,black)
	draw_line(end,end+Vector2(-26,24),black,6.0)
	draw_line(end+Vector2(-26,24),end+Vector2(-50,9),black,4.0)
	draw_circle(Vector2(1072,540),18.0,black)
	draw_circle(Vector2(1015,560),11.0,black)
	draw_circle(Vector2(960-progress*110.0,560),8.0,black)
	if _symbiote_attached:
		draw_line(Vector2(824,496),Vector2(842,465),black,10.0)
		draw_line(Vector2(842,465),Vector2(858,448),black,7.0)


func _draw_act_one() -> void:
	draw_rect(Rect2(0,0,1280,720),Color(0.008,0.012,0.028))
	_draw_city_backdrop(Color(0.005,0.01,0.025),Color(0.02,0.055,0.085))
	var pulse := 0.5+0.5*sin(_clock*2.5)
	_draw_halftone(Rect2(270,110,740,480),Color(0.2,0.67,0.82,0.09),17.0,1.1)
	draw_string(ThemeDB.fallback_font,Vector2(310,230),"SPIDER-MAN",HORIZONTAL_ALIGNMENT_LEFT,-1.0,48,Color(0.86,0.92,1.0))
	draw_string(ThemeDB.fallback_font,Vector2(310,300),"ACT I",HORIZONTAL_ALIGNMENT_LEFT,-1.0,34,Color(0.95,0.2,0.18))
	draw_string(ThemeDB.fallback_font,Vector2(310,390),"ЧЁРНЫЙ ПРИЛИВ",HORIZONTAL_ALIGNMENT_LEFT,-1.0,56,Color(0.92,0.96,1.0))
	draw_circle(Vector2(935,335),106.0,Color(0.0,0.0,0.0,0.66+pulse*0.16))
	draw_arc(Vector2(935,335),110.0+pulse*8.0,0.0,TAU,64,Color(0.25,0.75,0.9,0.55),4.0)
	draw_line(Vector2(838,420),Vector2(895,360),Color(0.02,0.025,0.04),21.0)
	draw_line(Vector2(895,360),Vector2(990,300),Color(0.02,0.025,0.04),14.0)


func _draw_city_backdrop(top: Color, bottom: Color) -> void:
	for i in range(8):
		var ratio := float(i)/7.0
		draw_rect(Rect2(0,float(i)*90.0,1280,91),top.lerp(bottom,ratio))
	draw_circle(Vector2(1040,170),96.0,Color(0.95,0.55,0.36,0.08))
	draw_circle(Vector2(1040,170),54.0,Color(1.0,0.7,0.47,0.12))
	for i in range(16):
		var x := float(i)*88.0-20.0
		var h := 105.0+float((i*53)%205)
		draw_rect(Rect2(x,520.0-h,72,h),Color(0.02,0.035,0.07))
		draw_rect(Rect2(x,520.0-h,72,h),Color(0.006,0.012,0.026),false,3.0)
		for row in range(4):
			for col in range(2):
				draw_rect(Rect2(x+12.0+float(col)*32.0,535.0-h+float(row)*34.0,12,16),Color(0.9,0.69,0.42,0.28))
		if i%4==0:
			draw_rect(Rect2(x+19.0,510.0-h,34,12),Color(0.035,0.055,0.09))
	_draw_halftone(Rect2(0,50,420,430),Color(0.8,0.88,1.0,0.07),18.0,1.0)


func _draw_comic_interior(top: Color, bottom: Color) -> void:
	for i in range(8):
		draw_rect(Rect2(0,float(i)*90.0,1280,91),top.lerp(bottom,float(i)/7.0))
	_draw_halftone(Rect2(0,70,300,390),Color(0.8,0.9,1.0,0.09),18.0,1.0)
	for x in [42.0,1238.0]:
		draw_rect(Rect2(x-5.0,60,10,470),Color(0.006,0.014,0.028))
	draw_rect(Rect2(0,520,1280,200),Color(0.12,0.15,0.18))
	draw_line(Vector2(0,520),Vector2(1280,520),Color(0.006,0.014,0.028),6.0)


func _draw_halftone(area: Rect2, dot_color: Color, spacing: float = 18.0, radius: float = 1.0) -> void:
	var x := area.position.x
	while x < area.end.x:
		var y := area.position.y
		while y < area.end.y:
			draw_circle(Vector2(x,y),radius,dot_color)
			y += spacing
		x += spacing


func _draw_human(position: Vector2, scale: float, kind: int, holding_mask: bool = false, moving: bool = false) -> void:
	var speaker: String = ["НОРМАН ОСБОРН","ГАРРИ ОСБОРН","ПИТЕР ПАРКЕР","СЕКРЕТАРЬ OSCORP"][kind]
	var talking := _is_speaking(speaker)
	var phase := _clock*2.7+float(kind)*1.15
	var bob := sin(phase)*1.2 + (sin(_clock*6.0)*1.1 if talking else 0.0)
	var gesture := sin(_clock*7.2+float(kind)) if talking else sin(phase*0.7)*0.12
	var stride := sin(_clock*9.0+float(kind))*3.5 if moving else 0.0
	var ink := Color(0.012,0.018,0.03)
	var skin := Color(0.78,0.56,0.43)
	var skin_shadow := Color(0.49,0.31,0.24)
	var hair := Color(0.19,0.105,0.055)
	var suit := Color(0.035,0.18,0.09)
	var suit_light := Color(0.08,0.30,0.15)
	var suit_shadow := Color(0.018,0.075,0.05)
	var shirt := Color(0.84,0.88,0.91)
	var tie := Color(0.02,0.08,0.045)
	if kind == 1:
		suit=Color(0.065,0.075,0.14)
		suit_light=Color(0.17,0.18,0.29)
		suit_shadow=Color(0.025,0.03,0.075)
		shirt=Color(0.76,0.79,0.88)
		tie=Color(0.48,0.34,0.67)
		hair=Color(0.13,0.065,0.045)
		skin=Color(0.83,0.62,0.49)
		skin_shadow=Color(0.57,0.36,0.28)
	elif kind == 2:
		suit=Color(0.12,0.17,0.23)
		suit_light=Color(0.23,0.30,0.38)
		suit_shadow=Color(0.045,0.075,0.12)
		shirt=Color(0.58,0.64,0.68)
		hair=Color(0.16,0.085,0.045)
		skin=Color(0.85,0.64,0.51)
		skin_shadow=Color(0.59,0.38,0.29)
	elif kind == 3:
		suit=Color(0.11,0.19,0.23)
		suit_light=Color(0.2,0.33,0.38)
		suit_shadow=Color(0.04,0.085,0.12)
		shirt=Color(0.88,0.89,0.85)
		hair=Color(0.28,0.17,0.12)
		skin=Color(0.85,0.66,0.54)

	draw_set_transform(position+Vector2(0,bob),0.0,Vector2(scale,scale))
	var hip := Vector2(0,-43)
	var peter := kind == 2
	var leg_upper_width := 9.5 if peter else 11.0
	var leg_lower_width := 7.6 if peter else 9.0
	var lk := Vector2(-10.0-stride*0.82,-22)
	var rk := Vector2(10.0+stride*0.82,-22)
	var lf := Vector2(-12.0-stride,-1)
	var rf := Vector2(12.0+stride,-1)
	_draw_limb(hip+Vector2(-5.5,0),lk,suit_shadow,ink,leg_upper_width)
	_draw_limb(lk,lf,suit,ink,leg_lower_width)
	_draw_limb(hip+Vector2(5.5,0),rk,suit,ink,leg_upper_width)
	_draw_limb(rk,rf,suit_light,ink,leg_lower_width)
	_draw_boot(lf,ink)
	_draw_boot(rf,ink)

	var sy := -88.0
	var shoulder_half := 14.0 if peter else 16.0
	var waist_half := 7.5 if peter else 9.0
	var side_half := 17.0 if peter else 22.0
	var sl := Vector2(-shoulder_half,sy)
	var sr := Vector2(shoulder_half,sy)
	var torso := PackedVector2Array([
		Vector2(-shoulder_half,-93),Vector2(shoulder_half,-93),
		Vector2(side_half,-77),Vector2(waist_half,-47),
		Vector2(waist_half,-42),Vector2(-waist_half,-42),
		Vector2(-waist_half,-47),Vector2(-side_half,-77)
	])
	draw_polygon(torso,PackedColorArray([suit]))
	draw_polyline(PackedVector2Array([torso[0],torso[1],torso[2],torso[3],torso[4],torso[5],torso[6],torso[7],torso[0]]),ink,3.3)
	draw_polygon(PackedVector2Array([Vector2(-7,-91),Vector2(7,-91),Vector2(9,-48),Vector2(-9,-48)]),PackedColorArray([shirt]))
	if kind==2:
		draw_polygon(PackedVector2Array([
			Vector2(-shoulder_half-1.0,-91),Vector2(-6.0,-88),Vector2(-3.0,-49),
			Vector2(-waist_half-4.0,-44),Vector2(-side_half-1.0,-61)
		]),PackedColorArray([suit_shadow]))
		draw_polygon(PackedVector2Array([
			Vector2(shoulder_half+1.0,-91),Vector2(6.0,-88),Vector2(3.0,-49),
			Vector2(waist_half+4.0,-44),Vector2(side_half+1.0,-61)
		]),PackedColorArray([suit_light]))
		draw_line(Vector2(-6,-89),Vector2(0,-46),Color(0.48,0.56,0.63),1.6)
	else:
		draw_polygon(PackedVector2Array([Vector2(-13,-92),Vector2(-5,-83),Vector2(0,-72),Vector2(-10,-78)]),PackedColorArray([suit_shadow]))
		draw_polygon(PackedVector2Array([Vector2(13,-92),Vector2(5,-83),Vector2(0,-72),Vector2(10,-78)]),PackedColorArray([suit_light]))
		draw_polygon(PackedVector2Array([Vector2(-8,-92),Vector2(-2,-86),Vector2(0,-78),Vector2(-12,-88)]),PackedColorArray([shirt]))
		draw_polygon(PackedVector2Array([Vector2(8,-92),Vector2(2,-86),Vector2(0,-78),Vector2(12,-88)]),PackedColorArray([shirt]))
		draw_polygon(PackedVector2Array([Vector2(-4,-87),Vector2(4,-87),Vector2(6,-48),Vector2(0,-43),Vector2(-6,-48)]),PackedColorArray([tie]))
		for y in [-70.0,-57.0]: draw_circle(Vector2(0,y),1.4,Color(0.75,0.65,0.38))
	if kind==1:
		for y in [-82.0,-71.0,-60.0]:
			draw_line(Vector2(-18,y),Vector2(-10,y+1),Color(0.34,0.35,0.47),1.0)
			draw_line(Vector2(10,y+1),Vector2(18,y),Color(0.34,0.35,0.47),1.0)

	var arm_upper_width := 7.4 if peter else 9.0
	var arm_lower_width := 5.9 if peter else 7.0
	var be := sl+Vector2(-7,15)
	var bh := be+Vector2(-3,13)
	var fe := sr+Vector2(8.0,16.0+(gesture*5.0 if talking else 0.0))
	var fh := fe+Vector2(4,12)
	if talking:
		fe += Vector2(gesture*4.0,-gesture*4.0)
		fh += Vector2(gesture*11.0,-9.0-absf(gesture)*5.0)
	if kind==2 and holding_mask:
		fe=sr+Vector2(9,13)
		fh=Vector2(34,-66)
	_draw_limb(sl,be,suit_shadow,ink,arm_upper_width)
	_draw_limb(be,bh,suit,ink,arm_lower_width)
	_draw_limb(sr,fe,suit_light,ink,arm_upper_width)
	_draw_limb(fe,fh,suit,ink,arm_lower_width)
	draw_circle(bh,4.0,skin_shadow)
	draw_circle(fh,4.3,skin)
	if kind==0:
		draw_rect(Rect2(-18,-46,36,5),suit_shadow,true)
		draw_rect(Rect2(-4,-47,8,7),Color(0.75,0.59,0.28),true)
	elif kind==2:
		draw_rect(Rect2(-17,-46,34,5),Color(0.035,0.045,0.065),true)

	var head_tilt := sin(_clock*2.1+float(kind))*0.035
	if talking: head_tilt += sin(_clock*6.0)*0.055
	var head_center := Vector2(0,-108)
	draw_rect(Rect2(-6,-101,12,14),skin,true)
	draw_set_transform(position+Vector2(0,bob)+head_center*scale,head_tilt,Vector2(scale,scale))
	_draw_oval(Vector2.ZERO,12.0,14.5,skin,ink,2.3)
	var hair_pts := PackedVector2Array()
	if kind==0:
		hair_pts=PackedVector2Array([Vector2(-13,-3),Vector2(-12,-15),Vector2(-5,-19),Vector2(5,-19),Vector2(13,-12),Vector2(12,-5),Vector2(7,-9),Vector2(1,-10),Vector2(-7,-7)])
	elif kind==1:
		hair_pts=PackedVector2Array([Vector2(-13,-2),Vector2(-14,-13),Vector2(-8,-18),Vector2(-3,-15),Vector2(2,-20),Vector2(8,-16),Vector2(13,-10),Vector2(13,-2),Vector2(7,-7),Vector2(0,-9),Vector2(-8,-6)])
	else:
		hair_pts=PackedVector2Array([Vector2(-13,-2),Vector2(-13,-14),Vector2(-7,-19),Vector2(-1,-16),Vector2(4,-20),Vector2(10,-16),Vector2(13,-7),Vector2(8,-11),Vector2(2,-9),Vector2(-4,-6)])
	draw_polygon(hair_pts,PackedColorArray([hair]))
	draw_polyline(hair_pts,ink,2.5)
	if kind==1:
		for curl in [Vector2(-9,-15),Vector2(-2,-17),Vector2(5,-16),Vector2(11,-10)]:
			draw_arc(curl,3.5,PI,TAU,10,hair.lightened(0.18),1.8)
	else:
		draw_line(Vector2(-11,-12),Vector2(-4,-16),hair.lightened(0.16),1.6)
		draw_line(Vector2(0,-16),Vector2(8,-14),hair.lightened(0.16),1.6)
	var blink := fposmod(_clock*0.46+float(kind)*0.7,4.8)<0.12
	if blink:
		draw_line(Vector2(-7,-2),Vector2(-2,-2),ink,1.7)
		draw_line(Vector2(3,-2),Vector2(8,-2),ink,1.7)
	else:
		draw_line(Vector2(-7,-3),Vector2(-2,-4),ink,1.8)
		draw_line(Vector2(3,-4),Vector2(8,-3),ink,1.8)
		draw_circle(Vector2(-5,0),1.5,Color(0.045,0.055,0.07))
		draw_circle(Vector2(6,0),1.5,Color(0.045,0.055,0.07))
	draw_line(Vector2(-1,0),Vector2(1,4),skin_shadow,1.3)
	if talking and sin(_clock*15.0)>0.0:
		_draw_oval(Vector2(1,7.5),2.7,2.2,Color(0.24,0.075,0.065),ink,0.9)
	else:
		draw_line(Vector2(-3.5,7.5),Vector2(4.5,7.5),Color(0.3,0.1,0.09),1.5)
	if kind==0:
		draw_line(Vector2(-8,-6),Vector2(-2,-5),skin_shadow,1.3)
		draw_line(Vector2(3,-5),Vector2(9,-6),skin_shadow,1.3)
	draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
	if holding_mask: _draw_spider_mask(position+Vector2(42.0*scale,-65.0*scale),scale)


func _draw_norman(position: Vector2, scale: float = 1.0) -> void:
	_draw_human(position,scale,0)


func _draw_harry(position: Vector2, scale: float = 1.0) -> void:
	_draw_human(position,scale,1)


func _draw_peter_person(position: Vector2, scale: float = 1.0, holding_mask: bool = false, moving: bool = false) -> void:
	_draw_human(position,scale,2,holding_mask,moving)


func _draw_human_reception(position: Vector2, scale: float = 1.0) -> void:
	_draw_human(position,scale,3)


func _draw_spider_person(position: Vector2, scale: float = 1.0, infected: bool = false, crouched: bool = false, moving: bool = false) -> void:
	var y_scale := 0.72 if crouched else 1.0
	var stride := sin(_clock*12.0) if moving else sin(_clock*3.1)*0.06
	var bob := -absf(stride)*2.2 if moving else sin(_clock*3.6)*0.9
	draw_set_transform(position+Vector2(0,bob),sin(_clock*2.4)*0.012,Vector2(scale,scale*y_scale))
	var ink := Color(0.012,0.016,0.028)
	var red := Color(0.84,0.11,0.16)
	var red_dark := Color(0.54,0.05,0.1)
	var blue := Color(0.08,0.29,0.48)
	var blue_dark := Color(0.04,0.15,0.28)
	var black := Color(0.006,0.01,0.018)
	var hip := Vector2(0,-37)
	var sy := -70.0
	var lk := Vector2(-6.0-stride*8.5,-19)
	var lf := Vector2(-10.0-stride*14.0,-1)
	var rk := Vector2(7.0+stride*9.0,-19)
	var rf := Vector2(10.0+stride*15.0,-1)
	if crouched:
		lk=Vector2(-14,-14)
		lf=Vector2(-22,-1)
		rk=Vector2(14,-16)
		rf=Vector2(24,-1)
	_draw_limb(hip+Vector2(-4,0),lk,blue_dark,ink,10)
	_draw_limb(lk,lf,red_dark,ink,8.2)
	_draw_spider_boot(lf,red_dark,ink)
	_draw_limb(hip+Vector2(4,0),rk,blue,ink,10.5)
	_draw_limb(rk,rf,red,ink,8.5)
	_draw_spider_boot(rf,red,ink)
	var torso := PackedVector2Array([Vector2(-13,sy-3),Vector2(13,sy-3),Vector2(8,hip.y+2),Vector2(-8,hip.y+2)])
	draw_polygon(torso,PackedColorArray([blue]))
	draw_polygon(PackedVector2Array([Vector2(-7.5,sy-3),Vector2(8.5,sy-3),Vector2(5.5,hip.y-4),Vector2(-5.5,hip.y-4)]),PackedColorArray([red]))
	draw_polygon(PackedVector2Array([Vector2(-12.5,sy-2),Vector2(-5.5,sy-2),Vector2(-4.5,hip.y+1),Vector2(-8,hip.y+1)]),PackedColorArray([blue_dark]))
	draw_polyline(PackedVector2Array([torso[0],torso[1],torso[2],torso[3],torso[0]]),ink,2.2)
	draw_rect(Rect2(-8,hip.y-5,16,6),red,true)
	var emblem := Vector2(1.5,sy+12)
	draw_circle(emblem,2.2,ink)
	for side in [-1.0,1.0]:
		draw_line(emblem,emblem+Vector2(side*6,-4.5),ink,1.3)
		draw_line(emblem,emblem+Vector2(side*6.4,0.5),ink,1.3)
		draw_line(emblem,emblem+Vector2(side*5.5,5),ink,1.3)
	var bs := Vector2(-8,sy)
	var be := bs+Vector2(-8+stride*4,12)
	var bh := be+Vector2(-4+stride*3,10)
	_draw_limb(bs,be,blue_dark,ink,7.5)
	_draw_limb(be,bh,red_dark,ink,6.8)
	draw_circle(bh,4,red_dark)
	var fs := Vector2(8,sy)
	var fe := fs+Vector2(9-stride*3,11)
	var fh := fe+Vector2(10-stride*3,4)
	if crouched: fe=fs+Vector2(14,2)
	fh=fe+Vector2(10,8)
	_draw_limb(fs,fe,blue,ink,8)
	_draw_limb(fe,fh,red,ink,7)
	draw_circle(fh,4.5,ink)
	draw_circle(fh,3.3,red)
	var head := Vector2(2,sy-16)
	_draw_oval(head,12.5,15,red,ink,2.2)
	var e1 := PackedVector2Array([head+Vector2(-1,-3),head+Vector2(-10,-8),head+Vector2(-9,2),head+Vector2(-2,3)])
	var e2 := PackedVector2Array([head+Vector2(2,-3),head+Vector2(11,-8),head+Vector2(10,2),head+Vector2(3,3)])
	draw_polygon(e1,PackedColorArray([Color(0.96,0.98,1.0)]))
	draw_polyline(PackedVector2Array([e1[0],e1[1],e1[2],e1[3],e1[0]]),ink,1.7)
	draw_polygon(e2,PackedColorArray([Color(0.96,0.98,1.0)]))
	draw_polyline(PackedVector2Array([e2[0],e2[1],e2[2],e2[3],e2[0]]),ink,1.7)
	if infected:
		draw_line(Vector2(-25,-72),Vector2(-6,-50),black,9)
		draw_line(Vector2(-6,-50),Vector2(18,-62),black,7)
		draw_line(Vector2(18,-62),Vector2(28,-40),black,5)
		draw_circle(Vector2(22,-87),7,black)
		draw_arc(head,15,0,PI,24,black,3.5)
		draw_line(Vector2(-18,-96),Vector2(-27,-110),black,4)
	draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)


func _draw_spider_swing_pose(position: Vector2, angle: float, scale: float, progress: float) -> void:
	draw_set_transform(position,angle,Vector2(scale,scale))
	var ink := Color(0.012,0.016,0.028)
	var red := Color(0.84,0.11,0.16)
	var blue := Color(0.08,0.29,0.48)
	var hip := Vector2(0,-37)
	var sy := -70.0
	var k1 := Vector2(-18.0-sin(progress*PI)*4,-25)
	var f1 := Vector2(-31,-18)
	var k2 := Vector2(17,-33.0+sin(progress*PI)*5)
	var f2 := Vector2(29,-23)
	_draw_limb(hip+Vector2(-4,0),k1,blue,ink,10)
	_draw_limb(k1,f1,red,ink,8)
	_draw_spider_boot(f1,red,ink)
	_draw_limb(hip+Vector2(4,0),k2,blue,ink,10)
	_draw_limb(k2,f2,red,ink,8)
	_draw_spider_boot(f2,red,ink)
	var torso := PackedVector2Array([Vector2(-13,sy-3),Vector2(13,sy-3),Vector2(8,hip.y+2),Vector2(-8,hip.y+2)])
	draw_polygon(torso,PackedColorArray([blue]))
	draw_polygon(PackedVector2Array([Vector2(-7,sy-3),Vector2(8,sy-3),Vector2(5,hip.y-4),Vector2(-5,hip.y-4)]),PackedColorArray([red]))
	draw_polyline(PackedVector2Array([torso[0],torso[1],torso[2],torso[3],torso[0]]),ink,2.2)
	var ls := Vector2(-8,sy)
	var le := ls+Vector2(-13,-2)
	var lh := le+Vector2(-11,-11)
	_draw_limb(ls,le,blue,ink,8)
	_draw_limb(le,lh,red,ink,7)
	draw_circle(lh,4,red)
	var rs := Vector2(8,sy)
	var re := rs+Vector2(12,-17)
	var rh := re+Vector2(9,-22)
	_draw_limb(rs,re,blue,ink,8)
	_draw_limb(re,rh,red,ink,7)
	draw_circle(rh,4.5,ink)
	draw_circle(rh,3.4,red)
	var head := Vector2(3,sy-16)
	_draw_oval(head,12.5,15,red,ink,2.2)
	var eye1 := PackedVector2Array([head+Vector2(-1,-3),head+Vector2(-10,-8),head+Vector2(-9,2),head+Vector2(-2,3)])
	var eye2 := PackedVector2Array([head+Vector2(2,-3),head+Vector2(11,-8),head+Vector2(10,2),head+Vector2(3,3)])
	draw_polygon(eye1,PackedColorArray([Color.WHITE]))
	draw_polyline(PackedVector2Array([eye1[0],eye1[1],eye1[2],eye1[3],eye1[0]]),ink,1.7)
	draw_polygon(eye2,PackedColorArray([Color.WHITE]))
	draw_polyline(PackedVector2Array([eye2[0],eye2[1],eye2[2],eye2[3],eye2[0]]),ink,1.7)
	draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)


func _draw_spider_boot(foot: Vector2, color: Color, ink: Color) -> void:
	var boot := PackedVector2Array([foot+Vector2(-6,-4),foot+Vector2(7,-4),foot+Vector2(11,2),foot+Vector2(-8,3)])
	draw_polygon(boot,PackedColorArray([color]))
	draw_polyline(PackedVector2Array([boot[0],boot[1],boot[2],boot[3],boot[0]]),ink,1.8)


func _draw_spider_mask(position: Vector2, scale: float) -> void:
	draw_set_transform(position,-0.18,Vector2(scale,scale))
	var ink := Color(0.012,0.016,0.028)
	draw_circle(Vector2.ZERO,10,Color(0.68,0.06,0.1))
	draw_circle(Vector2.ZERO,10,ink)
	draw_polygon(PackedVector2Array([Vector2(-8,-2),Vector2(-2,-7),Vector2(-2,0),Vector2(-7,3)]),PackedColorArray([Color.WHITE]))
	draw_polygon(PackedVector2Array([Vector2(8,-2),Vector2(2,-7),Vector2(2,0),Vector2(7,3)]),PackedColorArray([Color.WHITE]))
	draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)


func _draw_boot(foot: Vector2, ink: Color) -> void:
	draw_rect(Rect2(foot.x-8,-8,20,8),Color(0.025,0.035,0.05),true)
	draw_rect(Rect2(foot.x-8,-8,20,8),ink,false,1.8)


func _draw_limb(a: Vector2, b: Vector2, color: Color, ink: Color, width: float) -> void:
	draw_line(a,b,ink,width+4.5)
	draw_line(a,b,color,width)
	draw_line(a+Vector2(-1,-2),b+Vector2(-1,-2),color.lightened(0.22),maxf(1.2,width*0.16))


func _draw_oval(center: Vector2, radius_x: float, radius_y: float, fill: Color, outline: Color, outline_width: float) -> void:
	var points := PackedVector2Array()
	for i in range(28):
		var angle := float(i)*TAU/28.0
		points.append(center+Vector2(cos(angle)*radius_x,sin(angle)*radius_y))
	draw_polygon(points,PackedColorArray([fill]))
	points.append(points[0])
	draw_polyline(points,outline,outline_width)
