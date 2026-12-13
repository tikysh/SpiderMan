extends Control

signal act_one_started

enum Stage {
	ROOFTOP,
	SWING_AWAY,
	PETER_ROOFTOP,
	LOBBY,
	OFFICE,
	LAB,
	EVENING,
	NIGHT_ENTRY,
	STEALTH,
	TANK_BREAK,
	PANIC,
	ESCAPE,
	ACT_ONE
}

const STAGE_STEALTH := 8
const STAGE_TANK_BREAK := 9
const STAGE_ACT_ONE := 12
const VIEW_SIZE := Vector2(1280.0, 720.0)

const ROOFTOP_LINES := [
	{"speaker": "НОРМАН ОСБОРН", "text": "Человек-паук! Ты даже не представляешь, сколько жизней сегодня спас. Октавиус терроризировал меня и моих сотрудников. Спасибо."},
	{"speaker": "ГАРРИ ОСБОРН", "text": "Пап, может, оставим благодарности для прессы? Тут всё-таки крыша Oscorp."},
	{"speaker": "НОРМАН ОСБОРН", "text": "Гарри, он заслужил услышать это лично."},
	{"speaker": "ЧЕЛОВЕК-ПАУК", "text": "Я рад, что все целы. Только, пожалуйста, держите следующие эксперименты под замком."},
	{"speaker": "НОРМАН ОСБОРН", "text": "Разумеется. И всё же... у меня есть кое-что, что может тебя заинтересовать. Я хотел бы показать это лично."},
	{"speaker": "ЧЕЛОВЕК-ПАУК", "text": "Посмотрим, мистер Осборн. У меня ещё пара дел. Но я загляну."}
]

const ROOFTOP_PETER_LINES := [
	{"speaker": "ПИТЕР ПАРКЕР", "text": "Норман Осборн, Гарри Осборн и секретная лаборатория. Отличный набор для обычного вторника."},
	{"speaker": "ПИТЕР ПАРКЕР", "text": "Ладно. Маску — в рюкзак. На этот раз попробую войти как нормальный человек."}
]

const LOBBY_LINES := [
	{"speaker": "СЕКРЕТАРЬ OSCORP", "text": "Мистер Паркер? Мистер Осборн ожидает вас. Лифт уже вызван."},
	{"speaker": "ПИТЕР ПАРКЕР", "text": "Спасибо. Надеюсь, я не опоздал."}
]

const OFFICE_LINES := [
	{"speaker": "ГАРРИ ОСБОРН", "text": "Ты обещал, что больше не будешь показывать образец посторонним."},
	{"speaker": "НОРМАН ОСБОРН", "text": "Питер не посторонний. И после сегодняшнего дня я доверяю ему больше, чем половине совета директоров."},
	{"speaker": "ПИТЕР ПАРКЕР", "text": "Эм... я вовремя?"},
	{"speaker": "НОРМАН ОСБОРН", "text": "Питер! Рад, что ты пришёл. Гарри, мы продолжим позже."},
	{"speaker": "ГАРРИ ОСБОРН", "text": "Конечно. Увидимся, Питер. И удачи с папиными сюрпризами."},
	{"speaker": "ПИТЕР ПАРКЕР", "text": "Звучит так, будто мне стоит насторожиться."},
	{"speaker": "НОРМАН ОСБОРН", "text": "Ничего опасного. Я просто хочу показать тебе одну находку. Пойдём."}
]

const LAB_LINES := [
	{"speaker": "НОРМАН ОСБОРН", "text": "Образец доставили вместе с обломками исследовательского модуля. Мы до сих пор не знаем, откуда он взялся."},
	{"speaker": "ПИТЕР ПАРКЕР", "text": "Это похоже на нефть... только она движется против силы тяжести."},
	{"speaker": "НОРМАН ОСБОРН", "text": "Он реагирует на тепло, звук и электрические импульсы. Иногда датчики фиксируют ответ ещё до того, как мы включаем стимуляцию."},
	{"speaker": "ПИТЕР ПАРКЕР", "text": "То есть он будто понимает, что происходит вокруг?"},
	{"speaker": "НОРМАН ОСБОРН", "text": "Именно поэтому резервуар герметичен. Сейчас образец стабилен и никому не угрожает."},
	{"speaker": "ПИТЕР ПАРКЕР", "text": "Я бы не выпускал его из поля зрения. И точно не стал бы трогать."},
	{"speaker": "НОРМАН ОСБОРН", "text": "Согласен. Я хотел услышать мнение человека, который не раз сталкивался с необъяснимым."},
	{"speaker": "ПИТЕР ПАРКЕР", "text": "Тогда мой совет — не торопитесь с экспериментами."},
	{"speaker": "НОРМАН ОСБОРН", "text": "Обещаю. На сегодня всё. Спасибо, Питер."}
]

const NIGHT_LINES := [
	{"speaker": "ПИТЕР ПАРКЕР", "text": "01:43. Я знаю, что обещал не трогать образец... но хочу проверить одну вещь."},
	{"speaker": "ПИТЕР ПАРКЕР", "text": "Только посмотрю на показания. Никаких прикосновений. Пять минут — и домой."}
]

const PANIC_LINES := [
	{"speaker": "ПИТЕР ПАРКЕР", "text": "Нет! Нет-нет-нет... Норман, только не это!"},
	{"speaker": "ПИТЕР ПАРКЕР", "text": "Что за... Оно на мне?! Слезь! СЛЕЗЬ!"},
	{"speaker": "СИМБИОТ", "text": "..." }
]

var _stage: Stage = Stage.ROOFTOP
var _dialogue_lines: Array = []
var _dialogue_index: int = 0
var _dialogue_after: Stage = Stage.SWING_AWAY
var _dialogue_active: bool = false
var _stage_timer: float = 0.0
var _clock: float = 0.0
var _peter_x: float = 120.0
var _peter_crouched: bool = false
var _scanner_time: float = 0.0
var _scanner_alert: float = 0.0
var _scanner_cooldown: float = 0.0
var _notice_timer: float = 0.0
var _tank_near: bool = false
var _symbiote_attached: bool = false
var _ending_acknowledged: bool = false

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
	_begin_dialogue(Stage.ROOFTOP, ROOFTOP_LINES, Stage.SWING_AWAY)
	queue_redraw()


func _build_ui() -> void:
	_chapter_label = Label.new()
	_chapter_label.position = Vector2(34.0, 22.0)
	_chapter_label.size = Vector2(850.0, 30.0)
	_chapter_label.add_theme_font_size_override("font_size", 18)
	_chapter_label.add_theme_color_override("font_color", Color(0.62, 0.9, 1.0))
	_chapter_label.add_theme_color_override("font_outline_color", Color(0.015, 0.02, 0.04))
	_chapter_label.add_theme_constant_override("outline_size", 5)
	add_child(_chapter_label)

	_mission_label = Label.new()
	_mission_label.position = Vector2(34.0, 60.0)
	_mission_label.size = Vector2(760.0, 28.0)
	_mission_label.add_theme_font_size_override("font_size", 17)
	_mission_label.add_theme_color_override("font_color", Color(0.95, 0.92, 0.77))
	_mission_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_mission_label.add_theme_constant_override("outline_size", 4)
	_mission_label.visible = false
	add_child(_mission_label)

	_notice_label = Label.new()
	_notice_label.position = Vector2(300.0, 138.0)
	_notice_label.size = Vector2(680.0, 38.0)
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
	_dialogue_panel.offset_top = -184.0
	_dialogue_panel.offset_right = -28.0
	_dialogue_panel.offset_bottom = -18.0
	_dialogue_panel.color = Color(0.015, 0.025, 0.055, 0.94)
	_dialogue_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dialogue_panel)

	_speaker_label = Label.new()
	_speaker_label.position = Vector2(24.0, 14.0)
	_speaker_label.size = Vector2(1140.0, 27.0)
	_speaker_label.add_theme_font_size_override("font_size", 18)
	_speaker_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.28))
	_speaker_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_speaker_label.add_theme_constant_override("outline_size", 4)
	_dialogue_panel.add_child(_speaker_label)

	_dialogue_label = Label.new()
	_dialogue_label.position = Vector2(24.0, 49.0)
	_dialogue_label.size = Vector2(1140.0, 76.0)
	_dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialogue_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_dialogue_label.add_theme_font_size_override("font_size", 21)
	_dialogue_label.add_theme_color_override("font_color", Color(0.94, 0.96, 1.0))
	_dialogue_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_dialogue_label.add_theme_constant_override("outline_size", 2)
	_dialogue_panel.add_child(_dialogue_label)

	_prompt_label = Label.new()
	_prompt_label.position = Vector2(24.0, 130.0)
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
	_stealth_hint_label.position = Vector2(30.0, 657.0)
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
	if _notice_timer > 0.0:
		_notice_timer = maxf(0.0, _notice_timer - delta)
		_notice_label.visible = _notice_timer > 0.0

	if _dialogue_active:
		if Input.is_action_just_pressed("confirm"):
			_advance_dialogue()
	else:
		match _stage:
			Stage.SWING_AWAY, Stage.EVENING, Stage.ESCAPE:
				_stage_timer += delta
				var duration := 2.8 if _stage == Stage.SWING_AWAY else (2.6 if _stage == Stage.EVENING else 2.4)
				if _stage_timer >= duration:
					if _stage == Stage.SWING_AWAY:
						_enter_stage(Stage.PETER_ROOFTOP)
					elif _stage == Stage.EVENING:
						_enter_stage(Stage.NIGHT_ENTRY)
					else:
						_enter_stage(Stage.ACT_ONE)
			Stage.STEALTH:
				_process_stealth(delta)
			Stage.TANK_BREAK:
				_stage_timer += delta
				if _stage_timer >= 3.6:
					_symbiote_attached = true
					_enter_stage(Stage.PANIC)
			Stage.ACT_ONE:
				if Input.is_action_just_pressed("confirm") and not _ending_acknowledged:
					_ending_acknowledged = true
					_prompt_label.text = "АКТ I НАЧАЛСЯ  •  R — начать игру заново"
					act_one_started.emit()

	queue_redraw()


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
	if _dialogue_index < 0 or _dialogue_index >= _dialogue_lines.size():
		return
	var line: Dictionary = _dialogue_lines[_dialogue_index]
	_speaker_label.text = String(line.get("speaker", ""))
	_dialogue_label.text = String(line.get("text", ""))


func _advance_dialogue() -> void:
	if not _dialogue_active:
		return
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
	_set_chapter_title()

	match _stage:
		Stage.SWING_AWAY:
			_mission_label.visible = true
			_mission_label.text = "OSCORP • КРЫША  |  Питер уходит, чтобы вернуться без маски"
		Stage.PETER_ROOFTOP:
			_begin_dialogue(Stage.PETER_ROOFTOP, ROOFTOP_PETER_LINES, Stage.LOBBY)
		Stage.LOBBY:
			_begin_dialogue(Stage.LOBBY, LOBBY_LINES, Stage.OFFICE)
		Stage.OFFICE:
			_begin_dialogue(Stage.OFFICE, OFFICE_LINES, Stage.LAB)
		Stage.LAB:
			_begin_dialogue(Stage.LAB, LAB_LINES, Stage.EVENING)
		Stage.EVENING:
			_mission_label.visible = true
			_mission_label.text = "ПОЗЖЕ ВЕЧЕРОМ  |  Питер покидает Oscorp"
		Stage.NIGHT_ENTRY:
			_begin_dialogue(Stage.NIGHT_ENTRY, NIGHT_LINES, Stage.STEALTH)
		Stage.STEALTH:
			_peter_x = 118.0
			_peter_crouched = false
			_scanner_time = 0.0
			_scanner_alert = 0.0
			_scanner_cooldown = 0.0
			_tank_near = false
			_dialogue_panel.visible = false
			_mission_label.visible = true
			_mission_label.text = "ЦЕЛЬ: добраться до резервуара, не попав в луч сканера"
			_prompt_label.text = ""
			_stealth_hint_label.text = "A / D — ДВИЖЕНИЕ     S / ↓ — ПРИГНУТЬСЯ     E — ОСМОТРЕТЬ РЕЗЕРВУАР"
			_stealth_hint_label.visible = true
			_alert_back.visible = true
			_alert_fill.visible = true
		Stage.TANK_BREAK:
			_mission_label.visible = true
			_mission_label.text = "ОШИБКА: РЕЗЕРВУАР ПОВРЕЖДЁН"
			_prompt_label.text = ""
		Stage.PANIC:
			_begin_dialogue(Stage.PANIC, PANIC_LINES, Stage.ESCAPE)
		Stage.ESCAPE:
			_mission_label.visible = true
			_mission_label.text = "НЕИЗВЕСТНЫЙ ОБРАЗЕЦ ПОКИНУЛ РЕЗЕРВУАР"
		Stage.ACT_ONE:
			_dialogue_panel.visible = true
			_speaker_label.text = "ПРОДОЛЖЕНИЕ СЛЕДУЕТ"
			_dialogue_label.text = "Питер выбрался из Oscorp. Но теперь внутри его костюма есть нечто, чего там раньше не было."
			_prompt_label.text = "ENTER — завершить пролог"
			_mission_label.visible = false


func _set_chapter_title() -> void:
	match _stage:
		Stage.ROOFTOP, Stage.SWING_AWAY:
			_chapter_label.text = "ПОСЛЕ БИТВЫ  •  КРЫША OSCORP"
		Stage.PETER_ROOFTOP:
			_chapter_label.text = "НЕМНОГО СПУСТЯ  •  КРЫША СОСЕДНЕГО ЗДАНИЯ"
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
	if Input.is_action_pressed("move_left"):
		direction -= 1.0
	if Input.is_action_pressed("move_right"):
		direction += 1.0
	_peter_crouched = Input.is_action_pressed("move_down")
	var speed := 112.0 if _peter_crouched else 194.0
	_peter_x = clampf(_peter_x + direction * speed * delta, 90.0, 1130.0)

	var scanner_x := _scanner_x()
	if absf(_peter_x - scanner_x) < 38.0 and not _peter_crouched and _scanner_cooldown <= 0.0:
		_scanner_alert = minf(1.0, _scanner_alert + delta * 1.45)
	else:
		_scanner_alert = maxf(0.0, _scanner_alert - delta * 1.1)

	if _scanner_alert >= 1.0:
		_peter_x = maxf(110.0, _peter_x - 220.0)
		_scanner_alert = 0.0
		_scanner_cooldown = 1.8
		_notice_label.text = "СКАНЕР ЗАМЕТИЛ ДВИЖЕНИЕ — пережди луч за укрытием"
		_notice_timer = 2.1
		_notice_label.visible = true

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


func _draw() -> void:
	match _stage:
		Stage.ROOFTOP, Stage.SWING_AWAY, Stage.PETER_ROOFTOP:
			_draw_rooftop()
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
			_draw_spider_person(Vector2(180.0, 600.0), 1.0, false)
		Stage.STEALTH:
			_draw_stealth()
		Stage.TANK_BREAK, Stage.PANIC:
			_draw_night_lab()
			_draw_broken_tank()
			if _symbiote_attached:
				_draw_spider_person(Vector2(825.0, 600.0), 1.05, true)
			else:
				_draw_spider_person(Vector2(1010.0, 600.0), 1.0, false)
		Stage.ESCAPE:
			_draw_night_lab()
			_draw_broken_tank()
			_draw_spider_person(Vector2(1000.0 + sin(_clock * 8.0) * 18.0, 600.0), 1.0, true)
		Stage.ACT_ONE:
			_draw_act_one()


func _draw_rooftop() -> void:
	draw_rect(Rect2(Vector2.ZERO, VIEW_SIZE), Color(0.055, 0.075, 0.14))
	draw_rect(Rect2(0.0, 280.0, 1280.0, 290.0), Color(0.12, 0.16, 0.25))
	for i in range(14):
		var x := float(i) * 98.0
		var h := 120.0 + float((i * 43) % 170)
		draw_rect(Rect2(x, 555.0 - h, 78.0, h), Color(0.025, 0.04, 0.075))
		for row in range(4):
			for col in range(2):
				draw_rect(Rect2(x + 13.0 + float(col) * 34.0, 570.0 - h + float(row) * 28.0, 12.0, 14.0), Color(0.65, 0.72, 0.83, 0.25))
	draw_rect(Rect2(870.0, 120.0, 330.0, 420.0), Color(0.035, 0.065, 0.11))
	draw_rect(Rect2(870.0, 120.0, 330.0, 420.0), Color(0.02, 0.03, 0.055), false, 6.0)
	draw_circle(Vector2(1035.0, 290.0), 74.0, Color(0.1, 0.55, 0.78, 0.12))
	draw_arc(Vector2(1035.0, 290.0), 58.0, 0.0, TAU, 48, Color(0.3, 0.82, 0.95), 5.0)
	draw_string(ThemeDB.fallback_font, Vector2(960.0, 380.0), "OSCORP", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 32, Color(0.6, 0.82, 0.9))
	draw_rect(Rect2(0.0, 565.0, 1280.0, 155.0), Color(0.16, 0.18, 0.22))
	draw_line(Vector2(0.0, 565.0), Vector2(1280.0, 565.0), Color(0.62, 0.68, 0.73), 4.0)
	for x in range(50, 1280, 130):
		draw_line(Vector2(float(x), 588.0), Vector2(float(x + 45), 588.0), Color(0.4, 0.45, 0.5), 3.0)

	if _stage == Stage.PETER_ROOFTOP:
		_draw_peter_person(Vector2(640.0, 565.0), 1.05, true)
		draw_circle(Vector2(681.0, 478.0), 12.0, Color(0.78, 0.08, 0.1))
		draw_arc(Vector2(681.0, 478.0), 12.0, 0.0, TAU, 20, Color(0.02, 0.02, 0.03), 2.0)
	else:
		_draw_norman(Vector2(390.0, 565.0), 0.98)
		_draw_harry(Vector2(690.0, 565.0), 0.98)
		var spider_position := Vector2(1010.0, 565.0)
		if _stage == Stage.SWING_AWAY:
			var swing := clampf(_stage_timer / 2.8, 0.0, 1.0)
			spider_position = Vector2(1010.0 + swing * 330.0, 565.0 - swing * 300.0)
			var web_end := spider_position + Vector2(145.0, -180.0)
			draw_line(Vector2(1010.0, 390.0), web_end, Color(0.88, 0.94, 1.0), 2.0)
			draw_circle(web_end, 5.0, Color.WHITE)
		_draw_spider_person(spider_position, 0.98, false)


func _draw_lobby() -> void:
	draw_rect(Rect2(Vector2.ZERO, VIEW_SIZE), Color(0.055, 0.075, 0.105))
	for i in range(9):
		var x := 34.0 + float(i) * 150.0
		draw_rect(Rect2(x, 85.0, 118.0, 445.0), Color(0.11, 0.2, 0.29))
		draw_rect(Rect2(x + 7.0, 92.0, 104.0, 430.0), Color(0.2, 0.34, 0.43, 0.62))
		draw_line(Vector2(x + 58.0, 95.0), Vector2(x + 58.0, 520.0), Color(0.55, 0.68, 0.75, 0.45), 3.0)
	draw_rect(Rect2(0.0, 540.0, 1280.0, 180.0), Color(0.12, 0.14, 0.18))
	draw_line(Vector2(0.0, 540.0), Vector2(1280.0, 540.0), Color(0.55, 0.65, 0.72), 4.0)
	draw_rect(Rect2(870.0, 400.0, 300.0, 42.0), Color(0.07, 0.12, 0.17))
	draw_rect(Rect2(870.0, 400.0, 300.0, 42.0), Color(0.015, 0.025, 0.04), false, 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(928.0, 428.0), "OSCORP  •  RECEPTION", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 18, Color(0.62, 0.85, 0.95))
	_draw_peter_person(Vector2(310.0, 540.0), 0.94, false)
	_draw_norman(Vector2(935.0, 540.0), 0.95)


func _draw_office() -> void:
	draw_rect(Rect2(Vector2.ZERO, VIEW_SIZE), Color(0.06, 0.085, 0.14))
	for i in range(12):
		var x := float(i) * 110.0
		var h := 110.0 + float((i * 37) % 180)
		draw_rect(Rect2(x, 400.0 - h, 90.0, h), Color(0.025, 0.045, 0.08))
		for row in range(3):
			draw_rect(Rect2(x + 15.0, 420.0 - h + float(row) * 32.0, 15.0, 19.0), Color(0.68, 0.73, 0.78, 0.24))
	draw_rect(Rect2(0.0, 510.0, 1280.0, 210.0), Color(0.13, 0.12, 0.14))
	draw_rect(Rect2(510.0, 430.0, 610.0, 38.0), Color(0.22, 0.12, 0.075))
	draw_rect(Rect2(510.0, 430.0, 610.0, 38.0), Color(0.025, 0.02, 0.02), false, 3.0)
	draw_rect(Rect2(560.0, 468.0, 20.0, 85.0), Color(0.13, 0.075, 0.04))
	draw_rect(Rect2(1050.0, 468.0, 20.0, 85.0), Color(0.13, 0.075, 0.04))
	_draw_peter_person(Vector2(270.0, 540.0), 0.94, false)
	_draw_norman(Vector2(800.0, 540.0), 0.98)
	if _dialogue_index < 5:
		_draw_harry(Vector2(1045.0, 540.0), 0.96)
	elif _dialogue_index == 5:
		_draw_harry(Vector2(1195.0, 540.0), 0.96)


func _draw_lab(night: bool) -> void:
	var wall := Color(0.055, 0.085, 0.115) if night else Color(0.68, 0.75, 0.79)
	var floor := Color(0.08, 0.1, 0.13) if night else Color(0.34, 0.39, 0.42)
	draw_rect(Rect2(Vector2.ZERO, VIEW_SIZE), wall)
	for x in [80.0, 250.0, 420.0, 590.0, 760.0, 930.0, 1100.0]:
		draw_rect(Rect2(x, 65.0, 5.0, 420.0), Color(0.18, 0.25, 0.3) if night else Color(0.49, 0.57, 0.6))
	for i in range(5):
		var y := 105.0 + float(i) * 75.0
		draw_line(Vector2(0.0, y), Vector2(1280.0, y), Color(0.21, 0.3, 0.36, 0.55), 2.0)
	draw_rect(Rect2(0.0, 570.0, 1280.0, 150.0), floor)
	draw_line(Vector2(0.0, 570.0), Vector2(1280.0, 570.0), Color(0.5, 0.62, 0.68), 4.0)
	for x in [130.0, 370.0, 650.0, 850.0]:
		draw_rect(Rect2(x, 485.0, 110.0, 85.0), Color(0.1, 0.16, 0.2) if night else Color(0.25, 0.33, 0.37))
		draw_rect(Rect2(x + 8.0, 493.0, 94.0, 68.0), Color(0.14, 0.22, 0.25) if night else Color(0.43, 0.52, 0.55))
		draw_line(Vector2(x + 15.0, 510.0), Vector2(x + 95.0, 510.0), Color(0.34, 0.65, 0.69, 0.55), 2.0)
	_draw_reservoir(night, false)


func _draw_reservoir(night: bool, broken: bool) -> void:
	var glass := Color(0.22, 0.72, 0.82, 0.28) if not night else Color(0.18, 0.65, 0.76, 0.34)
	var rim := Color(0.58, 0.84, 0.88) if not night else Color(0.28, 0.75, 0.86)
	draw_rect(Rect2(1010.0, 225.0, 160.0, 330.0), glass)
	draw_rect(Rect2(1010.0, 225.0, 160.0, 330.0), rim, false, 6.0)
	draw_rect(Rect2(1022.0, 237.0, 136.0, 306.0), Color(0.0, 0.0, 0.0, 0.1))
	var pulse := sin(_clock * 2.8) * 10.0
	var liquid_points := PackedVector2Array([
		Vector2(1024.0, 430.0 + pulse),
		Vector2(1045.0, 414.0 - pulse * 0.4),
		Vector2(1062.0, 431.0 + pulse * 0.5),
		Vector2(1088.0, 400.0 - pulse),
		Vector2(1110.0, 421.0 + pulse * 0.3),
		Vector2(1156.0, 410.0 + pulse),
		Vector2(1156.0, 543.0),
		Vector2(1024.0, 543.0)
	])
	draw_polygon(liquid_points, PackedColorArray([Color(0.012, 0.018, 0.028)]))
	draw_line(Vector2(1030.0, 426.0 + pulse), Vector2(1150.0, 410.0 + pulse), Color(0.16, 0.2, 0.24, 0.7), 3.0)
	draw_circle(Vector2(1080.0 + sin(_clock * 1.5) * 22.0, 465.0 + cos(_clock * 2.1) * 28.0), 12.0, Color(0.018, 0.025, 0.035))
	draw_circle(Vector2(1080.0 + sin(_clock * 1.5) * 22.0, 465.0 + cos(_clock * 2.1) * 28.0), 4.0, Color(0.11, 0.16, 0.2))
	draw_rect(Rect2(992.0, 548.0, 196.0, 16.0), Color(0.12, 0.18, 0.22))
	draw_rect(Rect2(992.0, 548.0, 196.0, 16.0), rim, false, 3.0)
	if broken:
		draw_polyline(PackedVector2Array([
			Vector2(1110.0, 228.0), Vector2(1096.0, 275.0), Vector2(1122.0, 305.0),
			Vector2(1090.0, 346.0), Vector2(1120.0, 380.0), Vector2(1104.0, 424.0)
		]), Color(0.85, 0.96, 1.0), 4.0)
		draw_polyline(PackedVector2Array([
			Vector2(1110.0, 305.0), Vector2(1146.0, 325.0), Vector2(1130.0, 354.0)
		]), Color(0.85, 0.96, 1.0), 2.0)


func _draw_evening() -> void:
	draw_rect(Rect2(Vector2.ZERO, VIEW_SIZE), Color(0.11, 0.065, 0.13))
	draw_circle(Vector2(1040.0, 180.0), 70.0, Color(0.97, 0.48, 0.32, 0.7))
	for i in range(12):
		var x := float(i) * 110.0
		var h := 140.0 + float((i * 29) % 190)
		draw_rect(Rect2(x, 565.0 - h, 88.0, h), Color(0.035, 0.045, 0.08))
		for row in range(4):
			draw_rect(Rect2(x + 18.0, 570.0 - h + float(row) * 32.0, 13.0, 16.0), Color(0.95, 0.62, 0.28, 0.36))
	draw_rect(Rect2(0.0, 565.0, 1280.0, 155.0), Color(0.11, 0.12, 0.15))
	draw_line(Vector2(0.0, 565.0), Vector2(1280.0, 565.0), Color(0.48, 0.5, 0.55), 4.0)
	_draw_peter_person(Vector2(250.0 + _stage_timer * 24.0, 565.0), 0.95, false)


func _draw_night_lab() -> void:
	_draw_lab(true)
	for x in [160.0, 480.0, 790.0, 1180.0]:
		draw_circle(Vector2(x, 74.0), 17.0, Color(0.2, 0.72, 0.85, 0.08))
		draw_circle(Vector2(x, 74.0), 5.0, Color(0.25, 0.78, 0.91, 0.85))
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.005, 0.012, 0.028, 0.28))


func _draw_stealth() -> void:
	_draw_night_lab()
	var scanner_x := _scanner_x()
	draw_rect(Rect2(scanner_x - 2.0, 185.0, 4.0, 400.0), Color(1.0, 0.12, 0.08, 0.12))
	draw_line(Vector2(scanner_x, 190.0), Vector2(scanner_x, 580.0), Color(1.0, 0.18, 0.12, 0.9), 3.0)
	draw_circle(Vector2(scanner_x, 188.0), 8.0, Color(1.0, 0.22, 0.16))
	_draw_spider_person(Vector2(_peter_x, 600.0), 1.0, false, _peter_crouched)
	if _tank_near:
		draw_circle(Vector2(1090.0, 380.0), 95.0, Color(0.0, 0.8, 1.0, 0.06))
		draw_arc(Vector2(1090.0, 380.0), 95.0, 0.0, TAU, 50, Color(0.2, 0.8, 0.95, 0.72), 3.0)


func _draw_broken_tank() -> void:
	_draw_reservoir(true, true)
	var progress := clampf(_stage_timer / 3.6, 0.0, 1.0)
	var black := Color(0.01, 0.014, 0.025)
	# Peter accidentally bumps the rolling sample trolley into the glass tank.
	var cart_x := 850.0 + progress * 145.0
	draw_rect(Rect2(cart_x, 500.0, 88.0, 54.0), Color(0.12, 0.16, 0.2))
	draw_rect(Rect2(cart_x, 500.0, 88.0, 54.0), Color(0.02, 0.03, 0.045), false, 3.0)
	draw_rect(Rect2(cart_x + 12.0, 488.0, 65.0, 12.0), Color(0.36, 0.42, 0.47))
	draw_circle(Vector2(cart_x + 17.0, 558.0), 9.0, Color(0.025, 0.03, 0.04))
	draw_circle(Vector2(cart_x + 71.0, 558.0), 9.0, Color(0.025, 0.03, 0.04))
	draw_line(Vector2(cart_x + 88.0, 510.0), Vector2(cart_x + 122.0, 494.0), Color(0.38, 0.45, 0.5), 4.0)
	var tendril_end := Vector2(1010.0 - progress * 230.0, 420.0 + sin(_clock * 7.0) * 22.0)
	draw_line(Vector2(1090.0, 450.0), Vector2(1050.0, 462.0), black, 19.0)
	draw_line(Vector2(1050.0, 462.0), Vector2(1010.0, 447.0), black, 14.0)
	draw_line(Vector2(1010.0, 447.0), tendril_end, black, 9.0)
	draw_circle(tendril_end, 11.0 + progress * 6.0, black)
	draw_circle(Vector2(1072.0, 540.0), 17.0, black)
	draw_circle(Vector2(1015.0, 560.0), 11.0, black)
	draw_circle(Vector2(960.0 - progress * 110.0, 560.0), 8.0, black)
	if _symbiote_attached:
		draw_line(Vector2(824.0, 496.0), Vector2(842.0, 465.0), black, 9.0)
		draw_line(Vector2(842.0, 465.0), Vector2(858.0, 448.0), black, 6.0)


func _draw_act_one() -> void:
	draw_rect(Rect2(Vector2.ZERO, VIEW_SIZE), Color(0.008, 0.012, 0.028))
	for i in range(12):
		var x := float(i) * 112.0
		var h := 110.0 + float((i * 47) % 180)
		draw_rect(Rect2(x, 575.0 - h, 92.0, h), Color(0.025, 0.04, 0.075))
		draw_rect(Rect2(x + 15.0, 580.0 - h, 8.0, h - 12.0), Color(0.08, 0.11, 0.16, 0.5))
	for i in range(5):
		var y := 170.0 + float(i) * 90.0
		draw_line(Vector2(0.0, y), Vector2(1280.0, y), Color(0.1, 0.22, 0.29, 0.12), 1.0)
	var pulse := 0.5 + 0.5 * sin(_clock * 2.5)
	draw_string(ThemeDB.fallback_font, Vector2(330.0, 245.0), "SPIDER-MAN", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 46, Color(0.86, 0.92, 1.0))
	draw_string(ThemeDB.fallback_font, Vector2(330.0, 325.0), "ACT I", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 32, Color(0.95, 0.2, 0.18))
	draw_string(ThemeDB.fallback_font, Vector2(330.0, 405.0), "ЧЁРНЫЙ ПРИЛИВ", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 54, Color(0.92, 0.96, 1.0))
	draw_circle(Vector2(920.0, 337.0), 95.0, Color(0.0, 0.0, 0.0, 0.62 + pulse * 0.2))
	draw_arc(Vector2(920.0, 337.0), 98.0 + pulse * 8.0, 0.0, TAU, 64, Color(0.25, 0.75, 0.9, 0.5), 3.0)
	draw_line(Vector2(835.0, 410.0), Vector2(890.0, 355.0), Color(0.02, 0.025, 0.04), 17.0)
	draw_line(Vector2(890.0, 355.0), Vector2(982.0, 300.0), Color(0.02, 0.025, 0.04), 11.0)


func _draw_norman(position: Vector2, scale: float = 1.0) -> void:
	draw_set_transform(position, 0.0, Vector2(scale, scale))
	var ink := Color(0.015, 0.025, 0.025)
	var green := Color(0.035, 0.18, 0.095)
	var green_light := Color(0.08, 0.29, 0.15)
	var pants := Color(0.025, 0.13, 0.07)
	var skin := Color(0.78, 0.57, 0.43)
	_draw_limb(Vector2(-12.0, -55.0), Vector2(-16.0, -8.0), pants, ink, 15.0)
	_draw_limb(Vector2(12.0, -55.0), Vector2(18.0, -8.0), pants, ink, 15.0)
	draw_rect(Rect2(-27.0, -10.0, 24.0, 8.0), ink, true)
	draw_rect(Rect2(7.0, -10.0, 27.0, 8.0), ink, true)
	draw_polygon(PackedVector2Array([Vector2(-30.0, -137.0), Vector2(30.0, -137.0), Vector2(36.0, -58.0), Vector2(-36.0, -58.0)]), PackedColorArray([green]))
	draw_polyline(PackedVector2Array([Vector2(-30.0, -137.0), Vector2(30.0, -137.0), Vector2(36.0, -58.0), Vector2(-36.0, -58.0), Vector2(-30.0, -137.0)]), ink, 4.0)
	draw_polygon(PackedVector2Array([Vector2(-10.0, -132.0), Vector2(10.0, -132.0), Vector2(13.0, -62.0), Vector2(-13.0, -62.0)]), PackedColorArray([Color(0.86, 0.86, 0.82)]))
	draw_polygon(PackedVector2Array([Vector2(-3.0, -128.0), Vector2(3.0, -128.0), Vector2(7.0, -70.0), Vector2(0.0, -60.0), Vector2(-7.0, -70.0)]), PackedColorArray([Color(0.025, 0.08, 0.045)]))
	_draw_limb(Vector2(-28.0, -128.0), Vector2(-43.0, -74.0), green, ink, 16.0)
	_draw_limb(Vector2(28.0, -128.0), Vector2(43.0, -74.0), green_light, ink, 16.0)
	_draw_limb(Vector2(-43.0, -74.0), Vector2(-34.0, -38.0), green, ink, 12.0)
	_draw_limb(Vector2(43.0, -74.0), Vector2(34.0, -38.0), green_light, ink, 12.0)
	draw_rect(Rect2(-7.0, -158.0, 14.0, 24.0), skin, true)
	_draw_oval(Vector2(0.0, -170.0), 19.0, 23.0, skin, ink, 3.0)
	draw_polygon(PackedVector2Array([Vector2(-19.0, -178.0), Vector2(-15.0, -195.0), Vector2(-5.0, -202.0), Vector2(7.0, -198.0), Vector2(18.0, -184.0), Vector2(12.0, -190.0), Vector2(0.0, -192.0), Vector2(-10.0, -187.0)]), PackedColorArray([Color(0.22, 0.12, 0.07)]))
	draw_polyline(PackedVector2Array([Vector2(-19.0, -178.0), Vector2(-15.0, -195.0), Vector2(-5.0, -202.0), Vector2(7.0, -198.0), Vector2(18.0, -184.0)]), ink, 2.8)
	draw_line(Vector2(-11.0, -171.0), Vector2(-3.0, -172.0), ink, 2.0)
	draw_line(Vector2(3.0, -172.0), Vector2(11.0, -171.0), ink, 2.0)
	draw_circle(Vector2(-7.0, -166.0), 2.0, ink)
	draw_circle(Vector2(7.0, -166.0), 2.0, ink)
	draw_line(Vector2(-7.0, -151.0), Vector2(7.0, -151.0), Color(0.3, 0.12, 0.12), 2.0)
	draw_line(Vector2(-25.0, -132.0), Vector2(-34.0, -95.0), green_light, 3.0)
	draw_line(Vector2(25.0, -132.0), Vector2(34.0, -95.0), Color(0.12, 0.34, 0.18), 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_harry(position: Vector2, scale: float = 1.0) -> void:
	draw_set_transform(position, 0.0, Vector2(scale, scale))
	var ink := Color(0.018, 0.018, 0.035)
	var suit := Color(0.07, 0.075, 0.13)
	var shirt := Color(0.76, 0.79, 0.85)
	var tie := Color(0.48, 0.34, 0.64)
	var skin := Color(0.83, 0.62, 0.49)
	_draw_limb(Vector2(-12.0, -52.0), Vector2(-17.0, -8.0), suit, ink, 14.0)
	_draw_limb(Vector2(12.0, -52.0), Vector2(16.0, -8.0), suit, ink, 14.0)
	draw_rect(Rect2(-28.0, -10.0, 25.0, 8.0), ink, true)
	draw_rect(Rect2(7.0, -10.0, 25.0, 8.0), ink, true)
	draw_polygon(PackedVector2Array([Vector2(-30.0, -137.0), Vector2(30.0, -137.0), Vector2(34.0, -56.0), Vector2(-34.0, -56.0)]), PackedColorArray([suit]))
	draw_polyline(PackedVector2Array([Vector2(-30.0, -137.0), Vector2(30.0, -137.0), Vector2(34.0, -56.0), Vector2(-34.0, -56.0), Vector2(-30.0, -137.0)]), ink, 4.0)
	draw_polygon(PackedVector2Array([Vector2(-10.0, -134.0), Vector2(10.0, -134.0), Vector2(13.0, -60.0), Vector2(-13.0, -60.0)]), PackedColorArray([shirt]))
	draw_polygon(PackedVector2Array([Vector2(-4.0, -130.0), Vector2(4.0, -130.0), Vector2(7.0, -70.0), Vector2(0.0, -61.0), Vector2(-7.0, -70.0)]), PackedColorArray([tie]))
	for y in [-120.0, -104.0, -88.0, -72.0]:
		draw_line(Vector2(-26.0, y), Vector2(-16.0, y + 2.0), Color(0.26, 0.27, 0.38), 1.4)
		draw_line(Vector2(16.0, y + 2.0), Vector2(26.0, y), Color(0.26, 0.27, 0.38), 1.4)
	_draw_limb(Vector2(-28.0, -128.0), Vector2(-42.0, -76.0), suit, ink, 14.0)
	_draw_limb(Vector2(28.0, -128.0), Vector2(42.0, -76.0), suit, ink, 14.0)
	draw_rect(Rect2(-7.0, -158.0, 14.0, 24.0), skin, true)
	_draw_oval(Vector2(0.0, -170.0), 18.0, 22.0, skin, ink, 3.0)
	draw_polygon(PackedVector2Array([Vector2(-17.0, -178.0), Vector2(-13.0, -195.0), Vector2(-2.0, -201.0), Vector2(11.0, -195.0), Vector2(18.0, -180.0), Vector2(10.0, -186.0), Vector2(0.0, -190.0), Vector2(-11.0, -184.0)]), PackedColorArray([Color(0.16, 0.095, 0.055)]))
	draw_line(Vector2(-11.0, -173.0), Vector2(-3.0, -174.0), ink, 2.0)
	draw_line(Vector2(3.0, -174.0), Vector2(11.0, -172.0), ink, 2.0)
	draw_line(Vector2(-7.0, -151.0), Vector2(7.0, -151.0), Color(0.25, 0.12, 0.1), 2.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_peter_person(position: Vector2, scale: float = 1.0, holding_mask: bool = false) -> void:
	draw_set_transform(position, 0.0, Vector2(scale, scale))
	var ink := Color(0.012, 0.018, 0.03)
	var jacket := Color(0.12, 0.16, 0.23)
	var shirt := Color(0.39, 0.43, 0.47)
	var pants := Color(0.09, 0.12, 0.18)
	var skin := Color(0.85, 0.64, 0.51)
	_draw_limb(Vector2(-11.0, -53.0), Vector2(-16.0, -8.0), pants, ink, 14.0)
	_draw_limb(Vector2(11.0, -53.0), Vector2(15.0, -8.0), pants, ink, 14.0)
	draw_rect(Rect2(-27.0, -10.0, 24.0, 8.0), ink, true)
	draw_rect(Rect2(7.0, -10.0, 24.0, 8.0), ink, true)
	draw_polygon(PackedVector2Array([Vector2(-28.0, -135.0), Vector2(28.0, -135.0), Vector2(33.0, -55.0), Vector2(-33.0, -55.0)]), PackedColorArray([jacket]))
	draw_polyline(PackedVector2Array([Vector2(-28.0, -135.0), Vector2(28.0, -135.0), Vector2(33.0, -55.0), Vector2(-33.0, -55.0), Vector2(-28.0, -135.0)]), ink, 4.0)
	draw_polygon(PackedVector2Array([Vector2(-10.0, -128.0), Vector2(10.0, -128.0), Vector2(12.0, -60.0), Vector2(-12.0, -60.0)]), PackedColorArray([shirt]))
	draw_line(Vector2(-20.0, -128.0), Vector2(-12.0, -63.0), Color(0.3, 0.36, 0.44), 2.2)
	_draw_limb(Vector2(-27.0, -126.0), Vector2(-40.0, -74.0), jacket, ink, 14.0)
	_draw_limb(Vector2(27.0, -126.0), Vector2(40.0, -74.0), jacket, ink, 14.0)
	draw_rect(Rect2(-7.0, -157.0, 14.0, 22.0), skin, true)
	_draw_oval(Vector2(0.0, -169.0), 18.0, 22.0, skin, ink, 3.0)
	draw_polygon(PackedVector2Array([Vector2(-18.0, -176.0), Vector2(-14.0, -194.0), Vector2(-3.0, -202.0), Vector2(9.0, -197.0), Vector2(18.0, -183.0), Vector2(12.0, -188.0), Vector2(0.0, -191.0), Vector2(-11.0, -184.0)]), PackedColorArray([Color(0.14, 0.075, 0.04)]))
	draw_line(Vector2(-10.0, -171.0), Vector2(-3.0, -172.0), ink, 2.0)
	draw_line(Vector2(3.0, -172.0), Vector2(10.0, -171.0), ink, 2.0)
	draw_line(Vector2(-5.0, -150.0), Vector2(6.0, -150.0), Color(0.25, 0.12, 0.1), 1.8)
	if holding_mask:
		draw_circle(Vector2(44.0, -85.0), 12.0, Color(0.72, 0.08, 0.1))
		draw_circle(Vector2(44.0, -85.0), 12.0, ink)
		draw_arc(Vector2(44.0, -85.0), 8.0, 0.0, TAU, 20, Color(0.94, 0.96, 1.0), 2.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_spider_person(position: Vector2, scale: float = 1.0, infected: bool = false, crouched: bool = false) -> void:
	var y_scale := 0.68 if crouched else 1.0
	draw_set_transform(position, 0.0, Vector2(scale, scale * y_scale))
	var ink := Color(0.012, 0.018, 0.03)
	var red := Color(0.64, 0.055, 0.085)
	var red_light := Color(0.88, 0.12, 0.14)
	var blue := Color(0.045, 0.12, 0.3)
	var black := Color(0.008, 0.012, 0.02)
	_draw_limb(Vector2(-10.0, -53.0), Vector2(-18.0, -8.0), blue, ink, 14.0)
	_draw_limb(Vector2(10.0, -53.0), Vector2(18.0, -8.0), blue, ink, 14.0)
	draw_rect(Rect2(-28.0, -10.0, 26.0, 8.0), ink, true)
	draw_rect(Rect2(7.0, -10.0, 27.0, 8.0), ink, true)
	draw_polygon(PackedVector2Array([Vector2(-25.0, -132.0), Vector2(25.0, -132.0), Vector2(30.0, -54.0), Vector2(-30.0, -54.0)]), PackedColorArray([red]))
	draw_polyline(PackedVector2Array([Vector2(-25.0, -132.0), Vector2(25.0, -132.0), Vector2(30.0, -54.0), Vector2(-30.0, -54.0), Vector2(-25.0, -132.0)]), ink, 4.0)
	draw_polygon(PackedVector2Array([Vector2(-21.0, -112.0), Vector2(-8.0, -120.0), Vector2(0.0, -70.0), Vector2(-17.0, -58.0)]), PackedColorArray([blue]))
	draw_polygon(PackedVector2Array([Vector2(21.0, -112.0), Vector2(8.0, -120.0), Vector2(0.0, -70.0), Vector2(17.0, -58.0)]), PackedColorArray([blue]))
	_draw_limb(Vector2(-25.0, -124.0), Vector2(-42.0, -76.0), red, ink, 13.0)
	_draw_limb(Vector2(25.0, -124.0), Vector2(42.0, -76.0), red, ink, 13.0)
	_draw_limb(Vector2(-42.0, -76.0), Vector2(-38.0, -42.0), red_light, ink, 10.0)
	_draw_limb(Vector2(42.0, -76.0), Vector2(38.0, -42.0), red_light, ink, 10.0)
	_draw_oval(Vector2(0.0, -151.0), 20.0, 23.0, red, ink, 3.0)
	draw_polygon(PackedVector2Array([Vector2(-17.0, -157.0), Vector2(-5.0, -163.0), Vector2(-8.0, -145.0), Vector2(-16.0, -146.0)]), PackedColorArray([Color(0.95, 0.98, 1.0)]))
	draw_polygon(PackedVector2Array([Vector2(17.0, -157.0), Vector2(5.0, -163.0), Vector2(8.0, -145.0), Vector2(16.0, -146.0)]), PackedColorArray([Color(0.95, 0.98, 1.0)]))
	if infected:
		draw_line(Vector2(-24.0, -127.0), Vector2(-6.0, -100.0), black, 10.0)
		draw_line(Vector2(-6.0, -100.0), Vector2(17.0, -112.0), black, 8.0)
		draw_line(Vector2(17.0, -112.0), Vector2(26.0, -88.0), black, 5.0)
		draw_circle(Vector2(22.0, -132.0), 8.0, black)
		draw_arc(Vector2(0.0, -151.0), 22.0, 0.1, PI * 0.95, 22, black, 4.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_limb(a: Vector2, b: Vector2, col: Color, ink: Color, width: float) -> void:
	draw_line(a, b, ink, width + 4.0)
	draw_line(a, b, col, width)
	draw_line(a + Vector2(0.0, -2.0), b + Vector2(0.0, -2.0), col.lightened(0.2), maxf(1.2, width * 0.16))


func _draw_oval(center: Vector2, radius_x: float, radius_y: float, fill: Color, outline: Color, outline_width: float) -> void:
	var points := PackedVector2Array()
	for i in range(28):
		var angle := float(i) * TAU / 28.0
		points.append(center + Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
	draw_polygon(points, PackedColorArray([fill]))
	points.append(points[0])
	draw_polyline(points, outline, outline_width)
