extends Node
class_name MysterioCampaign

const MysterioActorScene := preload("res://scenes/acts/act_nine/mysterio_actor.tscn")
const MysterioIllusionScene := preload("res://scenes/acts/act_nine/mysterio_illusion.tscn")
const MysterioStudioScene := preload("res://scenes/acts/act_nine/mysterio_studio.tscn")
const ComicPopupScript := preload("res://scripts/comic_popup.gd")
const RUBIK_FONT: Font = preload("res://assets/fonts/Rubik-Bugle.ttf")

enum Mode { IDLE, DIALOGUE, CHALLENGE, COMPLETE }

const EPISODE_TITLES: Array[String] = [
	"ПОСЛЕ БУРИ",
	"ГОРОД В ПАНИКЕ",
	"ЧЕЛОВЕК В ОБЛАКЕ",
	"ЭКСКЛЮЗИВ ДЛЯ BUGLE",
	"ДВА ЗАЩИТНИКА",
	"АПЛОДИСМЕНТЫ",
	"НЕПРАВИЛЬНАЯ ТЕНЬ",
	"НАСТОЯЩЕЕ СПАСЕНИЕ",
	"ВТОРОЙ ПАУК",
	"ЗАПИСЬ БЕЗ АВТОРА",
	"ЗА КАДРОМ",
	"НОВЫЙ ГЕРОЙ BUGLE",
	"НЕВОЗМОЖНАЯ КАТАСТРОФА",
	"ДВЕ КАМЕРЫ",
	"СЛОВО МИСТЕРИО",
	"ЗА КУЛИСАМИ",
	"НЕВЕРНЫЙ СИГНАЛ",
	"ПРЯМОЙ ЭФИР",
	"САМЫЙ БОЛЬШОЙ ВЫХОД",
	"ГОРОД СМОТРИТ"
]

const BUGLE_HEADLINES: Array[String] = [
	"НЬЮ-ЙОРК ПОСЛЕ ФИСКА: ГОРОД НАЧИНАЕТСЯ ЗАНОВО",
	"КАТАСТРОФА В ЦЕНТРЕ? СВИДЕТЕЛИ ВИДЕЛИ НЕ ВСЁ",
	"НЕИЗВЕСТНЫЙ ГЕРОЙ СПАСАЕТ ЛЮДЕЙ В ЦЕНТРЕ",
	"DAILY BUGLE: ЭКСКЛЮЗИВНОЕ ИНТЕРВЬЮ С МИСТЕРИО",
	"ДВА ГЕРОЯ — ОДНА ЦЕЛЬ: СПАСТИ НЬЮ-ЙОРК",
	"ГОРОД АПЛОДИРУЕТ НОВОМУ ЗАЩИТНИКУ",
	"ЗАПИСИ С КАМЕР НЕ СХОДЯТСЯ",
	"МИСТЕРИО ПОМОГАЕТ СПАСАТЬ ЛЮДЕЙ",
	"КТО-ТО ВЫДАЁТ СЕБЯ ЗА ЧЕЛОВЕКА-ПАУКА",
	"В BUGLE ПОСТУПИЛО ВИДЕО С НЕИЗВЕСТНОГО ИСТОЧНИКА",
	"ЗА КАДРОМ: ТЕХНОЛОГИИ НОВОГО ПОКОЛЕНИЯ",
	"МИСТЕРИО: ГЕРОЙ, КОТОРОГО ЖДАЛ ГОРОД",
	"ОБРУШЕНИЕ НА ПЛОЩАДИ: СПАСАТЕЛИ РАБОТАЛИ ВМЕСТЕ",
	"ДВЕ КАМЕРЫ — ДВА ЧЕЛОВЕКА-ПАУКА?",
	"МИСТЕРИО ПРИЗВАЛ НЕ СПЕШИТЬ С ОБВИНЕНИЯМИ",
	"СТАРЫЙ ТЕАТР СНОВА ОТКРЫЛ СВОИ СЕКРЕТЫ",
	"СИГНАЛ ТРЕВОГИ ОКАЗАЛСЯ НЕ ТАКИМ ПРОСТЫМ",
	"ПРЯМОЙ ЭФИР: МИСТЕРИО ОТВЕЧАЕТ НА ВОПРОСЫ",
	"СОВМЕСТНАЯ ОПЕРАЦИЯ СПАСЛА ЦЕЛЫЙ КВАРТАЛ",
	"МИСТЕРИО — НОВЫЙ СИМВОЛ НАДЕЖДЫ НЬЮ-ЙОРКА"
]

const BUGLE_TICKERS: Array[String] = [
	"ПОСЛЕ РУШЕНИЯ ИМПЕРИИ ФИСКА ГОРОД ВОЗВРАЩАЕТСЯ К ЖИЗНИ",
	"ПОЛИЦИЯ ПРОВЕРЯЕТ СООБЩЕНИЯ. ПИТЕР ПАРКЕР СЛЕДИТ ЗА КАДРАМИ",
	"НЕЗНАКОМЕЦ В БРОНЗЕ И ЗЕЛЁНОМ ПРИШЁЛ НА ПОМОЩЬ",
	"ДЖ. ДЖОНА ДЖЕЙМСОН БЕРЁТ ИНТЕРВЬЮ У НОВОГО ГЕРОЯ",
	"ЧЕЛОВЕК-ПАУК И МИСТЕРИО РАБОТАЮТ ВМЕСТЕ",
	"ЖИТЕЛИ НЬЮ-ЙОРКА БЛАГОДАРЯТ СПАСАТЕЛЕЙ",
	"ГАРРИ ОСБОРН ПРОВЕРЯЕТ НЕСОВПАДАЮЩИЕ ТЕНИ",
	"ЭТО БЫЛА НАСТОЯЩАЯ АВАРИЯ. ЛЮДИ ПОЛУЧИЛИ ПОМОЩЬ",
	"ЛИЧНОСТЬ ЧЕЛОВЕКА НА ВИДЕО ПОКА НЕ ПОДТВЕРЖДЕНА",
	"РЕДАКЦИЯ ТРЕБУЕТ ОРИГИНАЛ, А НЕ ТОЛЬКО КОПИЮ",
	"ПРОЕКТОРЫ, ДРОНЫ И СИСТЕМЫ ОБЪЁМНОГО СВЕТА",
	"ДЖЕЙМСОН НАЗЫВАЕТ МИСТЕРИО ГЕРОЕМ НЬЮ-ЙОРКА",
	"ЧАСТЬ ЭФФЕКТОВ БЫЛА ЛОЖНОЙ, ОБЛОМКИ — НАСТОЯЩИМИ",
	"ДВЕ РАЗНЫЕ КАМЕРЫ ЗАФИКСИРОВАЛИ ОДНО И ТО ЖЕ ЛИЦО",
	"МИСТЕРИО НЕ ХОЧЕТ, ЧТОБЫ ПАУКА СУДИЛИ ПО ОДНОМУ ВИДЕО",
	"НАБЛЮДЕНИЕ ЗА ЗАКРЫТОЙ СЦЕНОЙ ПРОДОЛЖАЕТСЯ",
	"ПАУЧЬЕ ЧУТЬЁ ПОМОГЛО НАЙТИ РЕАЛЬНЫЙ ИСТОЧНИК СИГНАЛА",
	"ПРЯМАЯ ТРАНСЛЯЦИЯ DAILY BUGLE",
	"СПАСАТЕЛЬНАЯ ОПЕРАЦИЯ ПРОШЛА ПРИ УЧАСТИИ ДВУХ ГЕРОЕВ",
	"МИСТЕРИО: «ГОРОД СИЛЬНЕЕ, КОГДА МЫ ПОМОГАЕМ ДРУГ ДРУГУ»"
]

const STUDIO_ORIGIN := 10000.0
const CITY_RETURN_DELAY := 0.35

var main: Node
var player: CharacterBody2D
var mode: Mode = Mode.IDLE
var _active := false
var _developer_preview_mode := false
var _developer_suspended := false
var _episode_index := 0
var _line_index := 0
var _lines: Array[Dictionary] = []
var _typewriter_progress := 0.0
var _typewriter_last_tick := 0
var _dialogue_active := false
var _pending_result_dialogue := false
var _auto_start_timer := 0.0
var _return_player_position := Vector2(720.0, 580.0)
var _return_camera_position := Vector2.ZERO
var _return_camera_zoom := Vector2.ONE
var _return_camera_limits := Vector4i(0, 0, 7200, 900)
var _return_street_art_visible := true
var _return_city_events_enabled := true
var _studio: Node2D
var _studio_active := false
var _mysterio_actor: Node2D
var _illusion_props: Array[Node2D] = []
var _challenge_specs: Array[Dictionary] = []
var _challenge_resolved := 0
var _challenge_last_sense := -1.0
var _dialogue_panel: PanelContainer
var _episode_label: Label
var _speaker_label: Label
var _body_label: Label
var _prompt_label: Label
var _objective_label: Label


func _ready() -> void:
	main = get_parent()
	set_process(true)


func get_episode_count() -> int:
	return EPISODE_TITLES.size()


func get_episode_title(index: int) -> String:
	if index < 0 or index >= EPISODE_TITLES.size():
		return ""
	return EPISODE_TITLES[index]


func is_active() -> bool:
	return _active


func get_episode_index() -> int:
	return _episode_index


func get_mode_name() -> String:
	return Mode.keys()[mode]


func get_challenge_probe() -> Dictionary:
	var kinds: Array[String] = []
	for prop in _illusion_props:
		if not is_instance_valid(prop):
			continue
		var reality_value := int(prop.get("reality"))
		kinds.append(MysterioIllusion.Reality.keys()[reality_value])
	var stage_probe: Dictionary = _studio.call("get_stage_probe") if is_instance_valid(_studio) and _studio.has_method("get_stage_probe") else {}
	var beam_probe: Dictionary = stage_probe.get("beam_probe", {})
	var has_physical_target := bool(stage_probe.get("has_physical_beam", false)) and not bool(beam_probe.get("webbed", false))
	return {
		"episode": _episode_index,
		"mode": get_mode_name(),
		"remaining": maxi(0, _challenge_specs.size() - _challenge_resolved),
		"resolved": _challenge_resolved,
		"illusion_targets": _illusion_props.size(),
		"physical_stage_target": has_physical_target,
		"illusions": kinds,
		"studio_active": _studio_active
	}


func _process(delta: float) -> void:
	if not _active:
		_try_automatic_start(delta)
		return
	if _developer_suspended:
		return
	if not is_instance_valid(player):
		player = main.get("player") as CharacterBody2D
	if is_instance_valid(player):
		var camera := main.get_node_or_null("Camera2D") as Camera2D
		if is_instance_valid(camera):
			var target := player.global_position + Vector2(0.0, -112.0)
			camera.global_position = camera.global_position.lerp(target, clampf(delta * 5.2, 0.0, 1.0))
	if mode == Mode.DIALOGUE:
		_update_dialogue(delta)
		if Input.is_action_just_pressed("confirm"):
			if is_instance_valid(_body_label) and _body_label.visible_characters < _body_label.get_total_character_count():
				_body_label.visible_characters = -1
			else:
				_advance_dialogue()
	elif mode == Mode.CHALLENGE:
		_process_challenge()


func _try_automatic_start(delta: float) -> void:
	if not is_instance_valid(main) or not bool(main.get("_game_started")):
		_auto_start_timer = 0.0
		return
	if bool(main.get("_act_eight_active")):
		_auto_start_timer = 0.0
		return
	if bool(main.get("_debug_story_preview")) or bool(main.get("_debug_boss_preview")):
		_auto_start_timer = 0.0
		return
	if not bool(GameProgress.profile.get("fisk_end_completed", false)):
		return
	if bool(GameProgress.profile.get("mysterio_act_nine_completed", false)):
		return
	var saved_snapshot: Dictionary = GameProgress.active_snapshot
	if bool(saved_snapshot.get("mysterio_act_nine_active", false)):
		start_campaign(-1, true, false)
		return
	_auto_start_timer += delta
	if _auto_start_timer >= 2.5:
		_auto_start_timer = 0.0
		start_campaign()


func start_campaign(resume_episode: int = -1, allow_completed: bool = false, force_fresh: bool = false) -> bool:
	if _active or not is_instance_valid(main) or not bool(main.get("_game_started")):
		return false
	if bool(GameProgress.profile.get("mysterio_act_nine_completed", false)) and not allow_completed:
		return false
	var saved_snapshot: Dictionary = {} if force_fresh else GameProgress.active_snapshot.duplicate(true)
	var is_resume := bool(saved_snapshot.get("mysterio_act_nine_active", false))
	player = main.get("player") as CharacterBody2D
	if not is_instance_valid(player):
		return false
	if is_resume:
		_return_city_events_enabled = bool(saved_snapshot.get("mysterio_act_nine_city_events_enabled", true))
		_return_player_position = Vector2(
			float(saved_snapshot.get("mysterio_act_nine_return_x", player.global_position.x)),
			float(saved_snapshot.get("mysterio_act_nine_return_y", player.global_position.y))
		)
		_return_camera_position = Vector2(
			float(saved_snapshot.get("mysterio_act_nine_camera_x", player.global_position.x)),
			float(saved_snapshot.get("mysterio_act_nine_camera_y", player.global_position.y - 110.0))
		)
		_return_camera_zoom = Vector2(
			float(saved_snapshot.get("mysterio_act_nine_camera_zoom_x", 1.0)),
			float(saved_snapshot.get("mysterio_act_nine_camera_zoom_y", 1.0))
		)
		var saved_limits: Array = saved_snapshot.get("mysterio_act_nine_camera_limits", [])
		if saved_limits.size() == 4:
			_return_camera_limits = Vector4i(int(saved_limits[0]), int(saved_limits[1]), int(saved_limits[2]), int(saved_limits[3]))
		_return_street_art_visible = bool(saved_snapshot.get("mysterio_act_nine_street_art_visible", true))
	else:
		_return_player_position = player.global_position
		var camera := main.get_node_or_null("Camera2D") as Camera2D
		if is_instance_valid(camera):
			_return_camera_position = camera.global_position
			_return_camera_zoom = camera.zoom
			_return_camera_limits = Vector4i(camera.limit_left, camera.limit_top, camera.limit_right, camera.limit_bottom)
		var street_art := main.get("street_art") as CanvasItem
		_return_street_art_visible = street_art.visible if is_instance_valid(street_art) else true
		_return_city_events_enabled = true
		var city_events: Node = main.get("_city_events")
		if is_instance_valid(city_events):
			_return_city_events_enabled = bool(city_events.get("_enabled"))
	_ensure_spider_man()
	player = main.get("player") as CharacterBody2D
	if not is_instance_valid(player):
		return false
	_active = true
	mode = Mode.DIALOGUE
	main.set("_act_nine_active", true)
	_auto_start_timer = 0.0
	_create_hud()
	var city_events: Node = main.get("_city_events")
	if is_instance_valid(city_events) and city_events.has_method("set_enabled"):
		city_events.call("set_enabled", false)
	SoundFX.set_music_theme("heroic_city")
	var episode := resume_episode
	if is_resume and episode < 0:
		episode = int(saved_snapshot.get("mysterio_act_nine_episode", 0))
	if episode < 0:
		episode = 0
	if is_resume and bool(saved_snapshot.get("mysterio_act_nine_studio_active", false)):
		_enter_studio(true, player.global_position)
	_begin_episode(clampi(episode, 0, EPISODE_TITLES.size() - 1))
	return true


func debug_jump_to_episode(episode_index: int) -> bool:
	if episode_index < 0 or episode_index >= EPISODE_TITLES.size():
		return false
	_developer_preview_mode = true
	if _active:
		_clear_episode_nodes()
		_restore_studio()
		_remove_hud()
		_active = false
		mode = Mode.IDLE
		_developer_suspended = false
		main.set("_act_nine_active", false)
	if not start_campaign(-1, true, true):
		_developer_preview_mode = false
		return false
	_begin_episode(episode_index)
	return _active and _episode_index == episode_index


func suspend_for_developer_preview() -> Dictionary:
	if not _active or _developer_suspended:
		return {}
	var state: Dictionary = {
		"active": true,
		"process": is_processing(),
		"dialogue_visible": _dialogue_panel.visible if is_instance_valid(_dialogue_panel) else false,
		"objective_visible": _objective_label.visible if is_instance_valid(_objective_label) else false,
		"actor_visible": _mysterio_actor.visible if is_instance_valid(_mysterio_actor) else false,
		"props": []
	}
	if is_instance_valid(player):
		state["player"] = {"node": player, "visible": player.visible, "process": player.is_processing(), "physics": player.is_physics_processing(), "input": player.is_processing_input(), "velocity": player.velocity}
	for node in [_mysterio_actor]:
		if is_instance_valid(node):
			state["props"].append({"node": node, "process": node.is_processing(), "visible": node.visible})
			node.set_process(false)
	for prop in _illusion_props:
		if is_instance_valid(prop):
			state["props"].append({"node": prop, "process": prop.is_processing(), "visible": prop.visible})
			prop.set_process(false)
	if is_instance_valid(_dialogue_panel):
		_dialogue_panel.visible = false
	if is_instance_valid(_objective_label):
		_objective_label.visible = false
	set_process(false)
	_developer_suspended = true
	return state


func resume_after_developer_preview(state: Dictionary) -> void:
	if not bool(state.get("active", false)):
		return
	for entry in state.get("props", []):
		var node_value: Variant = entry.get("node")
		if not is_instance_valid(node_value) or not node_value is Node:
			continue
		var node := node_value as Node
		node.set_process(bool(entry.get("process", true)))
		if node is CanvasItem:
			(node as CanvasItem).visible = bool(entry.get("visible", true))
	var player_state: Dictionary = state.get("player", {})
	var player_value: Variant = player_state.get("node")
	if is_instance_valid(player_value) and player_value is CharacterBody2D:
		var saved_player := player_value as CharacterBody2D
		saved_player.visible = bool(player_state.get("visible", true))
		saved_player.set_process(bool(player_state.get("process", true)))
		saved_player.set_physics_process(bool(player_state.get("physics", true)))
		saved_player.set_process_input(bool(player_state.get("input", true)))
		saved_player.velocity = player_state.get("velocity", Vector2.ZERO)
	if is_instance_valid(_dialogue_panel):
		_dialogue_panel.visible = bool(state.get("dialogue_visible", false))
	if is_instance_valid(_objective_label):
		_objective_label.visible = bool(state.get("objective_visible", false))
	set_process(bool(state.get("process", true)))
	_developer_suspended = false


func exit_debug_preview_to_city() -> bool:
	if not _developer_preview_mode:
		return false
	_exit_to_city(false)
	_developer_preview_mode = false
	_developer_suspended = false
	return true


func cancel_for_developer_jump() -> void:
	if _active:
		_exit_to_city(false)
	_developer_preview_mode = false
	_developer_suspended = false
	_auto_start_timer = 0.0


func _ensure_spider_man() -> void:
	var current_hero := str(main.get("current_hero_id"))
	player = main.get("player") as CharacterBody2D
	if current_hero == "spider_man" and is_instance_valid(player):
		return
	var position := player.global_position if is_instance_valid(player) else _return_player_position
	var hp_ratio := 1.0
	var hype := 0
	var focus := 0
	var focus_boost := 0.0
	if is_instance_valid(player):
		var maximum_hp := maxi(1, int(player.get("max_hp")))
		hp_ratio = clampf(float(player.get("hp")) / float(maximum_hp), 0.25, 1.0)
		hype = int(player.get("hype"))
		focus = int(player.get("focus"))
		focus_boost = float(player.get("focus_boost_timer"))
	main.call("_spawn_hero", "spider_man", position, hp_ratio, hype, focus, focus_boost)
	player = main.get("player") as CharacterBody2D
	var city_events: Node = main.get("_city_events")
	if is_instance_valid(city_events):
		city_events.set("player", player)
	for enemy in main.get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and not bool(enemy.get("is_dead")):
			enemy.set("target_player", player)


func _create_hud() -> void:
	var hud := main.get_node_or_null("HUD") as CanvasLayer
	if not is_instance_valid(hud):
		return
	_remove_hud()
	_dialogue_panel = PanelContainer.new()
	_dialogue_panel.name = "MysterioActNineDialogue"
	_dialogue_panel.anchor_left = 0.0
	_dialogue_panel.anchor_right = 1.0
	_dialogue_panel.anchor_top = 1.0
	_dialogue_panel.anchor_bottom = 1.0
	_dialogue_panel.offset_left = 28.0
	_dialogue_panel.offset_right = -28.0
	_dialogue_panel.offset_top = -172.0
	_dialogue_panel.offset_bottom = -14.0
	_dialogue_panel.z_index = 145
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.018, 0.028, 0.065, 0.97)
	style.border_color = Color(0.22, 0.78, 0.94, 0.96)
	style.set_border_width_all(2)
	style.set_corner_radius_all(3)
	style.content_margin_left = 24.0
	style.content_margin_right = 24.0
	style.content_margin_top = 13.0
	style.content_margin_bottom = 12.0
	_dialogue_panel.add_theme_stylebox_override("panel", style)
	hud.add_child(_dialogue_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	_dialogue_panel.add_child(column)
	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(0.0, 4.0)
	rule.color = Color(0.18, 0.72, 0.91, 1.0)
	column.add_child(rule)
	_episode_label = Label.new()
	_episode_label.add_theme_font_override("font", RUBIK_FONT)
	_episode_label.add_theme_font_size_override("font_size", 14)
	_episode_label.add_theme_color_override("font_color", Color(0.47, 0.85, 0.96))
	column.add_child(_episode_label)
	_speaker_label = Label.new()
	_speaker_label.add_theme_font_override("font", RUBIK_FONT)
	_speaker_label.add_theme_font_size_override("font_size", 18)
	_speaker_label.add_theme_color_override("font_color", Color(1.0, 0.78, 0.35))
	_speaker_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_speaker_label.add_theme_constant_override("outline_size", 4)
	column.add_child(_speaker_label)
	_body_label = Label.new()
	_body_label.add_theme_font_override("font", RUBIK_FONT)
	_body_label.add_theme_font_size_override("font_size", 20)
	_body_label.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0))
	_body_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_body_label.add_theme_constant_override("outline_size", 2)
	_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_label.custom_minimum_size = Vector2(0.0, 76.0)
	column.add_child(_body_label)
	_prompt_label = Label.new()
	_prompt_label.add_theme_font_override("font", RUBIK_FONT)
	_prompt_label.add_theme_font_size_override("font_size", 12)
	_prompt_label.add_theme_color_override("font_color", Color(0.69, 0.79, 0.88))
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	column.add_child(_prompt_label)
	_objective_label = Label.new()
	_objective_label.name = "MysterioActNineObjective"
	_objective_label.anchor_left = 0.5
	_objective_label.anchor_right = 0.5
	_objective_label.anchor_top = 0.12
	_objective_label.anchor_bottom = 0.12
	_objective_label.offset_left = -480.0
	_objective_label.offset_right = 480.0
	_objective_label.offset_top = 0.0
	_objective_label.offset_bottom = 58.0
	_objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_objective_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_objective_label.add_theme_font_override("font", RUBIK_FONT)
	_objective_label.add_theme_font_size_override("font_size", 18)
	_objective_label.add_theme_color_override("font_color", Color(0.95, 0.89, 0.68))
	_objective_label.add_theme_color_override("font_outline_color", Color(0.01, 0.015, 0.035))
	_objective_label.add_theme_constant_override("outline_size", 5)
	_objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud.add_child(_objective_label)
	_objective_label.visible = false


func _remove_hud() -> void:
	for node in [_dialogue_panel, _objective_label]:
		if is_instance_valid(node):
			node.queue_free()
	_dialogue_panel = null
	_episode_label = null
	_speaker_label = null
	_body_label = null
	_prompt_label = null
	_objective_label = null


func _begin_episode(index: int) -> void:
	_episode_index = clampi(index, 0, EPISODE_TITLES.size() - 1)
	_line_index = 0
	_typewriter_progress = 0.0
	_typewriter_last_tick = 0
	_dialogue_active = true
	_pending_result_dialogue = false
	_challenge_resolved = 0
	_challenge_last_sense = -1.0
	_challenge_specs = _challenge_specs_for_episode(_episode_index)
	_clear_episode_nodes()
	# Act IX now runs every chapter on a dedicated visible stage. Dialogue is
	# layered over a real set with actors, crowds and physical props instead of
	# being the only representation of the story.
	_enter_studio()
	_spawn_mysterio_for_episode()
	if is_instance_valid(_studio) and _studio.has_method("configure_episode"):
		_studio.call("configure_episode", _episode_index, player, _mysterio_actor)
	_lines = _episode_lines(_episode_index)
	mode = Mode.DIALOGUE
	_freeze_player()
	if is_instance_valid(_dialogue_panel):
		_dialogue_panel.visible = true
	if is_instance_valid(_objective_label):
		_objective_label.visible = false
	if is_instance_valid(_episode_label):
		_episode_label.text = "АКТ IX  •  ЭПИЗОД %02d / 20  •  %s" % [_episode_index + 1, EPISODE_TITLES[_episode_index]]
	_show_dialogue_line()
	_set_bugle_broadcast(_episode_index)
	_save_checkpoint()


func _show_dialogue_line() -> void:
	if not is_instance_valid(_body_label) or _line_index < 0 or _line_index >= _lines.size():
		return
	var line: Dictionary = _lines[_line_index]
	_speaker_label.text = str(line.get("speaker", "ЧЕЛОВЕК-ПАУК"))
	_body_label.text = str(line.get("text", ""))
	_body_label.visible_characters = 0
	_typewriter_progress = 0.0
	_typewriter_last_tick = 0
	_prompt_label.text = "ENTER — ПРОДОЛЖИТЬ"


func _update_dialogue(delta: float) -> void:
	if not is_instance_valid(_body_label):
		return
	var total := _body_label.get_total_character_count()
	if total <= 0 or _body_label.visible_characters >= total:
		return
	_typewriter_progress = minf(float(total), _typewriter_progress + delta * 44.0)
	var target := int(_typewriter_progress)
	if target > maxi(0, _body_label.visible_characters):
		_body_label.visible_characters = target
		if target >= _typewriter_last_tick + 3:
			SoundFX.play_story_sfx("dialogue_tick", 0.04, -24.0)
			_typewriter_last_tick = target


func _advance_dialogue() -> void:
	if not _dialogue_active:
		return
	_line_index += 1
	if _line_index < _lines.size():
		_show_dialogue_line()
		return
	_dialogue_active = false
	if is_instance_valid(_dialogue_panel):
		_dialogue_panel.visible = false
	if _pending_result_dialogue:
		_pending_result_dialogue = false
		_continue_campaign()
		return
	if not _challenge_specs.is_empty():
		_begin_challenge()
		return
	_continue_campaign()


func _continue_campaign() -> void:
	if _episode_index >= EPISODE_TITLES.size() - 1:
		_complete_campaign()
	else:
		_begin_episode(_episode_index + 1)


func _challenge_specs_for_episode(index: int) -> Array[Dictionary]:
	match index:
		1:
			return [
				{"reality": MysterioIllusion.Reality.PURE_ILLUSION, "label": "КОЛЛАПС НА ЭКРАНЕ"},
				{"reality": MysterioIllusion.Reality.MIXED_REALITY, "label": "ОБЛОМКИ У ФАСАДА"}
			]
		2:
			return [
				{"reality": MysterioIllusion.Reality.MIXED_REALITY, "label": "КРЕПЛЕНИЕ НАД ТРОТУАРОМ"}
			]
		3:
			return [
				{"reality": MysterioIllusion.Reality.REAL_TECH, "label": "КАМЕРА ТРАНСЛЯЦИИ", "contact_danger": false},
				{"reality": MysterioIllusion.Reality.PURE_ILLUSION, "label": "ЛОЖНАЯ ЗАПИСЬ"}
			]
		4:
			return [
				{"reality": MysterioIllusion.Reality.REAL_TECH, "label": "ДРОН-МАРШРУТИЗАТОР"},
				{"reality": MysterioIllusion.Reality.PURE_ILLUSION, "label": "ПРОЕКЦИЯ ЛОЖНОГО ВЫХОДА"}
			]
		6:
			return [
				{"reality": MysterioIllusion.Reality.PURE_ILLUSION, "label": "НЕПРАВИЛЬНАЯ ТЕНЬ"},
				{"reality": MysterioIllusion.Reality.REAL_TECH, "label": "ИСТОЧНИК СВЕТА", "contact_danger": false}
			]
		7:
			return [
				{"reality": MysterioIllusion.Reality.MIXED_REALITY, "label": "ОБРУШЕННАЯ БАЛКА"},
				{"reality": MysterioIllusion.Reality.REAL_TECH, "label": "АВАРИЙНЫЙ ПРИВОД"}
			]
		8:
			return [
				{"reality": MysterioIllusion.Reality.PURE_ILLUSION, "label": "КОПИЯ ПАУКА"},
				{"reality": MysterioIllusion.Reality.MIXED_REALITY, "label": "ПОДМЕНЁННАЯ КАМЕРА", "contact_danger": false}
			]
		9:
			return [
				{"reality": MysterioIllusion.Reality.PURE_ILLUSION, "label": "ПОДДЕЛЬНЫЙ СЛЕД"},
				{"reality": MysterioIllusion.Reality.REAL_TECH, "label": "ЛОКАЛЬНЫЙ РЕГИСТРАТОР", "contact_danger": false}
			]
		10:
			return [
				{"reality": MysterioIllusion.Reality.REAL_TECH, "label": "ПРОЕКТОР НА КРОНШТЕЙНЕ", "contact_danger": false},
				{"reality": MysterioIllusion.Reality.REAL_TECH, "label": "СЕРВИСНЫЙ ДРОН"}
			]
		11:
			return [
				{"reality": MysterioIllusion.Reality.PURE_ILLUSION, "label": "ЗАПИСЬ НА ЭКРАНЕ"},
				{"reality": MysterioIllusion.Reality.REAL_TECH, "label": "НОСИТЕЛЬ ДАННЫХ", "contact_danger": false}
			]
		12:
			return [
				{"reality": MysterioIllusion.Reality.PURE_ILLUSION, "label": "ФАЛЬШИВОЕ ПЛАМЯ"},
				{"reality": MysterioIllusion.Reality.MIXED_REALITY, "label": "РЕАЛЬНЫЕ ОБЛОМКИ"},
				{"reality": MysterioIllusion.Reality.REAL_TECH, "label": "ПРИВОД ПОДЪЁМНИКА"}
			]
		13:
			return [
				{"reality": MysterioIllusion.Reality.PURE_ILLUSION, "label": "ПОВТОР КАДРА"},
				{"reality": MysterioIllusion.Reality.REAL_TECH, "label": "ЛОКАЛЬНЫЙ РЕГИСТРАТОР", "contact_danger": false}
			]
		14:
			return [
				{"reality": MysterioIllusion.Reality.PURE_ILLUSION, "label": "ЛОЖНОЕ ОТРАЖЕНИЕ"},
				{"reality": MysterioIllusion.Reality.MIXED_REALITY, "label": "КРОНШТЕЙН КАМЕРЫ", "contact_danger": false}
			]
		15:
			return [
				{"reality": MysterioIllusion.Reality.PURE_ILLUSION, "label": "ПРОЕКЦИЯ ГОРОДА"},
				{"reality": MysterioIllusion.Reality.REAL_TECH, "label": "ОПТИЧЕСКИЙ МОДУЛЬ", "contact_danger": false}
			]
		16:
			return [
				{"reality": MysterioIllusion.Reality.PURE_ILLUSION, "label": "ПРОЕКЦИЯ ЛОЖНОГО КОРИДОРА"},
				{"reality": MysterioIllusion.Reality.MIXED_REALITY, "label": "СКРЫТЫЙ ПОДЪЁМНЫЙ ПРИВОД"},
				{"reality": MysterioIllusion.Reality.REAL_TECH, "label": "СЕРВИСНЫЙ ДРОН"}
			]
		17:
			return [
				{"reality": MysterioIllusion.Reality.PURE_ILLUSION, "label": "ПРОЕКЦИЯ УЧЕБНОГО ПОЖАРА"},
				{"reality": MysterioIllusion.Reality.REAL_TECH, "label": "ПОВОРОТНЫЙ СВЕТОВОЙ МАЯК", "contact_danger": false}
			]
		18:
			return [
				{"reality": MysterioIllusion.Reality.MIXED_REALITY, "label": "ПАДАЮЩАЯ КОНСТРУКЦИЯ"},
				{"reality": MysterioIllusion.Reality.REAL_TECH, "label": "СТАБИЛИЗАТОР ЛЕБЁДКИ"}
			]
	return []


func _begin_challenge() -> void:
	mode = Mode.CHALLENGE
	_dialogue_active = false
	_challenge_resolved = 0
	_activate_player()
	if is_instance_valid(_studio) and _studio.has_method("begin_action"):
		_studio.call("begin_action", _episode_index)
	if is_instance_valid(_objective_label):
		_objective_label.visible = true
	for index in range(_challenge_specs.size()):
		var spec: Dictionary = _challenge_specs[index]
		if _is_backed_by_physical_stage_piece(spec):
			# The real rigid-body beam/rig is already the playable objective.
			# Do not spawn a second floating illusion marker for the same hazard.
			continue
		var prop := MysterioIllusionScene.instantiate() as Node2D
		prop.name = "MysterioPerceptionTest_%02d" % (index + 1)
		prop.call(
			"configure",
			int(spec.get("reality", 0)),
			str(spec.get("label", "ОБЪЕКТ")),
			bool(spec.get("contact_danger", true))
		)
		var label := str(spec.get("label", "ОБЪЕКТ"))
		var offset := Vector2(230.0 + float(index) * 185.0, -10.0 if index % 2 == 0 else -2.0)
		var target_position := player.global_position + offset
		if is_instance_valid(_studio) and _studio.has_method("get_illusion_target_position"):
			target_position = _studio.call("get_illusion_target_position", _episode_index, label, index)
		prop.global_position = target_position
		main.add_child(prop)
		_illusion_props.append(prop)
	_update_challenge_objective()


func _is_backed_by_physical_stage_piece(spec: Dictionary) -> bool:
	if not is_instance_valid(_studio) or not _studio.has_method("get_stage_probe"):
		return false
	var stage_probe: Dictionary = _studio.call("get_stage_probe")
	if not bool(stage_probe.get("has_physical_beam", false)):
		return false
	var label := str(spec.get("label", ""))
	return label in [
		"КРЕПЛЕНИЕ НАД ТРОТУАРОМ",
		"ОБРУШЕННАЯ БАЛКА",
		"РЕАЛЬНЫЕ ОБЛОМКИ",
		"СКРЫТЫЙ ПОДЪЁМНЫЙ ПРИВОД",
		"ПАДАЮЩАЯ КОНСТРУКЦИЯ"
	]


func _process_challenge() -> void:
	if not is_instance_valid(player):
		return
	var inspect_pressed := Input.is_action_just_pressed("investigate") or Input.is_action_just_pressed("web_shot")
	if inspect_pressed and is_instance_valid(_studio) and _studio.has_method("try_web_physical_piece"):
		if bool(_studio.call("try_web_physical_piece", player)):
			_challenge_resolved += 1
			SoundFX.play_story_sfx("web_snap", 0.04, -14.0)
			_update_challenge_objective()
			if _challenge_resolved >= _challenge_specs.size():
				_finish_challenge()
			return
	var nearest: Node2D = null
	var nearest_distance := 145.0
	for prop in _illusion_props:
		if not is_instance_valid(prop) or bool(prop.get("resolved")):
			continue
		var distance := player.global_position.distance_to(prop.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = prop
	if is_instance_valid(nearest):
		var sense := float(nearest.call("get_spider_sense_strength"))
		if not is_equal_approx(sense, _challenge_last_sense):
			_challenge_last_sense = sense
		if is_instance_valid(_objective_label):
			var target_label := str(nearest.get("label_text"))
			_objective_label.text = _sense_hint(sense) + "  •  " + target_label + "  •  ПОДОЙДИ БЛИЖЕ И НАЖМИ G ИЛИ K"
		if Input.is_action_just_pressed("investigate") or Input.is_action_just_pressed("web_shot"):
			var was_real := bool(nearest.call("probe_with_web"))
			_challenge_resolved += 1
			if was_real:
				SoundFX.play_story_sfx("web_snap", 0.04, -14.0)
			else:
				SoundFX.play_story_sfx("comic_impact", 0.04, -18.0)
			if is_instance_valid(_mysterio_actor):
				_mysterio_actor.call("set_performance", "gesture")
			_update_challenge_objective()
	else:
		if is_instance_valid(_objective_label):
			var stage_probe: Dictionary = _studio.call("get_stage_probe") if is_instance_valid(_studio) and _studio.has_method("get_stage_probe") else {}
			var beam_probe: Dictionary = stage_probe.get("beam_probe", {})
			if bool(stage_probe.get("has_physical_beam", false)) and not bool(beam_probe.get("webbed", false)):
				var beam_position: Vector2 = stage_probe.get("beam_global_position", Vector2.ZERO)
				var beam_distance := player.global_position.distance_to(beam_position)
				if beam_distance > 178.0:
					_objective_label.text = "НАЙДИ НАСТОЯЩИЙ МЕХАНИЗМ / БАЛКУ В КАДРЕ И ПОДОЙДИ БЛИЖЕ"
				else:
					_objective_label.text = "ЗАФИКСИРУЙ ФИЗИЧЕСКИЙ ОБЪЕКТ ПАУТИНОЙ  •  G / K"
			else:
				_objective_label.text = "ПОДОЙДИ К ОБЪЕКТУ В СЦЕНЕ И ПРОВЕРЬ ЕГО ПАУТИНОЙ  •  G / K"
	if _challenge_resolved >= _challenge_specs.size():
		_finish_challenge()


func _sense_hint(strength: float) -> String:
	if strength >= 0.85:
		return "ПАУЧЬЕ ЧУТЬЁ: СИЛЬНЫЙ ОТКЛИК"
	if strength >= 0.35:
		return "ПАУЧЬЕ ЧУТЬЁ: СЛАБЫЙ, НО РЕАЛЬНЫЙ ОТКЛИК"
	return "ПАУЧЬЕ ЧУТЬЁ МОЛЧИТ"


func _update_challenge_objective() -> void:
	if not is_instance_valid(_objective_label):
		return
	_objective_label.visible = true
	_objective_label.text = "ПРОВЕРЬ УСТРОЙСТВА ПАУТИНОЙ ИЛИ G  •  %d / %d" % [_challenge_resolved, _challenge_specs.size()]


func _finish_challenge() -> void:
	_clear_illusion_props()
	if is_instance_valid(_studio) and _studio.has_method("finish_action"):
		_studio.call("finish_action", _episode_index)
	mode = Mode.DIALOGUE
	_dialogue_active = true
	_pending_result_dialogue = true
	_line_index = 0
	_lines = _challenge_result_lines(_episode_index)
	_freeze_player()
	if is_instance_valid(_objective_label):
		_objective_label.visible = false
	if is_instance_valid(_dialogue_panel):
		_dialogue_panel.visible = true
	_show_dialogue_line()


func _challenge_result_lines(index: int) -> Array[Dictionary]:
	match index:
		2:
			return [
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Балка закреплена. Тут не было фокуса: вес действительно держит моя паутина."},
				{"speaker": "МИСТЕРИО", "text": "Рабочие вышли, проход очищен. Спасибо, что не бросил людей ради красивого эффекта."}
			]
		3:
			return [
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Камера Bugle даёт прямой сигнал. Второй кадр приходит отдельным световым наложением — это не исходник с улицы."},
				{"speaker": "ГАРРИ ОСБОРН", "text": "Сохраню оба источника раздельно. В эфир уйдёт только то, происхождение чего можно подтвердить."}
			]
		9:
			return [
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Повторяющийся световой след оказался частью изображения. А локальный регистратор отключён — исходную последовательность кадров мы пока не получили."},
				{"speaker": "ГАРРИ ОСБОРН", "text": "Я сохраню серийный номер и время последнего подключения. Это зацепки для поиска оригинала, но пока не доказательство подделки."}
			]
		11:
			return [{"speaker": "ГАРРИ ОСБОРН", "text": "Носитель сохранён. Теперь сравним запись с независимыми городскими камерами."}, {"speaker": "ПИТЕР ПАРКЕР", "text": "Не хочу, чтобы очередная копия стала новостью раньше оригинала."}]
		14:
			return [{"speaker": "ПИТЕР ПАРКЕР", "text": "Отражение повторяет меня, но кронштейн камеры действительно движется. Одно изображение — две истории."}, {"speaker": "ГАРРИ ОСБОРН", "text": "Сохранил обе дорожки. Кто установил оборудование, пока неизвестно."}]
		17:
			return [{"speaker": "ПИТЕР ПАРКЕР", "text": "Пожар был проекцией, а маяк — настоящим устройством. Он продолжает работать и после проверки; это безопасная часть демонстрации, а не источник аварии."}, {"speaker": "МИСТЕРИО", "text": "В настоящей опасности важно, чтобы никто не пострадал."}]
		1:
			return [
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Катастрофа была на экране. Но у фасада действительно сорвалась часть конструкции. Значит, нельзя просто объявить всё иллюзией."},
				{"speaker": "ГАРРИ ОСБОРН", "text": "Я проверю записи городских камер. Нужно понять, почему сигнал тревоги пришёл раньше самой аварии."}
			]
		4:
			return [
				{"speaker": "МИСТЕРИО", "text": "Хорошая работа. В толпе легко потерять настоящий источник опасности."},
				{"speaker": "ЧЕЛОВЕК-ПАУК", "text": "Хорошо, что я проверил стену, а не побежал за световым выходом. Дрон и проекция чуть не увели людей в закрытый переулок."}
			]
		6:
			return [
				{"speaker": "ГАРРИ ОСБОРН", "text": "Тень на стене повторяла один и тот же фрагмент. А вот источник света был настоящим."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Запомню. В следующий раз сначала проверю, откуда вообще падает свет."}
			]
		7:
			return [
				{"speaker": "МИСТЕРИО", "text": "Теперь всё чисто. Здесь действительно было опасно, и я рад, что мы не стали спорить о том, что видел каждый."},
				{"speaker": "ЧЕЛОВЕК-ПАУК", "text": "Согласен. Настоящие люди важнее красивой картинки."}
			]
		8:
			return [
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Это не похоже на полную запись. Камера показывает уже подготовленный фрагмент, а начала и исходных кадров нет. Пока мы не знаем, что происходило до него."},
				{"speaker": "МИСТЕРИО", "text": "Тогда нужно найти источник и не позволить подделке решать за нас."}
			]
		10:
			return [
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Проекторы, поворотные крепления, дроны с синхронными огнями... Это чья-то очень дорогая постановка."},
				{"speaker": "ЧЕЛОВЕК-ПАУК", "text": "Дрон, который пытается меня ослепить? В следующий раз пусть хотя бы оставит визитку."}
			]
		12:
			return [
				{"speaker": "МИСТЕРИО", "text": "Дым был сценическим. Обломки — нет. Ты правильно выбрал, кому нужна помощь в первую очередь."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Пожалуйста, пусть следующий городской праздник будет без горящих декораций."}
			]
		13:
			return [
				{"speaker": "ГАРРИ ОСБОРН", "text": "Один и тот же костюм появился на двух камерах в разных районах. Временные метки настоящие, но исходные файлы нам пока не дали."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Значит, кто-то очень хочет, чтобы я был в двух местах сразу."}
			]
		15:
			return [
				{"speaker": "ПИТЕР ПАРКЕР", "text": "На ферме тот же трёхлучевой блик, что был на записях. Проектор работает, но в журнале аренды так и не появилось имя заказчика."},
				{"speaker": "ГАРРИ ОСБОРН", "text": "Тут можно собрать десятки разных эффектов. Но пока это только площадка и техника — не доказательство чьей-либо вины."}
			]
		16:
			return [
				{"speaker": "ЧЕЛОВЕК-ПАУК", "text": "Ложный коридор отвлекал меня, пока настоящий подъёмный привод запускал ферму вверх. Теперь механизм и повторяющий сигнал дрон остановлены."},
				{"speaker": "МИСТЕРИО", "text": "Значит, в следующий раз сначала спасаем людей, а потом проверяем свет. Я запомню."}
			]
		18:
			return [
				{"speaker": "МИСТЕРИО", "text": "Ты закрепил лебёдку и опору, а я удержал людей в безопасной зоне. Отличная команда."},
				{"speaker": "ЧЕЛОВЕК-ПАУК", "text": "И ни одного дубля. Думаю, нам пора требовать оплату за каскадёрскую работу."}
			]
	return [{"speaker": "ЧЕЛОВЕК-ПАУК", "text": "Проверка завершена. Продолжаем."}]


func _episode_lines(index: int) -> Array[Dictionary]:
	match index:
		0:
			return [
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Фиск больше не управляет городом. Его люди дают показания, контракты заморожены, а Лина наконец может спать спокойно."},
				{"speaker": "ГАРРИ ОСБОРН", "text": "Нью-Йорк всё ещё разбирает последствия. Но сегодня в новостях впервые обсуждают не Фиска."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Хороший знак. Хотя я бы предпочёл день, когда в новостях вообще не будет Человека-паука."},
				{"speaker": "ГАРРИ ОСБОРН", "text": "Не обольщайся. Город только начинает возвращаться к жизни."}
			]
		1:
			return [
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Подожди... На экране здание складывается пополам. Люди видят это и бегут прямо на перекрёсток!"},
				{"speaker": "ПРОХОЖАЯ", "text": "Оно падает! Бегите! Там люди!"},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Паучье чутьё не кричит так, как должно при таком обрушении. Но у фасада что-то действительно сорвалось."},
				{"speaker": "ГАРРИ ОСБОРН", "text": "Не делай выводов по одному сигналу. Помоги людям, а я проверю городские камеры."}
			]
		2:
			return [
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Эй! Осторожно!"},
				{"speaker": "МИСТЕРИО", "text": "Спокойно, оставайтесь за ограждением! Я подсвечу безопасный маршрут. Человек-паук, крепление сорвалось — зафиксируй балку паутиной!"},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Неплохо. Ты только что спас целый тротуар."},
				{"speaker": "МИСТЕРИО", "text": "Просто Мистерио. Сегодня это имя означает человека, который пришёл помочь. И сейчас важнее люди, чем эффект."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Человек в стеклянном шаре и плаще. Ладно, видел и страннее. Спасибо за помощь."},
				{"speaker": "МИСТЕРИО", "text": "Взаимно, Человек-паук. Надеюсь, мы ещё поработаем вместе."}
			]
		3:
			return [
				{"speaker": "ДЖЕЙ ДЖОНА ДЖЕЙМСОН", "text": "Нью-Йорку нужны факты! Перед эфиром к нам попали два одинаковых кадра спасения: один с нашей камеры, а у второго нет источника. Мистерио, проверим их открыто."},
				{"speaker": "МИСТЕРИО", "text": "Разумеется. Вот наша камера — она ведёт прямой сигнал. А второй кадр появился поверх монитора без источника. Проверьте оборудование, прежде чем выпускать запись."},
				{"speaker": "ДЖЕЙ ДЖОНА ДЖЕЙМСОН", "text": "Именно этого я и требую: подтверждённый источник. Пока в эфир пойдут только кадры с нашей камеры."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Он сам предложил проверить записи. Не каждый герой согласится начать интервью с проверки собственной картинки."}
			]
		4:
			return [
				{"speaker": "МИСТЕРИО", "text": "Мои световые метки ведут к северному выходу. Но на стене появился второй маршрут — я его не включал, и люди уже сворачивают туда."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Вижу источник второго сигнала над улицей. Сначала остановлю дрон, потом проверю сам проход."},
				{"speaker": "МИСТЕРИО", "text": "Я останусь с толпой. Настоящий путь отмечен моей зелёной линией — не дай им уйти за ложным светом."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Понял. Если это помеха, разберёмся после эвакуации. Сейчас главное — вывести людей."}
			]
		5:
			return [
				{"speaker": "ПРОХОЖИЙ", "text": "Это он! Человек в зелёном! Мистерио!"},
				{"speaker": "МИСТЕРИО", "text": "Я рад, что вы целы. Но благодарить нужно всех, кто помогал сегодня."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Насколько я помню, обычно толпа кричит моё имя, когда я уже что-нибудь сломал."},
				{"speaker": "МИСТЕРИО", "text": "У каждого города должна быть возможность начать новую историю."}
			]
		6:
			return [
				{"speaker": "ГАРРИ ОСБОРН", "text": "Смотри на стену за остановкой. Человек уже ушёл, а его тень повторила тот же жест ещё два раза."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "И в витрине отражение запаздывает на долю секунды. Две ошибки, но один и тот же световой импульс."},
				{"speaker": "ГАРРИ ОСБОРН", "text": "Сравни тень и отражение, потом найди источник света. Пока мы знаем только то, что изображение можно подменить."}
			]
		7:
			return [
				{"speaker": "МИСТЕРИО", "text": "Северная часть улицы перекрыта. Я удержу людей в безопасной зоне, а ты доберись до аварийного привода."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Понял. На этот раз я ищу не красивую картинку, а то, что действительно может упасть."},
				{"speaker": "МИСТЕРИО", "text": "Вот почему с тобой легко работать. Ты всегда смотришь на людей за декорациями."}
			]
		8:
			return [
				{"speaker": "ГАРРИ ОСБОРН", "text": "Пит, посмотри на запись. Человек в костюме Человека-паука напал на двух прохожих возле станции."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Я был в другом конце города. И этот удар я никогда бы не нанёс."},
				{"speaker": "ГАРРИ ОСБОРН", "text": "Качество высокое, но источник файла не указан. И серийный номер самой камеры не совпадает с журналом станции. Мистерио прислал сообщение и предложил помочь запросить оригинал."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Проверим экранную копию и сам модуль отдельно. Пока мы не знаем, настоящая это запись или подмена — и ломать чужую камеру я не собираюсь."}
			]
		9:
			return [
				{"speaker": "ДЖЕЙ ДЖОНА ДЖЕЙМСОН", "text": "У нас есть запись, два свидетельских заявления и разбитая витрина! Но я пока не называю это доказательством вины — мне нужен оригинал."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Джеймсон может кричать сколько угодно, но хотя бы просит исходник. Это уже лучше, чем готовый приговор."},
				{"speaker": "ГАРРИ ОСБОРН", "text": "Владелец прислал только сжатую копию. След на стене повторяется через равные интервалы, а локальный регистратор камеры отсоединён от сети."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "След может быть проекцией, а может быть частью монтажа. Пока не найдём исходник и модуль камеры, не будем выдавать догадку за факт."}
			]
		10:
			return [
				{"speaker": "ГАРРИ ОСБОРН", "text": "В обоих файлах повторяется один и тот же трёхлучевой блик. Он похож на отражение сценического проектора, а не на обычную уличную камеру."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Значит, ищем не человека на кадре, а оборудование, которое могло создать такой свет."},
				{"speaker": "ГАРРИ ОСБОРН", "text": "В старом театре стоит такая же оптическая ферма. По журналу здания питание сцены недавно включали по временному разрешению."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Это повод проверить площадку, но не повод обвинять её арендатора. Поехали посмотрим."}
			]
		11:
			return [
				{"speaker": "ДЖЕЙ ДЖОНА ДЖЕЙМСОН", "text": "Мистерио принёс исходную карту памяти с записью последнего спасения и согласился показать её редакции. Вот это я называю открытостью!"},
				{"speaker": "МИСТЕРИО", "text": "Мистер Джеймсон, вот оригинальная карта камеры, а на экране — её световая копия для эфира. Можете проверить временные метки. Человек-паук тоже спасал людей — не позволяйте одному ролику перечеркнуть всё."},
				{"speaker": "ДЖЕЙ ДЖОНА ДЖЕЙМСОН", "text": "Мы всё равно проверим карту памяти и метаданные. Но спасения, которые он показывает, подтверждают свидетели. Это весомый факт."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Он не обязан был приносить исходную карту, но принёс. Проверка всё равно нужна — зато у нас наконец есть с чем сравнить копию."}
			]
		12:
			return [
				{"speaker": "ПРОХОЖАЯ", "text": "Огонь! Оно падает! Помогите!"},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Пламя на фасаде не даёт жара — это проекция. Но подъёмник сорвался, металлическая ферма настоящая! Всем за ограждение!"},
				{"speaker": "МИСТЕРИО", "text": "Я отмечу настоящий выход и удержу людей подальше от ложного пламени. Не бегите за картинкой!"},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Сначала фиксирую ферму и останавливаю привод. Потом вывожу людей. Картинка подождёт."}
			]
		13:
			return [
				{"speaker": "ГАРРИ ОСБОРН", "text": "Две камеры показывают тебя в разных районах почти одновременно. Мы учли сетевую задержку, но временные метки всё равно не сходятся. На первой записи ещё и повторяется один и тот же кадр."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Похоже, кто-то очень старается сделать мне двойника. Надеюсь, он хотя бы умеет платить за квартиру."},
				{"speaker": "МИСТЕРИО (ПО СВЯЗИ)", "text": "Пока есть несколько версий: часы камер сбиты, фрагменты смонтированы или один источник подменён. Я попробую извлечь журнал локального регистратора."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Сохрани журнал регистратора и запроси оба исходника. Нам нужна последовательность кадров, а не только красивый стоп-кадр."}
			]
		14:
			return [
				{"speaker": "МИСТЕРИО", "text": "Я видел, как Человек-паук вытаскивал людей из-под обломков. Не позволяйте одному ролику решать, кто он такой."},
				{"speaker": "ДЖЕЙ ДЖОНА ДЖЕЙМСОН", "text": "Я не беру слова на веру, Мистерио. Но ваше заявление я опубликую. А запись с пресс-зоны проверим отдельно."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Он только что заступился за меня перед всей редакцией. Похоже, у меня появился очень необычный союзник. Хотя отражение в стекле за ним явно запаздывает."},
				{"speaker": "МИСТЕРИО", "text": "Доверие не должно быть слепым. Оно должно выдерживать проверку. И даже свет на этой площадке стоит проверить."}
			]
		15:
			return [
				{"speaker": "ГАРРИ ОСБОРН", "text": "Это тот самый театр из журнала электропитания. Трёхлучевой блик совпадает с оптикой на сцене."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Проекторы, световые фермы, кабельные каналы и места для сервисных дронов. Всё настоящее, но это ещё не доказывает, кто пользовался площадкой."},
				{"speaker": "ГАРРИ ОСБОРН", "text": "В журнале указана временная аренда сценической техники. Имя заказчика не сохранилось из-за ошибки регистрации."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Осмотрим оборудование и заберём технические данные. Никаких обвинений, пока не найдём факты."}
			]
		16:
			return [
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Тревога пришла из-за кулис. Световой коридор — проекция, а подъёмная ферма действительно пошла вверх."},
				{"speaker": "ГАРРИ ОСБОРН", "text": "Пит, питание включено по таймеру. Похоже на незаконченный сервисный цикл. Паучье чутьё реагирует на мотор и трос, не на изображение. Сервисный дрон всё ещё передаёт сигнал — не дай ему запустить цикл снова."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Проверю ложный проход, остановлю подъёмный привод и зафиксирую дрон. Если ферма продолжит движение, она сорвётся на сцену."}
			]
		17:
			return [
				{"speaker": "ДЖЕЙ ДЖОНА ДЖЕЙМСОН", "text": "Прямой эфир Daily Bugle! Перед финальным вопросом Мистерио согласился показать нашей аудитории систему безопасной эвакуации."},
				{"speaker": "МИСТЕРИО", "text": "Сначала покажем учебную проекцию пожара. Она не настоящая и не причинит вреда. А вращающийся маяк рядом — реальное устройство, которое указывает выход."},
				{"speaker": "ДЖЕЙ ДЖОНА ДЖЕЙМСОН", "text": "Я проверил экран и маяк до эфира. Теперь хочу увидеть, как система работает вживую. Камеры снимают — начинайте демонстрацию."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Джеймсон проверил оборудование до эфира. Мистерио не просит верить ему на слово — это производит впечатление."}
			]
		18:
			return [
				{"speaker": "МИСТЕРИО", "text": "На площади рухнула часть подвесной конструкции. Я удержу людей в безопасном секторе и отмечу спасателям путь. Ты закрепи лебёдку и опору паутиной."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Два героя, один квартал и ни одного свободного выходного. Погнали."},
				{"speaker": "МИСТЕРИО", "text": "Не волнуйся. Сегодня всё закончится настоящим спасением."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Тогда сделаем так, чтобы все дошли домой."}
			]
		19:
			return [
				{"speaker": "ПРОХОЖИЙ", "text": "Мистерио! Мистерио! Спасибо!"},
				{"speaker": "ДЖЕЙ ДЖОНА ДЖЕЙМСОН", "text": "Нью-Йорк выбрал своего нового героя. Мистерио доказал, что готов быть рядом, когда город зовёт."},
				{"speaker": "МИСТЕРИО", "text": "Этот город не нуждается в одном спасителе. Ему нужны люди, которые не отворачиваются друг от друга."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Похоже, у Нью-Йорка появился новый символ надежды. И, если честно, я рад, что он на нашей стороне."},
				{"speaker": "ГАРРИ ОСБОРН", "text": "В записи с площади тот же трёхлучевой импульс, что и в старом театре. Но такое оборудование используют разные сценические компании."},
				{"speaker": "ПИТЕР ПАРКЕР", "text": "Сохрани обе записи. Похожий сигнал — ещё не доказательство против кого-либо. Сегодня Мистерио помог нам спасти людей."}
			]
	return []


func _spawn_mysterio_for_episode() -> void:
	if _episode_index not in [2, 3, 4, 5, 7, 11, 12, 14, 17, 18, 19]:
		return
	if not is_instance_valid(player):
		return
	_mysterio_actor = MysterioActorScene.instantiate() as Node2D
	_mysterio_actor.name = "MysterioHeroAppearance"
	var offset := Vector2(178.0, 0.0)
	if _episode_index in [5, 11, 14, 17, 19]:
		offset = Vector2(-190.0, 0.0)
	_mysterio_actor.global_position = player.global_position + offset
	main.add_child(_mysterio_actor)
	if _episode_index == 18:
		_mysterio_actor.call("set_performance", "rescue")
	elif _episode_index in [2, 7, 12, 19]:
		_mysterio_actor.call("set_performance", "gesture")
	elif _episode_index in [4, 8, 17]:
		_mysterio_actor.call("set_performance", "walk")
	else:
		_mysterio_actor.call("set_performance", "idle")


func _set_bugle_broadcast(index: int) -> void:
	if not is_instance_valid(main):
		return
	var art := main.get("street_art") as Node
	if not is_instance_valid(art):
		return
	var headline := BUGLE_HEADLINES[clampi(index, 0, BUGLE_HEADLINES.size() - 1)]
	var ticker := BUGLE_TICKERS[clampi(index, 0, BUGLE_TICKERS.size() - 1)]
	if art.has_method("set_daily_bugle_story"):
		art.call("set_daily_bugle_story", headline, ticker)
	else:
		var headline_label := art.get_node_or_null("DailyBugleBroadcast/BroadcastHeadline") as Label
		var ticker_label := art.get_node_or_null("DailyBugleBroadcast/BroadcastTicker") as Label
		if is_instance_valid(headline_label):
			headline_label.text = headline
		if is_instance_valid(ticker_label):
			ticker_label.text = ticker


func _enter_studio(resume: bool = false, resume_position: Vector2 = Vector2.ZERO) -> void:
	if _studio_active or not is_instance_valid(main):
		return
	if not resume:
		player = main.get("player") as CharacterBody2D
		if is_instance_valid(player):
			_return_player_position = player.global_position
		var camera := main.get_node_or_null("Camera2D") as Camera2D
		if is_instance_valid(camera):
			_return_camera_position = camera.global_position
			_return_camera_zoom = camera.zoom
			_return_camera_limits = Vector4i(camera.limit_left, camera.limit_top, camera.limit_right, camera.limit_bottom)
		var art := main.get("street_art") as CanvasItem
		_return_street_art_visible = art.visible if is_instance_valid(art) else true
	else:
		player = main.get("player") as CharacterBody2D
	_studio = MysterioStudioScene.instantiate() as Node2D
	_studio.name = "MysterioAbandonedStudio"
	_studio.global_position = Vector2(STUDIO_ORIGIN, 0.0)
	main.add_child(_studio)
	_studio_active = true
	main.set("_act_nine_world_active", true)
	var art := main.get("street_art") as CanvasItem
	if is_instance_valid(art):
		art.visible = false
	var camera := main.get_node_or_null("Camera2D") as Camera2D
	if is_instance_valid(camera):
		camera.limit_left = int(STUDIO_ORIGIN)
		camera.limit_top = -100
		camera.limit_right = int(STUDIO_ORIGIN + 2800.0)
		camera.limit_bottom = 820
		camera.zoom = Vector2.ONE
	if is_instance_valid(player):
		if resume and resume_position != Vector2.ZERO:
			player.global_position = resume_position
		else:
			player.global_position = Vector2(STUDIO_ORIGIN + 340.0, 580.0)
		player.velocity = Vector2.ZERO
		if is_instance_valid(camera):
			camera.global_position = player.global_position + Vector2(0.0, -112.0)
			camera.reset_smoothing()


func _restore_studio() -> void:
	if not _studio_active:
		return
	if is_instance_valid(_studio):
		# This stage owns a physical floor and rigid-body props. Remove it
		# synchronously before the next sandbox creates another stage with the
		# same stable scene name.
		_studio.free()
	_studio = null
	_studio_active = false
	if is_instance_valid(main):
		main.set("_act_nine_world_active", false)
		var art := main.get("street_art") as CanvasItem
		if is_instance_valid(art):
			art.visible = _return_street_art_visible
		var camera := main.get_node_or_null("Camera2D") as Camera2D
		if is_instance_valid(camera):
			camera.limit_left = _return_camera_limits.x
			camera.limit_top = _return_camera_limits.y
			camera.limit_right = _return_camera_limits.z
			camera.limit_bottom = _return_camera_limits.w
			camera.zoom = _return_camera_zoom
			camera.global_position = _return_camera_position
			camera.reset_smoothing()
	if is_instance_valid(player):
		player.global_position = _return_player_position
		player.velocity = Vector2.ZERO


func _clear_episode_nodes() -> void:
	if is_instance_valid(_mysterio_actor):
		_mysterio_actor.free()
	_mysterio_actor = null
	_clear_illusion_props()


func _clear_illusion_props() -> void:
	for prop in _illusion_props:
		if is_instance_valid(prop):
			prop.queue_free()
	_illusion_props.clear()


func _freeze_player() -> void:
	if not is_instance_valid(player):
		return
	player.velocity = Vector2.ZERO
	player.set_process(false)
	player.set_physics_process(false)
	player.set_process_input(false)


func _activate_player() -> void:
	if not is_instance_valid(player):
		return
	player.visible = true
	player.set_process(true)
	player.set_physics_process(true)
	player.set_process_input(true)


func _save_checkpoint() -> void:
	if _developer_preview_mode or not is_instance_valid(main) or not GameProgress.has_active_slot():
		return
	var snapshot: Dictionary = main.call("_capture_save_state")
	snapshot["mysterio_act_nine_active"] = true
	snapshot["mysterio_act_nine_episode"] = _episode_index
	snapshot["mysterio_act_nine_return_x"] = _return_player_position.x
	snapshot["mysterio_act_nine_return_y"] = _return_player_position.y
	snapshot["mysterio_act_nine_camera_x"] = _return_camera_position.x
	snapshot["mysterio_act_nine_camera_y"] = _return_camera_position.y
	snapshot["mysterio_act_nine_camera_zoom_x"] = _return_camera_zoom.x
	snapshot["mysterio_act_nine_camera_zoom_y"] = _return_camera_zoom.y
	snapshot["mysterio_act_nine_camera_limits"] = [
		_return_camera_limits.x, _return_camera_limits.y,
		_return_camera_limits.z, _return_camera_limits.w
	]
	snapshot["mysterio_act_nine_street_art_visible"] = _return_street_art_visible
	snapshot["mysterio_act_nine_city_events_enabled"] = _return_city_events_enabled
	snapshot["mysterio_act_nine_studio_active"] = _studio_active
	GameProgress.profile["mysterio_act_nine_active"] = true
	GameProgress.profile["mysterio_act_nine_episode"] = _episode_index + 1
	GameProgress.save_game(snapshot)


func _complete_campaign() -> void:
	if _developer_preview_mode:
		exit_debug_preview_to_city()
		return
	mode = Mode.COMPLETE
	_active = false
	main.set("_act_nine_active", false)
	_restore_studio()
	_clear_episode_nodes()
	_activate_player()
	_remove_hud()
	GameProgress.profile["mysterio_act_nine_active"] = false
	GameProgress.profile["mysterio_act_nine_completed"] = true
	GameProgress.profile["mysterio_act_nine_episode"] = 20
	GameProgress.add_experience(650)
	main.set("city_reputation", mini(100, int(main.get("city_reputation")) + 16))
	var popup := ComicPopupScript.new()
	popup.setup(player.global_position + Vector2(0.0, -155.0), "ГОРОД СМОТРИТ  •  АКТ IX ЗАВЕРШЁН", Color(0.33, 0.88, 1.0), false, 1.25)
	main.add_child(popup)
	var events: Node = main.get("_city_events")
	if is_instance_valid(events) and events.has_method("set_enabled"):
		events.call("set_enabled", _return_city_events_enabled)
	SoundFX.set_music_theme("heroic_city")
	if GameProgress.has_active_slot():
		var final_snapshot: Dictionary = main.call("_capture_save_state")
		final_snapshot["mysterio_act_nine_active"] = false
		final_snapshot["mysterio_act_nine_completed"] = true
		final_snapshot["mysterio_act_nine_episode"] = 20
		GameProgress.save_game(final_snapshot)


func _exit_to_city(mark_completed: bool) -> void:
	_restore_studio()
	_clear_episode_nodes()
	_activate_player()
	_remove_hud()
	_active = false
	mode = Mode.IDLE
	if is_instance_valid(main):
		main.set("_act_nine_active", false)
		main.set("_act_nine_world_active", false)
		var events: Node = main.get("_city_events")
		if is_instance_valid(events) and events.has_method("set_enabled"):
			events.call("set_enabled", _return_city_events_enabled)
		var camera := main.get_node_or_null("Camera2D") as Camera2D
		if is_instance_valid(camera) and is_instance_valid(player):
			camera.global_position = player.global_position + Vector2(0.0, -112.0)
			camera.reset_smoothing()
	if is_instance_valid(main):
		var city_events: Node = main.get("_city_events")
		if is_instance_valid(city_events):
			city_events.set("player", player)
		for enemy in main.get_tree().get_nodes_in_group("enemies"):
			if is_instance_valid(enemy) and not bool(enemy.get("is_dead")):
				enemy.set("target_player", player)
	if mark_completed and not _developer_preview_mode:
		GameProgress.profile["mysterio_act_nine_completed"] = true
		GameProgress.profile["mysterio_act_nine_active"] = false


func _episode_completion_label() -> String:
	return "АКТ IX  •  %s" % EPISODE_TITLES[_episode_index]


func is_headless_testable() -> bool:
	if EPISODE_TITLES.size() != 20 or BUGLE_HEADLINES.size() != 20 or BUGLE_TICKERS.size() != 20:
		return false
	for index in range(EPISODE_TITLES.size()):
		if EPISODE_TITLES[index].is_empty() or _episode_lines(index).is_empty():
			return false
	for index in [1, 2, 3, 4, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18]:
		if _challenge_specs_for_episode(index).is_empty():
			return false
	return _challenge_specs_for_episode(1).size() == 2 and _challenge_specs_for_episode(12).size() == 3
