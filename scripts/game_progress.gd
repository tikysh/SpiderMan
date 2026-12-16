extends Node

signal profile_changed
signal experience_gained(amount: int, levelled_up: bool)
signal skill_unlocked(skill_id: String)

const SAVE_VERSION := 1
const SLOT_COUNT := 3
const SAVE_DIRECTORY := "user://saves"
const SAVE_PATH_TEMPLATE := "user://saves/slot_%d.json"

const SKILL_DEFS: Array[Dictionary] = [
	{"id":"acrobat_air_combo","branch":"acrobat","tier":0,"name":"ВОЗДУШНЫЙ РИТМ","short":"AIR","icon":"↗","cost":1,"requires":[],"description":"Воздушные удары наносят на 30% больше урона. Окно продолжения комбо в воздухе становится длиннее."},
	{"id":"acrobat_web_zip","branch":"acrobat","tier":1,"name":"ПАУТИННЫЙ РЫВОК","short":"ZIP","icon":"➤","cost":1,"requires":["acrobat_air_combo"],"description":"Рывок на паутине становится быстрее, а восстановление способности сокращается."},
	{"id":"acrobat_flow","branch":"acrobat","tier":2,"name":"ТРЕТЬЕ КАСАНИЕ","short":"FLOW","icon":"✦","cost":2,"requires":["acrobat_web_zip"],"description":"Питер получает третий прыжок до приземления. Позволяет менять направление в воздухе и продолжать связки."},
	{"id":"fighter_impact","branch":"fighter","tier":0,"name":"СИЛА УДАРА","short":"HIT","icon":"✹","cost":1,"requires":[],"description":"Все удары ближнего боя наносят на 15% больше урона."},
	{"id":"fighter_focus","branch":"fighter","tier":1,"name":"БОЕВОЙ ФОКУС","short":"FOCUS","icon":"◎","cost":1,"requires":["fighter_impact"],"description":"За успешные попадания Питер получает на 25% больше концентрации для завершающего приёма."},
	{"id":"fighter_finisher","branch":"fighter","tier":2,"name":"ФИНИШЕР","short":"FIN","icon":"✦","cost":2,"requires":["fighter_focus"],"description":"Третий удар наземного комбо становится мощнее и сильнее отбрасывает противника."},
	{"id":"inventor_rapid_web","branch":"inventor","tier":0,"name":"БЫСТРАЯ ПАУТИНА","short":"WEB","icon":"⌁","cost":1,"requires":[],"description":"Паутиный выстрел быстрее перезаряжается. Можно чаще связывать противников и контролировать толпу."},
	{"id":"inventor_web_control","branch":"inventor","tier":1,"name":"НАТЯЖЕНИЕ","short":"TENS","icon":"◇","cost":1,"requires":["inventor_rapid_web"],"description":"Стягивание противников и предметов требует меньше времени на восстановление."},
	{"id":"inventor_storm","branch":"inventor","tier":2,"name":"ПАУТИННЫЙ ШТОРМ","short":"STORM","icon":"✺","cost":2,"requires":["inventor_web_control"],"description":"Суперприём охватывает большую область и наносит дополнительный урон."},
	{"id":"acrobat_aerial_mastery","branch":"acrobat","tier":3,"name":"ВОЗДУШНОЕ МАСТЕРСТВО","short":"AIR+","icon":"✧","cost":2,"requires":["acrobat_flow"],"description":"Завершающий SKY-SLAM наносит на 20% больше урона и сильнее отбрасывает врага."},
	{"id":"acrobat_sling_master","branch":"acrobat","tier":4,"name":"МАСТЕР РАСКАЧКИ","short":"SLING","icon":"⤴","cost":3,"requires":["acrobat_aerial_mastery"],"description":"Отцепление от паутины даёт более мощный импульс. Воздушный Web-Zip перезаряжается быстрее."},
	{"id":"fighter_pressure","branch":"fighter","tier":3,"name":"БОЕВОЕ ДАВЛЕНИЕ","short":"PRESS","icon":"✹","cost":2,"requires":["fighter_finisher"],"description":"Окно продолжения комбо дольше, а успешные попадания дают на 15% больше Хайпа."},
	{"id":"fighter_counter_mastery","branch":"fighter","tier":4,"name":"ИДЕАЛЬНАЯ КОНТРАТАКА","short":"COUNTER","icon":"◎","cost":3,"requires":["fighter_pressure"],"description":"Контрудар после Spider-Sense усиливается: следующий удар наносит в 2,5 раза больше обычного урона."},
	{"id":"inventor_web_snares","branch":"inventor","tier":3,"name":"УСИЛЕННАЯ ПАУТИНА","short":"SNARE","icon":"⌁","cost":2,"requires":["inventor_storm"],"description":"Попадание паутиной дольше удерживает врага, а выстрел быстрее перезаряжается."},
	{"id":"inventor_tether_mastery","branch":"inventor","tier":4,"name":"ДЛИННЫЙ ТРОС","short":"TETHER","icon":"◇","cost":3,"requires":["inventor_web_snares"],"description":"Дальность стягивания врагов увеличена, а перезарядка притягивания сокращена."},
	{"id":"stark_repulsor_focus","branch":"stark","tier":0,"name":"ФОКУС РЕПУЛЬСОРА","short":"REP","icon":"✧","cost":1,"requires":[],"description":"Репульсоры наносят больше урона и быстрее перезаряжаются."},
	{"id":"stark_thruster_dash","branch":"stark","tier":1,"name":"ТУРБОРЕАКТИВНЫЙ РЫВОК","short":"DASH","icon":"➤","cost":1,"requires":["stark_repulsor_focus"],"description":"Jet Dash быстрее перезаряжается и наносит более сильный таранный урон."},
	{"id":"stark_missile_payload","branch":"stark","tier":2,"name":"УМНЫЙ БОЕЗАПАС","short":"MISS","icon":"✦","cost":2,"requires":["stark_thruster_dash"],"description":"Микроракета получает усиленный заряд и увеличенный радиус взрыва."},
	{"id":"stark_reactor_output","branch":"stark","tier":3,"name":"РЕАКТОР ПОВЫШЕННОЙ МОЩНОСТИ","short":"CORE","icon":"◎","cost":2,"requires":["stark_missile_payload"],"description":"Реактивное парение поднимает Тони быстрее и повышает скорость движения в воздухе."},
	{"id":"stark_unibeam_core","branch":"stark","tier":4,"name":"АРКОВЫЙ УСИЛИТЕЛЬ","short":"UNI","icon":"✹","cost":3,"requires":["stark_reactor_output"],"description":"Unibeam бьёт сильнее и охватывает более широкую полосу перед Железным человеком."}
]

var active_slot: int = 0
var session_action: String = "legacy"
var active_snapshot: Dictionary = {}
var profile: Dictionary = {}
var settings: Dictionary = {"master_volume": 0.82, "fullscreen": false, "crowd_density": 1}


func _ready() -> void:
	_ensure_profile()
	_load_settings()


func _default_profile() -> Dictionary:
	return {
		"level": 1,
		"xp": 0,
		"skill_points": 0,
		"unlocked_skills": [],
		"completed_training": [],
		"playtime_seconds": 0,
		"hero_id": "spider_man",
		"saved_at": "",
		"mission": "НОВАЯ ИГРА"
	}


func _ensure_profile() -> void:
	if profile.is_empty():
		profile = _default_profile()
	for key in _default_profile().keys():
		if not profile.has(key):
			profile[key] = _default_profile()[key]


func begin_new_game(slot: int) -> bool:
	if slot < 1 or slot > SLOT_COUNT:
		return false
	active_slot = slot
	profile = _default_profile()
	active_snapshot = {"open_world": false, "wave": 1, "score": 0, "hero_id": "spider_man", "position_x": 400.0, "position_y": 580.0}
	session_action = "new_game"
	return save_game(active_snapshot)


func load_game_slot(slot: int) -> bool:
	var payload := _read_slot(slot)
	if payload.is_empty():
		return false
	active_slot = slot
	profile = payload.get("profile", _default_profile()).duplicate(true)
	_ensure_profile()
	active_snapshot = payload.get("snapshot", {}).duplicate(true)
	session_action = "load_game"
	settings["last_slot"] = slot
	_save_settings()
	profile_changed.emit()
	return true


func consume_session_action() -> String:
	var action := session_action
	session_action = "legacy"
	return action


func has_active_slot() -> bool:
	return active_slot >= 1 and active_slot <= SLOT_COUNT


func has_skill(skill_id: String) -> bool:
	return skill_id in profile.get("unlocked_skills", [])


func get_skill(skill_id: String) -> Dictionary:
	for skill in SKILL_DEFS:
		if str(skill.get("id", "")) == skill_id:
			return skill.duplicate(true)
	return {}


func can_unlock_skill(skill_id: String) -> bool:
	var skill := get_skill(skill_id)
	if skill.is_empty() or has_skill(skill_id):
		return false
	if int(profile.get("skill_points", 0)) < int(skill.get("cost", 1)):
		return false
	for requirement in skill.get("requires", []):
		if not has_skill(str(requirement)):
			return false
	return true


func unlock_skill(skill_id: String) -> bool:
	if not can_unlock_skill(skill_id):
		return false
	var skill := get_skill(skill_id)
	profile["skill_points"] = int(profile.get("skill_points", 0)) - int(skill.get("cost", 1))
	var unlocked: Array = profile.get("unlocked_skills", []).duplicate()
	unlocked.append(skill_id)
	profile["unlocked_skills"] = unlocked
	skill_unlocked.emit(skill_id)
	profile_changed.emit()
	if has_active_slot():
		save_game(active_snapshot)
	return true


func xp_to_next_level(level: int = -1) -> int:
	var current_level := int(profile.get("level", 1)) if level < 0 else level
	return 120 + maxi(0, current_level - 1) * 70


func add_experience(amount: int) -> void:
	if amount <= 0:
		return
	var remaining := amount
	var levelled_up := false
	var current_xp := int(profile.get("xp", 0)) + remaining
	var current_level := int(profile.get("level", 1))
	while current_xp >= xp_to_next_level(current_level):
		current_xp -= xp_to_next_level(current_level)
		current_level += 1
		profile["skill_points"] = int(profile.get("skill_points", 0)) + 1
		levelled_up = true
	profile["xp"] = current_xp
	profile["level"] = current_level
	experience_gained.emit(amount, levelled_up)
	profile_changed.emit()


func save_game(snapshot: Dictionary = {}) -> bool:
	if not has_active_slot():
		return false
	if not snapshot.is_empty():
		active_snapshot = snapshot.duplicate(true)
	profile["saved_at"] = Time.get_datetime_string_from_system()
	if active_snapshot.has("mission"):
		profile["mission"] = str(active_snapshot["mission"])
	if active_snapshot.has("hero_id"):
		profile["hero_id"] = str(active_snapshot["hero_id"])
	var payload := {
		"version": SAVE_VERSION,
		"profile": profile,
		"snapshot": active_snapshot,
		"saved_at": profile["saved_at"]
	}
	var absolute_dir := ProjectSettings.globalize_path(SAVE_DIRECTORY)
	DirAccess.make_dir_recursive_absolute(absolute_dir)
	var path := SAVE_PATH_TEMPLATE % active_slot
	var temp_path := path + ".tmp"
	var final_absolute := ProjectSettings.globalize_path(path)
	var temp_absolute := ProjectSettings.globalize_path(temp_path)
	var backup_absolute := ProjectSettings.globalize_path(path + ".bak")
	if FileAccess.file_exists(path):
		var previous := FileAccess.get_file_as_string(path)
		var backup := FileAccess.open(path + ".bak", FileAccess.WRITE)
		if backup != null:
			backup.store_string(previous)
			backup.close()
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		push_error("Could not open save temp file: " + temp_path)
		return false
	file.store_string(JSON.stringify(payload, "\t"))
	file.flush()
	file.close()
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(final_absolute)
	var rename_error := DirAccess.rename_absolute(temp_absolute, final_absolute)
	if rename_error != OK:
		push_error("Could not finalize save file: %s (%s)" % [path, error_string(rename_error)])
		if FileAccess.file_exists(path + ".bak"):
			var backup_data := FileAccess.get_file_as_string(path + ".bak")
			var restore := FileAccess.open(path, FileAccess.WRITE)
			if restore != null:
				restore.store_string(backup_data)
				restore.close()
		return false
	settings["last_slot"] = active_slot
	_save_settings()
	profile_changed.emit()
	return true


func _read_slot(slot: int) -> Dictionary:
	if slot < 1 or slot > SLOT_COUNT:
		return {}
	var path := SAVE_PATH_TEMPLATE % slot
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var raw := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(raw)
	if not parsed is Dictionary:
		push_warning("Save slot %d contains invalid JSON." % slot)
		return _read_backup_slot(slot)
	var version := int(parsed.get("version", 0))
	if version > SAVE_VERSION or version < 1:
		push_warning("Save slot %d has unsupported version %d." % [slot, version])
		return _read_backup_slot(slot)
	if not parsed.get("profile", {}) is Dictionary or not parsed.get("snapshot", {}) is Dictionary:
		return _read_backup_slot(slot)
	return parsed


func _read_backup_slot(slot: int) -> Dictionary:
	var backup_path := (SAVE_PATH_TEMPLATE % slot) + ".bak"
	if not FileAccess.file_exists(backup_path):
		return {}
	var file := FileAccess.open(backup_path, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary and int(parsed.get("version", 0)) <= SAVE_VERSION and parsed.get("profile", {}) is Dictionary:
		return parsed
	return {}


func get_slot_info(slot: int) -> Dictionary:
	var payload := _read_slot(slot)
	if payload.is_empty():
		return {"exists": false, "slot": slot}
	var saved_profile: Dictionary = payload.get("profile", {})
	return {
		"exists": true,
		"slot": slot,
		"level": int(saved_profile.get("level", 1)),
		"mission": str(saved_profile.get("mission", "ГОРОД")),
		"hero": str(saved_profile.get("hero_id", "spider_man")),
		"saved_at": str(payload.get("saved_at", saved_profile.get("saved_at", ""))),
		"playtime_seconds": int(saved_profile.get("playtime_seconds", 0))
	}


func get_latest_slot() -> int:
	var best_slot := 0
	var best_time := ""
	for slot in range(1, SLOT_COUNT + 1):
		var info := get_slot_info(slot)
		if not bool(info.get("exists", false)):
			continue
		var timestamp := str(info.get("saved_at", ""))
		if timestamp >= best_time:
			best_time = timestamp
			best_slot = slot
	return best_slot


func has_any_save() -> bool:
	return get_latest_slot() > 0


func get_playtime_label(seconds: int) -> String:
	var safe_seconds := maxi(0, seconds)
	var hours := safe_seconds / 3600
	var minutes := (safe_seconds % 3600) / 60
	return "%02d:%02d" % [hours, minutes]


func set_crowd_density(value: int) -> void:
	settings["crowd_density"] = clampi(value, 0, 2)
	_save_settings()


func has_completed_training_drill(drill_id: String) -> bool:
	return drill_id in profile.get("completed_training", [])


func complete_training_drill(drill_id: String, xp_reward: int = 35) -> bool:
	if drill_id.is_empty() or has_completed_training_drill(drill_id):
		return false
	var records: Array = profile.get("completed_training", []).duplicate()
	records.append(drill_id)
	profile["completed_training"] = records
	add_experience(maxi(0, xp_reward))
	if has_active_slot():
		save_game(active_snapshot)
	else:
		profile_changed.emit()
	return true


func set_master_volume(value: float) -> void:
	settings["master_volume"] = clampf(value, 0.0, 1.0)
	_apply_audio_settings()
	_save_settings()


func toggle_fullscreen(enabled: bool) -> void:
	settings["fullscreen"] = enabled
	var mode := Window.MODE_FULLSCREEN if enabled else Window.MODE_WINDOWED
	get_window().mode = mode
	_save_settings()


func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load("user://settings.cfg") != OK:
		return
	settings["master_volume"] = clampf(float(config.get_value("audio", "master_volume", 0.82)), 0.0, 1.0)
	settings["fullscreen"] = bool(config.get_value("display", "fullscreen", false))
	settings["last_slot"] = int(config.get_value("save", "last_slot", 0))
	settings["crowd_density"] = clampi(int(config.get_value("performance", "crowd_density", 1)), 0, 2)
	_apply_audio_settings()
	get_window().mode = Window.MODE_FULLSCREEN if settings["fullscreen"] else Window.MODE_WINDOWED


func _save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "master_volume", float(settings.get("master_volume", 0.82)))
	config.set_value("display", "fullscreen", bool(settings.get("fullscreen", false)))
	config.set_value("save", "last_slot", int(settings.get("last_slot", 0)))
	config.set_value("performance", "crowd_density", clampi(int(settings.get("crowd_density", 1)), 0, 2))
	config.save("user://settings.cfg")


func _apply_audio_settings() -> void:
	var master_bus := AudioServer.get_bus_index("Master")
	if master_bus >= 0:
		var linear := float(settings.get("master_volume", 0.82))
		AudioServer.set_bus_volume_db(master_bus, linear_to_db(maxf(0.001, linear)))
