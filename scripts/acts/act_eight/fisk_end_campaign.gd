extends Node
class_name FiskEndCampaign

const ArchiveScene := preload("res://scenes/acts/act_eight/fisk_archive_floor.tscn")
const ArchiveOpenWorldScene := preload("res://scenes/acts/act_eight/fisk_archive_open_world.tscn")
const RooftopScene := preload("res://scenes/acts/act_eight/fisk_rooftop_chase.tscn")
const BossArenaScene := preload("res://scenes/acts/act_eight/fisk_boss_arena.tscn")
const BossScene := preload("res://scenes/acts/act_eight/fisk_boss.tscn")
const DiscScene := preload("res://scenes/acts/act_eight/fisk_evidence_disc.tscn")
const WitnessScene := preload("res://scenes/acts/act_eight/fisk_witness.tscn")
const PoliceArrivalScene := preload("res://scenes/acts/act_eight/fisk_police_arrival.tscn")
const FiskNoteScript := preload("res://scripts/acts/act_eight/fisk_note_visual.gd")
const GuardScene := preload("res://scenes/fisk_security_guard.tscn")
const CameraScene := preload("res://scenes/fisk_security_camera.tscn")
const ComicPopupScript := preload("res://scripts/comic_popup.gd")

enum Mode {
 IDLE,
 STORY,
 WITNESS_MISSION,
 ARCHIVE,
 WINDOW_ESCAPE,
 FALLING,
 ROOFTOP_CHASE,
 QTE,
 QTE_DODGE,
 BOSS,
 POLICE_PICKUP,
 FINAL_MISSION,
 COMPLETE
}

const ARCHIVE_ORIGIN := 42000.0
const LEGACY_ARCHIVE_ORIGIN := 6200.0
const ARCHIVE_WORLD_WIDTH := 5200
const ROOFTOP_ORIGIN := 11600.0
const BOSS_ORIGIN := 20200.0
const FINAL_ORIGIN := 25400.0
const CHASE_TARGET_SECONDS := 20.0
const ROOFTOP_SAFE_FINISH_X := 6380.0
const FISK_NOTE_STANDOFF_DISTANCE := 250.0
const FISK_SECURITY_QUIP := "Охрана Фиска, ваш дресс-код — чёрный? Или он просто купил вас оптом?"
const FISK_BOSS_QUIPS := [
 "Фиск, твоё эго уже занимает две полосы движения.",
 "Ты давишь кулаками, а я — сарказмом. Проверим, кто быстрее устанет.",
 "Третья фаза? Надеюсь, финал у тебя короче, чем список нарушений."
]

const EPISODE_TITLES := [
 "ГОРОД ПОСЛЕ СКОРПИОНА",
 "ЧИСТЫЕ РУКИ",
 "СЕТЬ БЕЗ ВЛАДЕЛЬЦА",
 "ПОДПИСЬ ОСБОРНА",
 "ЧЕЛОВЕК ИЗ БУХГАЛТЕРИИ",
 "ПОСЛЕДНИЙ ГРУЗ",
 "ДЕЛО ФИСКА",
 "СТАРЫЙ АРХИВ",
 "РАЗВЕДКА БАШНИ",
 "СЛУЖЕБНЫЙ ЭТАЖ",
 "КОРИДОР НАБЛЮДЕНИЯ",
 "НУЖНАЯ ДАТА",
 "ПОСЛЕДНЯЯ ЗАПИСЬ",
 "ЗАПИСЬ С ПОДЧИНЁННЫМ",
 "РАЗБИТОЕ ОКНО",
 "ДЕСЯТЫЙ ЭТАЖ",
 "ОН ПРЫГНУЛ СЛЕДОМ",
 "ПОГОНЯ ПО КРЫШАМ",
 "БУМАЖКА",
 "НАЖИМАЙ C!",
 "КИНГПИН",
 "ПОСЛЕДНИЙ ЗВОНОК",
 "ОН ТРЕСНУЛ, НО ДОЛЖЕН РАБОТАТЬ",
 "ИМПЕРИЯ БЕЗ КОРОЛЯ",
 "FISK END"
]

var main: Node
var player: CharacterBody2D
var mode: Mode = Mode.IDLE
var _active := false
var _restoring := false
var _episode_index := 0
var _line_index := 0
var _lines: Array = []
var _dialogue_resume := ""
var _archive_step := 0
var _archive_alarm := 0.0
var _archive_alarm_spawned := false
var _chase_timer := 0.0
var _fall_timer := 0.0
var _qte_timer := 0.0
var _qte_deadline_ms := 0
var _qte_dodge_timer := 0.0
var _qte_dodge_start := Vector2.ZERO
var _qte_dodge_finish := Vector2.ZERO
var _world_origin := 0.0
var _active_world: Node2D
var _boss: FiskBoss
var _disc: FiskEvidenceDisc
var _police_car: FiskPoliceArrival
var _paper_note: Node2D
var _witness: FiskWitness
var _guards: Array[Node2D] = []
var _cameras: Array[Node2D] = []
var _frozen_city_nodes: Array[Dictionary] = []
var _suspended_city_colliders: Array[Dictionary] = []
var _saved_player_position := Vector2(720.0, 580.0)
var _saved_camera_position := Vector2.ZERO
var _saved_camera_zoom := Vector2.ONE
var _saved_camera_limits := Vector4i.ZERO
var _saved_city_nodes_visible: Dictionary = {}
var _saved_sound_theme := "heroic_city"
var _web_line: Line2D
var _ui_panel: PanelContainer
var _speaker_label: Label
var _body_label: Label
var _episode_label: Label
var _prompt_label: Label
var _objective_label: Label
var _boss_panel: PanelContainer
var _boss_title: Label
var _boss_bar: ProgressBar
var _boss_phase_label: Label
var _last_boss_banter_phase := 0
var _fisk_security_banter_spoken := false
var _mission_interaction_done := false
var _police_arrived := false
var _disc_collected := false
var _ending_fisk_visual: FiskVisual
var _typewriter_progress := 0.0
var _typewriter_last_tick := 0
var _developer_suspended := false
var _developer_preview_mode := false
var _suppress_saved_resume := false


func suspend_for_developer_preview() -> Dictionary:
 if not _active or _developer_suspended:
  return {}
 var state: Dictionary = {"active": true, "process": is_processing(), "nodes": [], "ui": []}
 if mode == Mode.QTE:
  state["qte_remaining_ms"] = maxi(0, _qte_deadline_ms - Time.get_ticks_msec())
 var owned_nodes: Array = [
  _active_world, _boss, _disc, _police_car, _paper_note,
  _witness, _web_line, _ending_fisk_visual
 ]
 owned_nodes.append_array(_guards)
 owned_nodes.append_array(_cameras)
 var seen: Dictionary = {}
 for node in owned_nodes:
  if not is_instance_valid(node) or node.is_queued_for_deletion() or seen.has(node.get_instance_id()):
   continue
  seen[node.get_instance_id()] = true
  var entry: Dictionary = {
   "node": node,
   "process": node.is_processing(),
   "physics": node.is_physics_processing(),
   "input": node.is_processing_input(),
   "visible": node.visible if node is CanvasItem else true
  }
  state["nodes"].append(entry)
  if node is CanvasItem:
   (node as CanvasItem).visible = false
  node.set_process(false)
  node.set_physics_process(false)
  node.set_process_input(false)
 for node in [_ui_panel, _objective_label, _boss_panel]:
  if is_instance_valid(node) and node is CanvasItem:
   state["ui"].append({"node": node, "visible": (node as CanvasItem).visible})
   (node as CanvasItem).visible = false
 set_process(false)
 _developer_suspended = true
 return state


func resume_after_developer_preview(state: Dictionary) -> void:
 if not bool(state.get("active", false)):
  return
 for entry in state.get("nodes", []):
  var node_value: Variant = entry.get("node")
  if not is_instance_valid(node_value) or not node_value is Node:
   continue
  var node := node_value as Node
  if node.is_queued_for_deletion():
   continue
  if node is CanvasItem:
   (node as CanvasItem).visible = bool(entry.get("visible", true))
  node.set_process(bool(entry.get("process", false)))
  node.set_physics_process(bool(entry.get("physics", false)))
  node.set_process_input(bool(entry.get("input", false)))
 for entry in state.get("ui", []):
  var node_value: Variant = entry.get("node")
  if not is_instance_valid(node_value) or not node_value is CanvasItem:
   continue
  var node := node_value as CanvasItem
  node.visible = bool(entry.get("visible", true))
 if mode == Mode.QTE and state.has("qte_remaining_ms"):
  _qte_deadline_ms = Time.get_ticks_msec() + maxi(1, int(state["qte_remaining_ms"]))
 _developer_suspended = false
 set_process(bool(state.get("process", true)))


func owns_time_scale() -> bool:
 return _active and mode == Mode.QTE


func _ready() -> void:
 main = get_parent()
 set_process(true)


func start_campaign(resume_episode: int = -1, allow_completed: bool = false, force_fresh: bool = false) -> void:
 if _active or not is_instance_valid(main):
  return
 if bool(GameProgress.profile.get("fisk_end_completed", false)) and not allow_completed:
  return
 if not bool(main.get("_game_started")):
  return
 var saved_snapshot: Dictionary = {} if force_fresh else GameProgress.active_snapshot.duplicate(true)
 var is_resume := bool(saved_snapshot.get("fisk_end_active", false))
 if not is_resume:
  _fisk_security_banter_spoken = false
 var return_position := Vector2(
  float(saved_snapshot.get("fisk_end_return_x", -1.0)),
  float(saved_snapshot.get("fisk_end_return_y", -1.0))
 )
 var return_camera := Vector2(
  float(saved_snapshot.get("fisk_end_return_camera_x", -1.0)),
  float(saved_snapshot.get("fisk_end_return_camera_y", -1.0))
 )
 var return_zoom := Vector2(
  float(saved_snapshot.get("fisk_end_return_zoom_x", 1.0)),
  float(saved_snapshot.get("fisk_end_return_zoom_y", 1.0))
 )
 var return_limits: Array = saved_snapshot.get("fisk_end_return_limits", [])
 player = main.get("player") as CharacterBody2D
 if is_instance_valid(player):
  _saved_player_position = player.global_position
 _active = true
 mode = Mode.STORY
 _prepare_city()
 if is_resume and return_position.x >= 0.0 and return_position.y >= 0.0:
  _saved_player_position = return_position
  if return_camera.x >= 0.0 and return_camera.y >= 0.0:
   _saved_camera_position = return_camera
  _saved_camera_zoom = return_zoom
  if return_limits.size() == 4:
   _saved_camera_limits = Vector4i(
    int(return_limits[0]), int(return_limits[1]),
    int(return_limits[2]), int(return_limits[3])
   )
 _ensure_spider_man()
 player = main.get("player") as CharacterBody2D
 _create_hud()
 SoundFX.set_music_theme("kingpin")
 var saved_episode := resume_episode
 var resume_mode := "sequence"
 if is_resume:
  if saved_episode < 0:
   saved_episode = int(saved_snapshot.get("fisk_end_episode", 0))
  resume_mode = str(saved_snapshot.get("fisk_end_resume_mode", "sequence"))
 elif saved_episode < 0:
  saved_episode = 0
 if is_resume:
  _archive_step = clampi(int(saved_snapshot.get("fisk_end_archive_step", 0)), 0, 6)
  _restore_resume_world(resume_mode, saved_snapshot)
 _begin_episode(clampi(saved_episode, 0, 24), resume_mode)
 _save_checkpoint(_episode_index)


func debug_jump_to_episode(episode_index: int) -> bool:
  if episode_index < 0 or episode_index >= EPISODE_TITLES.size():
    return false
  # A selected F10 item is a sandbox. Always rebuild from a clean city
  # snapshot and suppress checkpoint writes so developer navigation cannot
  # overwrite the player's real Fisk End save.
  _developer_preview_mode = true
  if _active:
    _restore_city()
    _active = false
    mode = Mode.IDLE
    _developer_suspended = false
    for ui_node in [_ui_panel, _objective_label]:
      if is_instance_valid(ui_node):
        ui_node.queue_free()
    _ui_panel = null
    _objective_label = null
  if not _active:
    start_campaign(-1, true, true)
  if not _active or not is_instance_valid(player):
    _developer_preview_mode = false
    return false
  _prepare_debug_episode(episode_index)
  return _active and _episode_index == episode_index


func exit_debug_preview_to_city() -> bool:
  if not _developer_preview_mode:
    return false
  Engine.time_scale = 1.0
  _restore_city()
  _active = false
  mode = Mode.IDLE
  _developer_preview_mode = false
  _developer_suspended = false
  _suppress_saved_resume = true
  for ui_node in [_ui_panel, _objective_label]:
    if is_instance_valid(ui_node):
      ui_node.queue_free()
  _ui_panel = null
  _objective_label = null
  set_process(true)
  return true


func _prepare_debug_episode(episode_index: int) -> void:
  Engine.time_scale = 1.0
  _free_active_world()
  _remove_boss()
  _remove_disc()
  _hide_prepared_note()
  if is_instance_valid(_police_car):
    _police_car.queue_free()
  _police_car = null
  if is_instance_valid(_web_line):
    _web_line.queue_free()
  _web_line = null
  if is_instance_valid(_ending_fisk_visual):
    _ending_fisk_visual.queue_free()
    _ending_fisk_visual = null
  _witness = null
  _archive_step = 0
  _archive_alarm = 0.0
  _archive_alarm_spawned = false
  _chase_timer = 0.0
  _mission_interaction_done = false
  _police_arrived = false
  _disc_collected = false
  if is_instance_valid(player):
    player.set_cinematic_injured(false)
    player.set_symbiote_mode(false)
    player.velocity = Vector2.ZERO
    player.visible = true
    player.set_process(true)
    player.set_physics_process(true)
    player.set_process_input(true)

  if episode_index <= 4 or episode_index == 6:
    _begin_episode(episode_index, "sequence")
    return
  if episode_index == 5:
    _start_witness_mission()
    _begin_episode(5, "debug_witness")
    return
  if episode_index == 7:
    _begin_archive()
    _begin_episode(7, "debug_archive_intro")
    return
  if episode_index >= 8 and episode_index <= 13:
    _begin_archive()
    _archive_step = episode_index - 8
    _begin_episode(episode_index, "archive")
    return
  if episode_index == 17:
    # The F10 "rooftop chase" item is the playable chase itself, not the
    # post-chase dialogue that normally follows it.
    _episode_index = 17
    _start_rooftop_chase()
    return

  var resume_mode := ""
  var world_position := Vector2.ZERO
  if episode_index == 14:
    resume_mode = "after_disk"
    world_position = Vector2(ARCHIVE_ORIGIN + 3900.0, 600.0)
  elif episode_index == 15:
    resume_mode = "after_window"
    world_position = Vector2(ARCHIVE_ORIGIN + 205.0, 600.0)
  elif episode_index == 16:
    resume_mode = "after_landing"
    world_position = Vector2(ROOFTOP_ORIGIN + 470.0, 580.0)
  elif episode_index == 17:
    resume_mode = "after_chase"
    world_position = Vector2(ROOFTOP_ORIGIN + ROOFTOP_SAFE_FINISH_X, 580.0)
  elif episode_index == 18 or episode_index == 19:
    resume_mode = "after_paper"
    world_position = Vector2(ROOFTOP_ORIGIN + ROOFTOP_SAFE_FINISH_X, 580.0)
  elif episode_index == 20:
    resume_mode = "after_boss"
    world_position = Vector2(BOSS_ORIGIN + 560.0, 580.0)
  elif episode_index == 21:
    resume_mode = "after_police_call"
    world_position = Vector2(BOSS_ORIGIN + 560.0, 580.0)
  elif episode_index == 22:
    resume_mode = "after_disc_line"
    world_position = Vector2(BOSS_ORIGIN + 560.0, 580.0)
  elif episode_index == 23:
    resume_mode = "final_briefing"
    world_position = Vector2(FINAL_ORIGIN + 340.0, 580.0)
  elif episode_index == 24:
    resume_mode = "ending"
    world_position = Vector2(FINAL_ORIGIN + 340.0, 580.0)

  var debug_snapshot := {
    "position_x": world_position.x,
    "position_y": world_position.y,
    "fisk_end_archive_step": 5
  }
  _restore_resume_world(resume_mode, debug_snapshot)
  if episode_index == 15 and is_instance_valid(_active_world) and _active_world.has_method("break_window"):
    _active_world.call("break_window")
  if episode_index == 19:
    _begin_episode(19, "debug_qte")
  else:
    _begin_episode(episode_index, resume_mode)




func _process(delta: float) -> void:
 if not _active:
  if not _suppress_saved_resume:
   _check_resume_from_save()
  return
 if Input.is_action_just_pressed("pause_menu"):
  if is_instance_valid(main) and main.has_method("_open_pause_menu"):
   main.call("_open_pause_menu")
  return
 _update_camera(delta)
 match mode:
  Mode.STORY:
   _update_dialogue_typewriter(delta)
   if Input.is_action_just_pressed("confirm") or Input.is_action_just_pressed("jump"):
    if is_instance_valid(_body_label) and _body_label.visible_characters < _body_label.text.length():
     _body_label.visible_characters = _body_label.text.length()
    else:
     _advance_dialogue()
  Mode.WITNESS_MISSION:
   _process_witness_mission()
  Mode.ARCHIVE:
   _process_archive(delta)
  Mode.WINDOW_ESCAPE:
   _process_window_escape()
  Mode.FALLING:
   _process_fall(delta)
  Mode.ROOFTOP_CHASE:
   _process_rooftop_chase(delta)
  Mode.QTE:
   _process_qte(delta)
  Mode.QTE_DODGE:
   _process_qte_dodge(delta)
  Mode.BOSS:
   _process_boss()
  Mode.POLICE_PICKUP:
   _process_police_pickup()
  Mode.FINAL_MISSION:
   _process_final_mission()
  Mode.COMPLETE:
   pass


func _restore_resume_world(resume_mode: String, snapshot: Dictionary) -> void:
 var saved_position := Vector2(
  float(snapshot.get("position_x", _saved_player_position.x)),
  float(snapshot.get("position_y", _saved_player_position.y))
 )
 match resume_mode:
  "archive":
   _begin_archive()
   _archive_step = clampi(int(snapshot.get("fisk_end_archive_step", 0)), 0, 6)
   if is_instance_valid(player):
    player.global_position = _migrate_legacy_archive_position(saved_position)
   if _archive_step == 5 and is_instance_valid(_active_world) and _active_world.has_method("show_recording"):
    _active_world.call("show_recording", 1)
   elif _archive_step == 6 and is_instance_valid(_active_world) and _active_world.has_method("show_recording"):
    _active_world.call("show_recording", 2)
  "after_disk", "after_window":
   _begin_world(ArchiveOpenWorldScene, ARCHIVE_ORIGIN, Vector2(340.0, 600.0), ARCHIVE_WORLD_WIDTH)
   if is_instance_valid(player):
    player.global_position = _migrate_legacy_archive_position(saved_position)
   _spawn_carried_archive_disc()
   _spawn_pursuing_fisk(Vector2(ARCHIVE_ORIGIN + 4940.0, 600.0))
   _boss.set_physics_process(false)
  "after_landing", "landing", "after_chase", "after_paper":
   _begin_world(RooftopScene, ROOFTOP_ORIGIN, Vector2(470.0, 580.0), 7200)
   if is_instance_valid(player):
    player.global_position = saved_position
   var boss_position := player.global_position + Vector2(-330.0, -30.0)
   if resume_mode == "after_chase" or resume_mode == "after_paper":
    boss_position = player.global_position + Vector2(220.0, -5.0)
   _spawn_pursuing_fisk(boss_position)
  "after_boss", "after_police_call", "after_disc_line":
   _begin_world(BossArenaScene, BOSS_ORIGIN, Vector2(560.0, 580.0), 2640)
   if is_instance_valid(player):
    player.global_position = saved_position
    player.set_cinematic_injured(true)
   _spawn_defeated_fisk(player.global_position + Vector2(240.0, 0.0))
   _spawn_cracked_disc_and_police()
  "final_briefing", "ending":
   _begin_world(ArchiveScene, FINAL_ORIGIN, Vector2(340.0, 580.0), 2600)
   if is_instance_valid(player):
    player.global_position = saved_position
   if resume_mode == "ending":
    _witness = WitnessScene.instantiate() as FiskWitness
    _witness.global_position = player.global_position + Vector2(300.0, 0.0)
    _witness.rescued = true
    main.add_child(_witness)
  _:
   pass

func _spawn_carried_archive_disc() -> void:
 if not is_instance_valid(player):
  return
 _remove_disc()
 _disc = DiscScene.instantiate() as FiskEvidenceDisc
 player.add_child(_disc)
 _disc.position = Vector2(38.0, -114.0)
 _disc_collected = true


func _spawn_pursuing_fisk(position: Vector2) -> void:
 if is_instance_valid(_boss):
  _boss.queue_free()
 _boss = BossScene.instantiate() as FiskBoss
 main.add_child(_boss)
 _boss.global_position = position
 _boss.start_pursuit(player)


func _spawn_defeated_fisk(position: Vector2) -> void:
 if is_instance_valid(_boss):
  _boss.queue_free()
 _boss = BossScene.instantiate() as FiskBoss
 main.add_child(_boss)
 _boss.global_position = position
 _boss.begin_boss_fight(player, main)
 _boss.take_hit(9999, Vector2.ZERO, true)


func _spawn_cracked_disc_and_police() -> void:
 if not is_instance_valid(player):
  return
 _remove_disc()
 _disc = DiscScene.instantiate() as FiskEvidenceDisc
 _disc.global_position = player.global_position + Vector2(104.0, -70.0)
 _disc.set_cracked(true)
 main.add_child(_disc)
 if is_instance_valid(_police_car):
  _police_car.queue_free()
 _police_car = PoliceArrivalScene.instantiate() as FiskPoliceArrival
 _police_car.global_position = player.global_position + Vector2(820.0, 0.0)
 main.add_child(_police_car)
 _police_car.arrive(player.global_position.x + 820.0, player.global_position.x + 210.0)

func _check_resume_from_save() -> void:
 if not is_instance_valid(main) or _active:
  return
 if not bool(main.get("_game_started")):
  return
 if bool(GameProgress.profile.get("fisk_end_completed", false)):
  return
 if bool(main.get("_act_eight_active")) and bool(GameProgress.active_snapshot.get("fisk_end_active", false)):
  start_campaign(int(GameProgress.active_snapshot.get("fisk_end_episode", 0)))
  return
 if bool(main.get("_act_seven_campaign_complete")) and bool(main.get("_open_world_active")):
  start_campaign()

func _ensure_spider_man() -> void:
 var current := main.get("player") as CharacterBody2D
 if not is_instance_valid(current):
  return
 if str(main.get("current_hero_id")) != "spider_man":
  var hp_ratio := float(current.get("hp")) / float(maxi(1, int(current.get("max_hp"))))
  main.call(
   "_spawn_hero",
   "spider_man",
   current.global_position,
   hp_ratio,
   int(current.get("hype")),
   int(current.get("focus")),
   float(current.get("focus_boost_timer"))
  )
 player = main.get("player") as CharacterBody2D
 if is_instance_valid(player):
  player.set_symbiote_mode(false)
  player.velocity = Vector2.ZERO


func _prepare_city() -> void:
 main.set("_act_eight_active", true)
 main.set("_act_eight_world_active", false)
 if is_instance_valid(player):
  _saved_player_position = player.global_position
 var camera := main.get_node_or_null("Camera2D") as Camera2D
 if is_instance_valid(camera):
  _saved_camera_position = camera.global_position
  _saved_camera_zoom = camera.zoom
  _saved_camera_limits = Vector4i(camera.limit_left, camera.limit_top, camera.limit_right, camera.limit_bottom)
 # Save the real city presentation. Keep it visible for the Act VIII opening
 # and hide it only when the player enters a dedicated setpiece world.
 var street := main.get_node_or_null("StreetArt") as CanvasItem
 if is_instance_valid(street):
  _saved_city_nodes_visible["StreetArt"] = street.visible
 for node_path in ["PizzaSign", "TaxiPlatform", "DumpsterPlatform"]:
  var node := main.get_node_or_null(node_path)
  if is_instance_valid(node) and node is CanvasItem:
   _saved_city_nodes_visible[node_path] = (node as CanvasItem).visible
  if is_instance_valid(node) and node is CollisionObject2D:
   var collision := node as CollisionObject2D
   _saved_city_nodes_visible[node_path + "_layer"] = collision.collision_layer
   _saved_city_nodes_visible[node_path + "_mask"] = collision.collision_mask
 for collision_path in ["TaxiPlatform/TaxiShape", "DumpsterPlatform/DumpsterShape"]:
  var shape := main.get_node_or_null(collision_path) as CollisionShape2D
  if is_instance_valid(shape):
   _saved_city_nodes_visible[collision_path + "_disabled"] = shape.disabled
 _freeze_city_groups()
 if is_instance_valid(main.get("_city_events")):
  var events: Node = main.get("_city_events")
  if events.has_method("set_enabled"):
   events.set_enabled(false)
 var hud := main.get_node_or_null("HUD") as CanvasLayer
 if is_instance_valid(hud):
  hud.visible = true
 for path in ["HUD/TopLeft", "HUD/TopRight", "HUD/TopCenter", "HUD/ControlsHint"]:
  var control := main.get_node_or_null(path) as CanvasItem
  if is_instance_valid(control):
   control.visible = path != "HUD/TopCenter"
 if is_instance_valid(player):
  player.visible = true
  player.set_process(true)
  player.set_physics_process(true)
  player.set_process_input(true)


func _hide_city_for_isolated_world() -> void:
 main.set("_act_eight_world_active", true)
 var street := main.get_node_or_null("StreetArt") as CanvasItem
 if is_instance_valid(street):
  street.visible = false
 for node_path in ["PizzaSign", "TaxiPlatform", "DumpsterPlatform"]:
  var node := main.get_node_or_null(node_path)
  if is_instance_valid(node) and node is CanvasItem:
   (node as CanvasItem).visible = false
  if is_instance_valid(node) and node is CollisionObject2D:
   var collision := node as CollisionObject2D
   collision.collision_layer = 0
   collision.collision_mask = 0
 for collision_path in ["TaxiPlatform/TaxiShape", "DumpsterPlatform/DumpsterShape"]:
  var shape := main.get_node_or_null(collision_path) as CollisionShape2D
  if is_instance_valid(shape):
   shape.set_deferred("disabled", true)


func _freeze_city_groups() -> void:
 _frozen_city_nodes.clear()
 var seen: Dictionary = {}
 for group_name in ["enemies", "enemy_projectiles"]:
  for node in get_tree().get_nodes_in_group(group_name):
   if not is_instance_valid(node) or node == player or seen.has(node.get_instance_id()):
    continue
   seen[node.get_instance_id()] = true
   var state: Dictionary = {
    "node": node,
    "process": node.is_processing(),
    "physics": node.is_physics_processing(),
    "input": node.is_processing_input(),
    "visible": (node as CanvasItem).visible if node is CanvasItem else true,
    "layer": (node as CollisionObject2D).collision_layer if node is CollisionObject2D else 0,
    "mask": (node as CollisionObject2D).collision_mask if node is CollisionObject2D else 0,
    "enemy": node.is_in_group("enemies"),
    "props": node.is_in_group("props")
   }
   _frozen_city_nodes.append(state)
   node.set_process(false)
   node.set_physics_process(false)
   node.set_process_input(false)
   if node is CanvasItem:
    (node as CanvasItem).visible = false
   if node is CollisionObject2D:
    (node as CollisionObject2D).collision_layer = 0
    (node as CollisionObject2D).collision_mask = 0
   node.remove_from_group("enemies")
   node.remove_from_group("props")


func _suspend_city_collisions() -> void:
 if not _suspended_city_colliders.is_empty() or not is_instance_valid(main):
  return
 var pending: Array[Node] = [main]
 while not pending.is_empty():
  var node: Node = pending.pop_back()
  if not is_instance_valid(node) or node.is_queued_for_deletion() or node == player:
   continue
  if node is StaticBody2D or node is AnimatableBody2D or node is Area2D:
   var collider := node as CollisionObject2D
   _suspended_city_colliders.append({
    "node": collider,
    "layer": collider.collision_layer,
    "mask": collider.collision_mask
   })
   collider.collision_layer = 0
   collider.collision_mask = 0
  for child in node.get_children():
   pending.append(child)


func _migrate_legacy_archive_position(saved_position: Vector2) -> Vector2:
 var migrated := saved_position
 # Old Act VIII checkpoints used x=6200..8800 for the narrow archive.
 # Move those saves into the equivalent place in the new map.
 if migrated.x >= LEGACY_ARCHIVE_ORIGIN - 100.0 and migrated.x <= LEGACY_ARCHIVE_ORIGIN + 3000.0:
  migrated.x = ARCHIVE_ORIGIN + (migrated.x - LEGACY_ARCHIVE_ORIGIN)
 if migrated.y < 560.0 or migrated.y > 650.0:
  migrated.y = 600.0
 return migrated


func _restore_city() -> void:
 if _restoring:
  return
 _restoring = true
 _hide_prepared_note()
 _free_active_world()
 for state in _suspended_city_colliders:
  var collider_value: Variant = state.get("node")
  if not is_instance_valid(collider_value):
   continue
  if not collider_value is CollisionObject2D:
   continue
  var collider := collider_value as CollisionObject2D
  collider.collision_layer = int(state.get("layer", 0))
  collider.collision_mask = int(state.get("mask", 0))
 _suspended_city_colliders.clear()
 _remove_boss()
 _remove_disc()
 if is_instance_valid(_police_car):
  _police_car.queue_free()
 _police_car = null
 if is_instance_valid(_web_line):
  _web_line.queue_free()
 _web_line = null
 for state in _frozen_city_nodes:
  var node_value: Variant = state.get("node")
  if not is_instance_valid(node_value):
   continue
  if not node_value is Node:
   continue
  var node := node_value as Node
  node.set_process(bool(state.get("process", false)))
  node.set_physics_process(bool(state.get("physics", false)))
  node.set_process_input(bool(state.get("input", false)))
  if node is CanvasItem:
   (node as CanvasItem).visible = bool(state.get("visible", true))
  if node is CollisionObject2D:
   (node as CollisionObject2D).collision_layer = int(state.get("layer", 0))
   (node as CollisionObject2D).collision_mask = int(state.get("mask", 0))
  if bool(state.get("enemy", false)):
   node.add_to_group("enemies")
   if node.has_method("set_target_player"):
    node.call("set_target_player", player)
   elif node.get("target_player") != null:
    node.set("target_player", player)
  if bool(state.get("props", false)):
   node.add_to_group("props")
 _frozen_city_nodes.clear()
 var street := main.get_node_or_null("StreetArt") as CanvasItem
 if is_instance_valid(street):
  street.visible = bool(_saved_city_nodes_visible.get("StreetArt", true))
 for node_path in ["PizzaSign", "TaxiPlatform", "DumpsterPlatform"]:
  var node := main.get_node_or_null(node_path)
  if is_instance_valid(node) and node is CanvasItem:
   (node as CanvasItem).visible = bool(_saved_city_nodes_visible.get(node_path, true))
  if is_instance_valid(node) and node is CollisionObject2D:
   var collision := node as CollisionObject2D
   collision.collision_layer = int(_saved_city_nodes_visible.get(node_path + "_layer", collision.collision_layer))
   collision.collision_mask = int(_saved_city_nodes_visible.get(node_path + "_mask", collision.collision_mask))
 for collision_path in ["TaxiPlatform/TaxiShape", "DumpsterPlatform/DumpsterShape"]:
  var shape := main.get_node_or_null(collision_path) as CollisionShape2D
  if is_instance_valid(shape):
   shape.set_deferred("disabled", bool(_saved_city_nodes_visible.get(collision_path + "_disabled", false)))
 var camera := main.get_node_or_null("Camera2D") as Camera2D
 if is_instance_valid(camera):
  camera.zoom = _saved_camera_zoom
  camera.limit_left = _saved_camera_limits.x
  camera.limit_top = _saved_camera_limits.y
  camera.limit_right = _saved_camera_limits.z
  camera.limit_bottom = _saved_camera_limits.w
  camera.global_position = _saved_camera_position
  camera.reset_smoothing()
 if is_instance_valid(player):
  player.global_position = _saved_player_position
  player.velocity = Vector2.ZERO
  player.visible = true
  player.set_process(true)
  player.set_physics_process(true)
  player.set_process_input(true)
  player.modulate = Color.WHITE
  if player.has_method("set_cinematic_injured"):
   player.set_cinematic_injured(false)
 var events: Node = main.get("_city_events")
 if is_instance_valid(events):
  events.player = player
  if events.has_method("set_enabled"):
   events.set_enabled(true)
 main.set("_act_eight_world_active", false)
 main.set("_act_eight_active", false)
 main.set("_act_seven_campaign_complete", true)
 _restoring = false

func _free_active_world() -> void:
 for camera in _cameras:
  if is_instance_valid(camera):
   camera.queue_free()
 _cameras.clear()
 _clear_mission_guards()
 if is_instance_valid(_active_world):
  _active_world.queue_free()
 _active_world = null
 if is_instance_valid(_witness):
  _witness.queue_free()
 _witness = null

func _remove_boss() -> void:
 if is_instance_valid(_boss):
  _boss.queue_free()
 _boss = null
 if is_instance_valid(_boss_panel):
  _boss_panel.queue_free()
 _boss_panel = null


func _remove_disc() -> void:
 if is_instance_valid(_disc):
  _disc.queue_free()
 _disc = null


func _begin_world(scene: PackedScene, origin_x: float, start_position: Vector2, width: int) -> void:
 _hide_city_for_isolated_world()
 _free_active_world()
 _suspend_city_collisions()
 _world_origin = origin_x
 _active_world = scene.instantiate() as Node2D
 _active_world.name = "FiskEndWorld_%d" % int(origin_x)
 _active_world.global_position = Vector2(origin_x, 0.0)
 main.add_child(_active_world)
 var camera := main.get_node_or_null("Camera2D") as Camera2D
 if is_instance_valid(camera):
  camera.limit_left = int(origin_x - 120.0)
  camera.limit_top = 0
  camera.limit_right = int(origin_x + float(width) + 120.0)
  camera.limit_bottom = 720
  camera.zoom = Vector2.ONE
  camera.global_position = Vector2(origin_x + start_position.x, 470.0)
  camera.reset_smoothing()
 if is_instance_valid(player):
  player.global_position = Vector2(origin_x + start_position.x, start_position.y)
  player.velocity = Vector2.ZERO
  player.visible = true
  player.set_process(true)
  player.set_physics_process(true)
  player.set_process_input(true)
  player.set_symbiote_mode(false)
  if player.has_method("prepare_for_isolated_world"):
   player.call("prepare_for_isolated_world")


func _update_camera(delta: float) -> void:
 if not _active or not is_instance_valid(player):
  return
 var camera := main.get_node_or_null("Camera2D") as Camera2D
 if not is_instance_valid(camera):
  return
 var look_x := player.global_position.x
 if is_instance_valid(_boss) and mode == Mode.BOSS:
  look_x = lerpf(player.global_position.x, _boss.global_position.x, 0.50)
 var target := Vector2(look_x, clampf(player.global_position.y - 105.0, 250.0, 460.0))
 camera.global_position = camera.global_position.lerp(target, clampf(delta * 7.5, 0.0, 1.0))


func _create_hud() -> void:
 var hud := main.get_node_or_null("HUD") as CanvasLayer
 if not is_instance_valid(hud):
  return
 if is_instance_valid(_ui_panel):
  _ui_panel.queue_free()
 _ui_panel = PanelContainer.new()
 _ui_panel.name = "FiskEndDialogue"
 _ui_panel.anchor_left = 0.0
 _ui_panel.anchor_right = 1.0
 _ui_panel.anchor_top = 1.0
 _ui_panel.anchor_bottom = 1.0
 _ui_panel.offset_left = 28.0
 _ui_panel.offset_right = -28.0
 _ui_panel.offset_top = -170.0
 _ui_panel.offset_bottom = -14.0
 var style := StyleBoxFlat.new()
 style.bg_color = Color(0.018, 0.03, 0.058, 0.96)
 style.border_color = Color(0.9, 0.22, 0.18, 0.96)
 style.set_border_width_all(2)
 style.set_corner_radius_all(0)
 style.content_margin_left = 24.0
 style.content_margin_right = 24.0
 style.content_margin_top = 16.0
 style.content_margin_bottom = 14.0
 _ui_panel.add_theme_stylebox_override("panel", style)
 hud.add_child(_ui_panel)
 var column := VBoxContainer.new()
 column.add_theme_constant_override("separation", 6)
 _ui_panel.add_child(column)
 var dialogue_rule := ColorRect.new()
 dialogue_rule.name = "DialogueRedRule"
 dialogue_rule.custom_minimum_size = Vector2(0.0, 5.0)
 dialogue_rule.color = Color(0.9, 0.22, 0.18, 0.96)
 column.add_child(dialogue_rule)
 _episode_label = Label.new()
 _episode_label.add_theme_font_size_override("font_size", 15)
 _episode_label.add_theme_color_override("font_color", Color(0.88, 0.70, 0.43))
 column.add_child(_episode_label)
 _speaker_label = Label.new()
 _speaker_label.add_theme_font_size_override("font_size", 18)
 _speaker_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.28))
 _speaker_label.add_theme_color_override("font_outline_color", Color.BLACK)
 _speaker_label.add_theme_constant_override("outline_size", 4)
 column.add_child(_speaker_label)
 _body_label = Label.new()
 _body_label.add_theme_font_size_override("font_size", 21)
 _body_label.add_theme_color_override("font_color", Color(0.94, 0.96, 1.0))
 _body_label.add_theme_color_override("font_outline_color", Color.BLACK)
 _body_label.add_theme_constant_override("outline_size", 2)
 _body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 _body_label.custom_minimum_size = Vector2(0.0, 72.0)
 column.add_child(_body_label)
 _prompt_label = Label.new()
 _prompt_label.add_theme_font_size_override("font_size", 13)
 _prompt_label.add_theme_color_override("font_color", Color(0.73, 0.78, 0.84))
 _prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
 column.add_child(_prompt_label)
 _objective_label = Label.new()
 _objective_label.name = "FiskEndObjective"
 _objective_label.anchor_left = 0.5
 _objective_label.anchor_right = 0.5
 _objective_label.anchor_top = 0.12
 _objective_label.anchor_bottom = 0.12
 _objective_label.offset_left = -430.0
 _objective_label.offset_right = 430.0
 _objective_label.offset_top = 0.0
 _objective_label.offset_bottom = 52.0
 _objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 _objective_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 _objective_label.add_theme_font_size_override("font_size", 19)
 _objective_label.add_theme_color_override("font_color", Color(0.97, 0.85, 0.58))
 _objective_label.add_theme_color_override("font_outline_color", Color(0.01, 0.015, 0.03))
 _objective_label.add_theme_constant_override("outline_size", 5)
 _objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 hud.add_child(_objective_label)
 _objective_label.visible = false


func _show_objective(text: String) -> void:
 if is_instance_valid(_ui_panel):
  _ui_panel.visible = false
 if is_instance_valid(_objective_label):
  _objective_label.text = text
  _objective_label.visible = true
 if is_instance_valid(main):
  var hint := main.get_node_or_null("HUD/ControlsHint") as Label
  if is_instance_valid(hint):
   hint.text = "A/D — БЕГ  |  SPACE — ПРЫЖОК  |  J — КОМБО  |  K / ПКМ — ПАУТИНА  |  G — ВЗАИМОДЕЙСТВИЕ"


func _show_prepared_note() -> void:
 if not is_instance_valid(player) or is_instance_valid(_paper_note):
  return
 _paper_note = FiskNoteScript.new()
 _paper_note.name = "PeterPreparedFiskNote"
 player.add_child(_paper_note)


func _hide_prepared_note() -> void:
 if is_instance_valid(_paper_note):
  _paper_note.queue_free()
 _paper_note = null


func _begin_episode(index: int, resume_mode: String = "sequence") -> void:
 _episode_index = clampi(index, 0, 24)
 if _episode_index == 18:
  _show_prepared_note()
  if is_instance_valid(_boss) and is_instance_valid(player):
   _boss.hold_for_note_standoff(player, FISK_NOTE_STANDOFF_DISTANCE)
 else:
  _hide_prepared_note()
 _line_index = 0
 _lines = _episode_lines(_episode_index)
 _dialogue_resume = resume_mode
 mode = Mode.STORY
 _freeze_player()
 if is_instance_valid(_objective_label):
  _objective_label.visible = false
 if is_instance_valid(_ui_panel):
  _ui_panel.visible = true
 if is_instance_valid(_episode_label):
  _episode_label.text = "АКТ VIII  •  ЭПИЗОД %02d / 25  •  %s" % [_episode_index + 1, EPISODE_TITLES[_episode_index]]
 if _episode_index == 12 and is_instance_valid(_active_world) and _active_world.has_method("show_recording"):
  _active_world.call("show_recording", 1)
 elif _episode_index == 13 and is_instance_valid(_active_world) and _active_world.has_method("show_recording"):
  _active_world.call("show_recording", 2)
 _show_dialogue_line()
 _save_checkpoint(_episode_index)

func _show_dialogue_line() -> void:
 if not is_instance_valid(_body_label):
  return
 if _line_index < 0 or _line_index >= _lines.size():
  return
 var line: Dictionary = _lines[_line_index]
 _speaker_label.text = str(line.get("speaker", "ЧЕЛОВЕК-ПАУК"))
 _body_label.text = str(line.get("text", ""))
 _body_label.visible_characters = 0
 _typewriter_progress = 0.0
 _typewriter_last_tick = 0
 _prompt_label.text = "ENTER — ПРОДОЛЖИТЬ"


func _update_dialogue_typewriter(delta: float) -> void:
 if not is_instance_valid(_body_label):
  return
 var total := _body_label.text.length()
 if total <= 0 or _body_label.visible_characters >= total:
  return
 _typewriter_progress = minf(float(total), _typewriter_progress + delta * 43.0)
 var target := int(_typewriter_progress)
 if target > maxi(0, _body_label.visible_characters):
  _body_label.visible_characters = target
  if target >= _typewriter_last_tick + 3:
   SoundFX.play_story_sfx("dialogue_tick", 0.04, -24.0)
   _typewriter_last_tick = target


func _advance_dialogue() -> void:
 _line_index += 1
 if _line_index < _lines.size():
  _show_dialogue_line()
  return
 var resume := _dialogue_resume
 _dialogue_resume = ""
 if is_instance_valid(_ui_panel):
  _ui_panel.visible = false
 if is_instance_valid(player):
  player.visible = true
  player.set_process(true)
  player.set_physics_process(true)
  player.set_process_input(true)
 match resume:
  "debug_archive_intro":
   mode = Mode.ARCHIVE
   _archive_step = 0
   _update_archive_objective()
  "debug_witness":
   mode = Mode.WITNESS_MISSION
   _show_objective("ЗАЩИТИ ЛИНУ ОРТИС  •  НЕ ДАЙ ОХРАНЕ ЕЁ СХВАТИТЬ")
  "debug_qte":
   _begin_qte()
  "archive":
   _archive_step += 1
   mode = Mode.ARCHIVE
   _update_archive_objective()
  "after_disk":
   _start_window_escape()
  "after_window":
   _start_fall_sequence()
  "after_landing":
   _start_rooftop_chase()
  "after_chase":
   _begin_episode(18, "after_paper")
  "after_paper":
   _begin_qte()
  "after_boss":
   _begin_episode(21, "after_police_call")
  "after_police_call":
   _begin_episode(22, "after_disc_line")
  "after_disc_line":
   mode = Mode.POLICE_PICKUP
   _show_objective("DVD ПОВРЕЖДЁН. ПОДОЙДИ К НОСИТЕЛЮ И НАЖМИ G — ПЕРЕДАТЬ ПОЛИЦИИ")
  "after_arrest":
   _begin_episode(23, "final_briefing")
  "final_briefing":
   _start_final_mission()
  "after_final_mission":
   _begin_episode(24, "ending")
  "ending":
   _complete_campaign()
  "sequence":
   _continue_story_sequence()
  "landing":
   _start_rooftop_chase()
  _:
   _continue_story_sequence()

func _continue_story_sequence() -> void:
 match _episode_index:
  0, 1, 2, 3, 4, 6:
   _begin_episode(_episode_index + 1, "sequence")
  5:
   _start_witness_mission()
  7:
   _begin_archive()
  14:
   _start_fall_sequence()
  15:
   _begin_episode(16, "landing")
  16:
   _start_rooftop_chase()
  19:
   _start_boss_fight()
  20:
   _begin_episode(21, "after_police_call")
  22:
   _begin_episode(24, "ending")
  23:
   _begin_episode(24, "ending")
  24:
   _complete_campaign()
  _:
   _begin_episode(mini(24, _episode_index + 1), "sequence")


func _episode_lines(index: int) -> Array:
 match index:
  0:
   return [
    {"speaker":"ПИТЕР ПАРКЕР","text":"Скорпион в тюрьме, охранная сеть Фиска раскрыта. Кажется, город наконец может выдохнуть."},
    {"speaker":"ГАРРИ ОСБОРН","text":"Только его контракты исчезают, а сам Фиск продолжает появляться на телевидении. Он уже называет себя пострадавшей стороной."},
    {"speaker":"ПИТЕР ПАРКЕР","text":"Потрясающе. Человек, который построил пожар, теперь продаёт огнетушители."}
   ]
  1:
   return [
    {"speaker":"УИЛСОН ФИСК — ТРАНСЛЯЦИЯ","text":"Я всегда действовал в интересах Нью-Йорка. Если отдельные подрядчики нарушили закон, они ответят за это самостоятельно."},
    {"speaker":"ПИТЕР ПАРКЕР","text":"Он даже не пытается выглядеть виноватым. И, что хуже, половина города ему верит."}
   ]
  2:
   return [
    {"speaker":"ГАРРИ ОСБОРН","text":"Счета, контракты и компании разделены. Каждая операция выглядит законной, а конечные владельцы скрыты за посредниками."},
    {"speaker":"ПИТЕР ПАРКЕР","text":"Нужна не ещё одна бумага. Нужно показать, что все эти решения сходятся к одному человеку."}
   ]
  3:
   return [
    {"speaker":"НОРМАН ОСБОРН","text":"Я подписывал документы, которые открывали Фиску доступ к городским проектам. Это была моя ошибка, и я не собираюсь от неё отмахиваться."},
    {"speaker":"ГАРРИ ОСБОРН","text":"Ты знал, что он делает с этими проектами?"},
    {"speaker":"НОРМАН ОСБОРН","text":"Нет. Я не знал о его преступной сети. Но я должен был проверить, кому доверяю."},
    {"speaker":"ПИТЕР ПАРКЕР","text":"Сейчас нам нужны доказательства против Фиска. Остальное разберём отдельно."}
   ]
  4:
   return [
    {"speaker":"ГАРРИ ОСБОРН","text":"Лина Ортис. Бывший финансовый контролёр подрядчика Fisk City Protection. Она сверяла счета на оборудование и обслуживание систем наблюдения."},
    {"speaker":"ГАРРИ ОСБОРН","text":"Лина обнаружила, что разные компании выставляли счета за одну и ту же поставку. В документах повторялся закрытый код согласования."},
    {"speaker":"ПИТЕР ПАРКЕР","text":"И она сохранила копии?"},
    {"speaker":"ГАРРИ ОСБОРН","text":"Да. После того как её запрос исчез из внутреннего аудита, она поняла, что её могут сделать крайней. Она согласилась встретиться, но боится Фиска."}
   ]
  5:
   return [
    {"speaker":"ЛИНА ОРТИС","text":"Я не знала, что это деньги Фиска. Я видела только счета. Когда спросила, почему одна поставка оплачена трижды, мне велели закрыть вопрос."},
    {"speaker":"ПИТЕР ПАРКЕР","text":"Ты сохранила документы, потому что понимала, что тебя могут обвинить."},
    {"speaker":"ЛИНА ОРТИС","text":"Потому что подпись внизу моя. Если я молчу, виноватой останусь я, а они продолжат."},
    {"speaker":"ПИТЕР ПАРКЕР","text":"Ты больше не одна. Я не позволю им тебя запугать."},
    {"speaker":"ГАРРИ ОСБОРН","text":"Люди Фиска нашли место встречи. Пит, охрана уже рядом!"}
   ]
  6:
   return [
    {"speaker":"ЛИНА ОРТИС","text":"Спасибо. Я боялась, что вы просто заберёте документы и исчезнете."},
    {"speaker":"ПИТЕР ПАРКЕР","text":"Я обещал защитить тебя, а не только бумаги."},
    {"speaker":"ЛИНА ОРТИС","text":"Здесь второй журнал. Его отправляли на склад оборудования каждый раз, когда меняли маршруты охраны. Он поможет найти действующий узел сети."},
    {"speaker":"ГАРРИ ОСБОРН","text":"Платёжные документы дают общий код, а журнал поставок — адрес последней базы. Это то, что нам нужно."}
   ]
  7:
   return [
    {"speaker":"ГАРРИ ОСБОРН","text":"Я сопоставил счета с контрактами из дела Скорпиона. Есть совпадение: закрытый архив наблюдения в главной башне Фиска."},
    {"speaker":"ПИТЕР ПАРКЕР","text":"Там могут храниться записи, которые он не отправлял в центральную систему."},
    {"speaker":"ГАРРИ ОСБОРН","text":"Сервер использует локальный архивный привод. Если найдёшь нужную дату, забери оригинальный диск. И не дай охране понять, что ты там был."}
   ]
  8:
   return [
    {"speaker":"ПИТЕР ПАРКЕР","text":"Служебный этаж. Камеры смотрят в разные стороны, охрана ходит по кругу. Мне нужен путь к терминалу."},
    {"speaker":"ГАРРИ ОСБОРН","text":"Помни: у Фиска здесь не хранятся признания. Ищи обычный архивный носитель, а не папку с надписью «преступления»."}
   ]
  9:
   return [
    {"speaker":"ПИТЕР ПАРКЕР","text":"Система наблюдения автономна. Записи разбиты по камерам, и нужный фрагмент придётся найти вручную."},
    {"speaker":"ГАРРИ ОСБОРН","text":"Выбери локальный сервер, затем найди дату встречи со Скорпионом. Если камера смотрит прямо на тебя — отключи её паутиной."}
   ]
  10:
   return [
    {"speaker":"ПИТЕР ПАРКЕР","text":"Одна и та же ночь, несколько камер. Гарган был здесь до того, как я отправил его в участок."},
    {"speaker":"ГАРРИ ОСБОРН","text":"Сверь журнал доступа с датой его задания. На записи должно быть видно, кто отдавал распоряжения."}
   ]
  11:
   return [
    {"speaker":"ПИТЕР ПАРКЕР","text":"Нашёл нужную дату. Кабинет Фиска, камера номер четыре."},
    {"speaker":"ГАРРИ ОСБОРН","text":"Сохрани оригинальный поток. Не делай выводов по одному кадру."}
   ]
  12:
   return [
    {"speaker":"ПИТЕР ПАРКЕР","text":"Вот он. Фиск разговаривает со Скорпионом. Гарган докладывает о проваленном задании."},
    {"speaker":"СКОРПИОН — ЗАПИСЬ","text":"Паук вмешался. Цель не доставлена. Мои люди потеряли объект."},
    {"speaker":"ФИСК — ЗАПИСЬ","text":"Мне не нужен отчёт об оправданиях. Мне нужен результат."},
    {"speaker":"ПИТЕР ПАРКЕР","text":"Прокрутите дальше... Кто-то входит в кабинет."}
   ]
  13:
   return [
    {"speaker":"ПОДЧИНЁННЫЙ ФИСКА — ЗАПИСЬ","text":"Мистер Фиск, внутренний аудит заметил переводы. Если эти сведения выйдут наружу, нас всех свяжут с операциями."},
    {"speaker":"ФИСК — ЗАПИСЬ","text":"Тогда проблема не должна выйти из этой комнаты."},
    {"speaker":"ПИТЕР ПАРКЕР","text":"Он убил его. Прямо перед Скорпионом. Теперь я понимаю, почему Фиск хранил этот фрагмент отдельно."},
    {"speaker":"ГАРРИ ОСБОРН","text":"Это оригинальная запись. Забирай диск — но готовься, система заметит извлечение."}
   ]
  14:
   return [
    {"speaker":"ФИСК","text":"Оставь диск."},
    {"speaker":"ПИТЕР ПАРКЕР","text":"Обычно я говорю «привет», но ты сразу перешёл к делу."},
    {"speaker":"ФИСК","text":"Ты не уйдёшь отсюда."},
    {"speaker":"ПИТЕР ПАРКЕР","text":"Слушай, я бы остался, но у меня назначена встреча с окном."}
   ]
  15:
   return [
    {"speaker":"ПИТЕР ПАРКЕР","text":"ДЕСЯТЫЙ ЭТАЖ! Отлично. Я всегда хотел проверить, насколько хорошо держится стекло."},
    {"speaker":"ГАРРИ ОСБОРН","text":"ПИТЕР, ЧТО ТЫ ДЕЛАЕШЬ?!"},
    {"speaker":"ПИТЕР ПАРКЕР","text":"Импровизирую!"}
   ]
  16:
   return [
    {"speaker":"ПИТЕР ПАРКЕР","text":"Паутина — есть. Крыша — почти рядом. А теперь, пожалуйста, не падай на меня..."},
    {"speaker":"ФИСК","text":"Ты действительно думал, что я позволю тебе уйти?"},
    {"speaker":"ПИТЕР ПАРКЕР","text":"Ты прыгнул с десятого этажа?! У тебя вообще есть инстинкт самосохранения?"}
   ]
  17:
   return [
    {"speaker":"ПИТЕР ПАРКЕР","text":"Последняя крыша. Между нами и следующим зданием слишком большое расстояние."},
    {"speaker":"ГАРРИ ОСБОРН","text":"Пит, он почти догнал тебя!"},
    {"speaker":"ПИТЕР ПАРКЕР","text":"Я заметил. У меня тут прямо за спиной очень большой аргумент."}
   ]
  18:
   return [
    {"speaker":"ПИТЕР ПАРКЕР","text":"Так. У меня есть бумажка. Я написал её до того, как пришёл в твой офис. Не перебивай."},
    {"speaker":"ПИТЕР ПАРКЕР","text":"Ты так любишь недвижимость, что даже преступления совершаешь в собственном офисе."},
    {"speaker":"ПИТЕР ПАРКЕР","text":"У тебя столько подставных компаний, что твоему бухгалтеру нужен паутинный трос, чтобы найти конец."},
    {"speaker":"ПИТЕР ПАРКЕР","text":"Ты продал городу безопасность. Можно оформить возврат? Товар явно бракованный."},
    {"speaker":"ПИТЕР ПАРКЕР","text":"И последнее: белый костюм — это не броня от уголовного кодекса."}
   ]
  19:
   return [
    {"speaker":"ПИТЕР ПАРКЕР","text":"Он идёт прямо на меня. Гарри, если я сейчас не уйду с траектории, это будет очень короткий разговор."},
    {"speaker":"ГАРРИ ОСБОРН","text":"Пит, сейчас!"},
    {"speaker":"ПИТЕР ПАРКЕР","text":"ПОНЯЛ!"}
   ]
  20:
   return [
    {"speaker":"ПИТЕР ПАРКЕР","text":"Ох... Я думал, ты будешь сложнее. Ладно, это была ложь. Ты ужасно сложный."},
    {"speaker":"ФИСК","text":"Я уничтожу тебя."},
    {"speaker":"ПИТЕР ПАРКЕР","text":"Сначала попробуй подняться."}
   ]
  21:
   return [
    {"speaker":"ПИТЕР ПАРКЕР","text":"Гарри... вызывай полицию. Я победил Фиска. Он здесь."},
    {"speaker":"ГАРРИ ОСБОРН","text":"Уже вызываю. Не двигайся слишком резко. Ты звучишь так, будто тебя переехал грузовик."},
    {"speaker":"ПИТЕР ПАРКЕР","text":"Почти. Только грузовик был в белом костюме."}
   ]
  22:
   return [
    {"speaker":"ПОЛИЦЕЙСКИЙ","text":"Диск треснул. Ты уверен, что на нём ещё что-то осталось?"},
    {"speaker":"ПИТЕР ПАРКЕР","text":"Он треснул, но должен работать."},
    {"speaker":"ПОЛИЦЕЙСКИЙ","text":"Передадим его экспертам. Фиска берём под стражу до проверки записи."}
   ]
  23:
   return [
    {"speaker":"ГАРРИ ОСБОРН","text":"Запись подтверждена. Показания Лины и финансовый архив связывают операции с людьми Фиска."},
    {"speaker":"ПИТЕР ПАРКЕР","text":"Тогда осталось закрыть последний узел. Пусть у него не останется ни одной компании, через которую можно продолжать."},
    {"speaker":"ГАРРИ ОСБОРН","text":"Это последняя действующая база. Если её архив попадёт следователям, сеть потеряет управление."}
   ]
  24:
   return [
    {"speaker":"ГАРРИ ОСБОРН","text":"Фиск больше не управляет охраной, контрактами или своими подставными компаниями. Его активы заморожены, а ключевые люди дают показания."},
    {"speaker":"ПИТЕР ПАРКЕР","text":"А сам Фиск?"},
    {"speaker":"ГАРРИ ОСБОРН","text":"Его обвинения подтверждены. Он отправлен в тюрьму и будет ждать суда уже без своей империи."},
    {"speaker":"ПИТЕР ПАРКЕР","text":"Значит, на этот раз всё действительно закончилось."},
    {"speaker":"ГАРРИ ОСБОРН","text":"Да. Ты справился, Пит."},
    {"speaker":"ПИТЕР ПАРКЕР","text":"Тогда пора домой. Надеюсь, следующий злодей хотя бы не весит как небольшой грузовик."}
   ]
 return []

func _freeze_player() -> void:
 if not is_instance_valid(player):
  player = main.get("player") as CharacterBody2D
 if not is_instance_valid(player):
  return
 player.velocity = Vector2.ZERO
 player.set_process(true)
 player.set_physics_process(false)
 player.set_process_input(false)
 player.visible = true


func _activate_player() -> void:
 if not is_instance_valid(player):
  player = main.get("player") as CharacterBody2D
 if not is_instance_valid(player):
  return
 player.visible = true
 player.velocity = Vector2.ZERO
 player.set_process(true)
 player.set_physics_process(true)
 player.set_process_input(true)


func _start_witness_mission() -> void:
 _begin_world(ArchiveScene, 7200.0, Vector2(340.0, 580.0), 2600)
 mode = Mode.WITNESS_MISSION
 _witness = WitnessScene.instantiate() as FiskWitness
 _witness.global_position = Vector2(7200.0 + 1400.0, 580.0)
 main.add_child(_witness)
 _guards.clear()
 _spawn_guard("basic", 7200.0 + 1080.0, _witness)
 _spawn_guard("ranged", 7200.0 + 1680.0, _witness)
 _spawn_guard("armored", 7200.0 + 2020.0, _witness)
 _show_objective("ЗАЩИТИ ЛИНУ ОРТИС  •  НЕ ДАЙ ОХРАНЕ ЕЁ СХВАТИТЬ")
 main.set("wave", 1)
 SoundFX.set_music_theme("kingpin")


func _spawn_guard(role: String, x: float, civilian: Node2D = null) -> void:
 if not _fisk_security_banter_spoken and is_instance_valid(player) and player.has_method("try_say_combat_quip"):
  _fisk_security_banter_spoken = bool(player.call("try_say_combat_quip", FISK_SECURITY_QUIP))
 var guard := GuardScene.instantiate() as CharacterBody2D
 guard.global_position = Vector2(x, 600.0 if mode == Mode.ARCHIVE else 580.0)
 guard.call("configure", role, player, civilian)
 main.add_child(guard)
 if mode == Mode.ARCHIVE and is_instance_valid(player):
  # Archive security can chase and attack, but must never become a solid wall
  # across the narrow route to the CCTV terminal.
  guard.add_collision_exception_with(player)
 _guards.append(guard)


func _mission_guards_remaining() -> int:
 var remaining := 0
 for guard in _guards:
  if is_instance_valid(guard) and not bool(guard.get("is_dead")):
   remaining += 1
 return remaining


func _process_witness_mission() -> void:
 if not is_instance_valid(_witness):
  return
 if int(_witness.get("health")) <= 0:
  _witness.set("health", 3)
  _witness.rescued = false
  _witness.global_position = Vector2(7200.0 + 1400.0, 580.0)
  _clear_mission_guards()
  _spawn_guard("basic", 7200.0 + 1080.0, _witness)
  _spawn_guard("ranged", 7200.0 + 1680.0, _witness)
  _spawn_guard("armored", 7200.0 + 2020.0, _witness)
  _show_objective("ЛИНА ПОД УГРОЗОЙ  •  ОТОГНАЙ ОХРАНУ ФИСКА")
  return
 if _mission_guards_remaining() == 0:
  _witness.mark_rescued()
  _begin_episode(6, "sequence")


func _clear_mission_guards() -> void:
 for guard in _guards:
  if is_instance_valid(guard):
   guard.queue_free()
 _guards.clear()


func _begin_archive() -> void:
 _remove_boss()
 _remove_disc()
 # This is a completely separate wide map, not the old 2,600 px corridor.
 _begin_world(ArchiveOpenWorldScene, ARCHIVE_ORIGIN, Vector2(340.0, 600.0), ARCHIVE_WORLD_WIDTH)
 mode = Mode.ARCHIVE
 _archive_step = 0
 _archive_alarm = 0.0
 _archive_alarm_spawned = false
 _mission_interaction_done = false
 _cameras.clear()
 for entry in [
  {"x": 1240.0, "y": 232.0},
  {"x": 2760.0, "y": 218.0},
  {"x": 3970.0, "y": 226.0}
 ]:
  var camera := CameraScene.instantiate() as Node2D
  camera.global_position = Vector2(ARCHIVE_ORIGIN + float(entry["x"]), float(entry["y"]))
  main.add_child(camera)
  _cameras.append(camera)
 _show_objective("ПРОНИКНИ В АРХИВ  •  K / ПКМ ОТКЛЮЧАЕТ КАМЕРЫ  •  G — ВЗАИМОДЕЙСТВИЕ")
 SoundFX.set_music_theme("kingpin")


func _update_archive_objective() -> void:
 var objective := ""
 match _archive_step:
  0:
   objective = "НАЙДИ ПАНЕЛЬ ДОСТУПА В ЗОНЕ 01  •  G"
  1:
   objective = "ПЕРЕСЕКИ ОТКРЫТЫЙ АРХИВНЫЙ ЗАЛ ДО ЗОНЫ 02"
  2:
   objective = "ДОБЕРИСЬ ДО ЦЕНТРАЛЬНОГО CCTV-ТЕРМИНАЛА В ЗОНЕ 03"
  3:
   objective = "ВЫБЕРИ НУЖНУЮ ДАТУ И КАМЕРУ  •  G"
  4:
   objective = "ПРОСМОТРИ ЗАПИСЬ  •  G"
  5:
   objective = "ДОСМОТРИ ФРАГМЕНТ С ФИСКОМ И СКОРПИОНОМ  •  G"
  6:
   objective = "ИЗВЛЕКИ ОРИГИНАЛЬНЫЙ DVD  •  G"
  _:
   objective = "АРХИВ ОБНАРУЖЕН  •  БЕГИ К ОКНУ СЛЕВА"
 _show_objective(objective)

func _process_archive(delta: float) -> void:
 if not is_instance_valid(player):
  return
 var detected := false
 for camera in _cameras:
  if is_instance_valid(camera) and camera.has_method("is_player_detected") and camera.call("is_player_detected", player):
   detected = true
   break
 if detected:
  _archive_alarm = minf(2.6, _archive_alarm + delta)
 else:
  _archive_alarm = maxf(0.0, _archive_alarm - delta * 0.72)
 if _archive_alarm >= 2.45 and not _archive_alarm_spawned:
  _archive_alarm_spawned = true
  # Security enters behind Spider-Man across the open hall. The map itself
  # contains no solid props, walls or narrow corridors.
  var basic_x := clampf(player.global_position.x - 460.0, ARCHIVE_ORIGIN + 120.0, ARCHIVE_ORIGIN + 4900.0)
  var ranged_max_x := maxf(ARCHIVE_ORIGIN + 70.0, basic_x - 220.0)
  var ranged_x := clampf(player.global_position.x - 820.0, ARCHIVE_ORIGIN + 70.0, ranged_max_x)
  _spawn_guard("basic", basic_x)
  _spawn_guard("ranged", ranged_x)
  _show_objective("ТРЕВОГА! ОХРАНА ПОЗАДИ  •  БЕГИ К CCTV-ТЕРМИНАЛУ")
 if Input.is_action_just_pressed("investigate"):
  var target_x := ARCHIVE_ORIGIN + 720.0
  if _archive_step == 0:
   target_x = ARCHIVE_ORIGIN + 720.0
  elif _archive_step == 1:
   target_x = ARCHIVE_ORIGIN + 2500.0
  else:
   target_x = ARCHIVE_ORIGIN + 4480.0
  if absf(player.global_position.x - target_x) <= 220.0 and absf(player.global_position.y - 600.0) <= 150.0:
   if _archive_step <= 4:
    _begin_episode(8 + _archive_step, "archive")
   elif _archive_step == 5:
    _begin_episode(13, "archive")
   elif _archive_step == 6:
    _take_archive_disc()
 _update_camera(delta)

func _take_archive_disc() -> void:
 if _disc_collected:
  return
 _disc_collected = true
 if is_instance_valid(_active_world) and _active_world.has_method("interrupt_recording"):
  _active_world.call("interrupt_recording")
 _disc = DiscScene.instantiate() as FiskEvidenceDisc
 player.add_child(_disc)
 _disc.position = Vector2(38.0, -114.0)
 if is_instance_valid(_boss):
  _boss.queue_free()
 _boss = BossScene.instantiate() as FiskBoss
 main.add_child(_boss)
 _boss.global_position = Vector2(ARCHIVE_ORIGIN + 4940.0, 600.0)
 _boss.begin_boss_fight(player, main)
 _boss.start_pursuit(player)
 _boss.set_physics_process(false)
 _boss.visible = true
 for camera in _cameras:
  if is_instance_valid(camera):
   camera.queue_free()
 _cameras.clear()
 SoundFX.play_sfx("metal_clang")
 _begin_episode(14, "after_disk")

func _start_window_escape() -> void:
 mode = Mode.WINDOW_ESCAPE
 _activate_player()
 _show_objective("ФИСК ВОРВАЛСЯ В АРХИВ  •  БЕГИ ВЛЕВО И ПРЫГАЙ ЧЕРЕЗ ОКНО")
 if is_instance_valid(_boss):
  _boss.set_physics_process(true)
  _boss.start_pursuit(player)

func _process_window_escape() -> void:
 if not is_instance_valid(player):
  return
 if player.global_position.x <= ARCHIVE_ORIGIN + 205.0 and Input.is_action_just_pressed("jump"):
  if is_instance_valid(_active_world) and _active_world.has_method("break_window"):
   _active_world.call("break_window")
  SoundFX.play_sfx("glass_break")
  main.call("add_shake", 13.0)
  _begin_episode(15, "after_window")

func _start_fall_sequence() -> void:
 _free_active_world()
 _begin_world(RooftopScene, ROOFTOP_ORIGIN, Vector2(350.0, 130.0), 7200)
 mode = Mode.FALLING
 _fall_timer = 0.0
 if is_instance_valid(player):
  player.velocity = Vector2(360.0, 510.0)
  player.set_physics_process(true)
  player.set_process_input(false)
 if is_instance_valid(_boss):
  _boss.global_position = Vector2(ROOFTOP_ORIGIN + 115.0, -220.0)
  _boss.velocity = Vector2(310.0, 520.0)
  _boss.start_pursuit(player)
 _web_line = Line2D.new()
 _web_line.width = 4.0
 _web_line.default_color = Color(0.93, 0.97, 1.0)
 _web_line.add_point(player.global_position + Vector2(8.0, -76.0))
 _web_line.add_point(player.global_position + Vector2(140.0, -270.0))
 main.add_child(_web_line)
 _show_objective("ПАДЕНИЕ  •  ПАУТИНА ДОЛЖНА ДОТЯНУТЬСЯ ДО КРЫШИ")
 SoundFX.play_sfx("thwip")


func _process_fall(delta: float) -> void:
 _fall_timer += delta
 if is_instance_valid(_web_line) and is_instance_valid(player):
  _web_line.set_point_position(0, player.global_position + Vector2(8.0, -76.0))
  _web_line.set_point_position(1, player.global_position + Vector2(145.0, -290.0 + sin(_fall_timer * 5.0) * 18.0))
 if _fall_timer >= 0.78 and is_instance_valid(player):
  player.global_position = Vector2(ROOFTOP_ORIGIN + 470.0, 580.0)
  player.velocity = Vector2.ZERO
  player.set_process_input(true)
  if is_instance_valid(_web_line):
   _web_line.queue_free()
  _web_line = null
  mode = Mode.STORY
  _begin_episode(16, "after_landing")


func _start_rooftop_chase() -> void:
 if not is_instance_valid(player):
  return
 _free_active_world()
 _begin_world(RooftopScene, ROOFTOP_ORIGIN, Vector2(470.0, 580.0), 7200)
 mode = Mode.ROOFTOP_CHASE
 _chase_timer = 0.0
 if not is_instance_valid(_boss):
  _boss = BossScene.instantiate() as FiskBoss
  main.add_child(_boss)
  _boss.global_position = Vector2(ROOFTOP_ORIGIN + 105.0, 580.0)
 if is_instance_valid(_boss):
  _boss.configure_rooftop_route(_active_world)
  if not _boss.pursuit_mode:
   _boss.start_pursuit(player)
  else:
   _boss.target_player = player
 _show_objective("ПОГОНЯ ПО КРЫШАМ  •  НЕ ДАЙ ФИСКУ ТЕБЯ ДОГНАТЬ")
 SoundFX.set_music_theme("kingpin")

func _process_rooftop_chase(delta: float) -> void:
 _chase_timer += delta
 if is_instance_valid(player):
  var finish_x := ROOFTOP_ORIGIN + ROOFTOP_SAFE_FINISH_X
  if player.global_position.x >= finish_x and player.is_on_floor():
   player.global_position.x = finish_x
   player.velocity.x = 0.0
  # The chase only hands off after Fisk has physically reached the final roof.
  # There is no player auto-jump, timeout teleport, or boss position correction.
  if _chase_timer >= CHASE_TARGET_SECONDS and player.global_position.x >= finish_x - 12.0:
   if is_instance_valid(_boss) and _boss.is_on_floor() and _boss.get_rooftop_platform_index() >= 7:
    _finish_rooftop_chase()
 _update_camera(delta)


func _finish_rooftop_chase() -> void:
 if mode != Mode.ROOFTOP_CHASE:
  return
 _freeze_player()
 if is_instance_valid(player):
  player.velocity = Vector2.ZERO
 _begin_episode(17, "after_chase")

func _begin_qte() -> void:
 _hide_prepared_note()
 mode = Mode.QTE
 _qte_timer = 0.0
 _qte_deadline_ms = Time.get_ticks_msec() + 1900
 _freeze_player()
 if is_instance_valid(_boss):
  _boss.global_position = player.global_position + Vector2(-250.0, -5.0)
  _boss.facing = 1
  _boss.set_physics_process(true)
  _boss.start_pursuit(player)
  _boss.velocity = Vector2(390.0, -180.0)
 Engine.time_scale = 0.30
 _show_objective("НАЖИМАЙ C!  •  УКЛОН НА ПАУТИНЕ!")
 SoundFX.play_sfx("sense")

func _process_qte(_delta: float) -> void:
 if Input.is_action_just_pressed("fisk_qte_dodge"):
  _resolve_qte_success()
 elif Time.get_ticks_msec() >= _qte_deadline_ms:
  _resolve_qte_failure()

func _resolve_qte_success() -> void:
 Engine.time_scale = 1.0
 if not is_instance_valid(player):
  _start_boss_fight()
  return
 mode = Mode.QTE_DODGE
 _qte_dodge_timer = 0.42
 _qte_dodge_start = player.global_position
 player.set_process_input(false)
 player.set_physics_process(false)
 if player.has_method("_perform_web_zip"):
  player.call("_perform_web_zip")
  var anchor_value = player.get("_zip_anchor")
  if typeof(anchor_value) == TYPE_VECTOR2 and anchor_value != Vector2.ZERO:
   var zip_direction: Vector2 = (anchor_value - _qte_dodge_start).normalized()
   _qte_dodge_finish = _qte_dodge_start + zip_direction * 270.0
  else:
   _qte_dodge_finish = _qte_dodge_start + Vector2(190.0, -92.0)
 else:
  _qte_dodge_finish = _qte_dodge_start + Vector2(190.0, -92.0)
 player.velocity = Vector2.ZERO
 player.queue_redraw()
 if is_instance_valid(_boss):
  _boss.pursuit_mode = false
  _boss.velocity = Vector2(300.0, 180.0)
 if is_instance_valid(main):
  main.call("add_shake", 9.0)


func _process_qte_dodge(delta: float) -> void:
 if not is_instance_valid(player):
  _start_boss_fight()
  return
 _qte_dodge_timer = maxf(0.0, _qte_dodge_timer - delta)
 var progress := 1.0 - _qte_dodge_timer / 0.42
 var eased := 1.0 - pow(1.0 - clampf(progress, 0.0, 1.0), 2.4)
 player.global_position = _qte_dodge_start.lerp(_qte_dodge_finish, eased)
 player.set("_zip_timer", _qte_dodge_timer)
 player.queue_redraw()
 if _qte_dodge_timer <= 0.0:
  player.global_position = _qte_dodge_finish
  player.set("_zip_timer", 0.0)
  _start_boss_fight()

func _resolve_qte_failure() -> void:
 Engine.time_scale = 1.0
 if is_instance_valid(player):
  player.set_physics_process(true)
  player.set_process_input(true)
  player.take_damage(18, Vector2(-360.0, -220.0))
 _start_boss_fight()

func _start_boss_fight() -> void:
 _last_boss_banter_phase = 0
 _free_active_world()
 _begin_world(BossArenaScene, BOSS_ORIGIN, Vector2(560.0, 580.0), 2640)
 mode = Mode.BOSS
 if not is_instance_valid(_boss):
  _boss = BossScene.instantiate() as FiskBoss
  main.add_child(_boss)
 _boss.global_position = Vector2(BOSS_ORIGIN + 1510.0, 580.0)
 _boss.begin_boss_fight(player, main, _active_world)
 # Frame both fighters and the skyline in one wide establishing shot. This is
 # camera framing only; the billboard and lightning stay anchored to the arena.
 var boss_camera := main.get_node_or_null("Camera2D") as Camera2D
 if is_instance_valid(boss_camera):
  boss_camera.zoom = Vector2(0.98, 0.98)
  var boss_shot_center := (player.global_position.x + _boss.global_position.x) * 0.5
  boss_camera.global_position = Vector2(boss_shot_center, 470.0)
  boss_camera.reset_smoothing()
 _boss.health_changed.connect(_on_boss_health_changed)
 _boss.phase_changed.connect(_on_boss_phase_changed)
 _boss.defeated.connect(_on_boss_defeated)
 _create_boss_hud()
 _on_boss_health_changed(_boss.hp, _boss.max_hp)
 SoundFX.set_music_theme("fisk_finale")
 SoundFX.set_music_phase_intensity(0.34)
 SoundFX.boost_music(0.55, 2.8)
 _show_objective("БОСС: УИЛСОН ФИСК  •  ИСПОЛЬЗУЙ ПАУТИНУ, PERFECT DODGE И STAGGER")


func _create_boss_hud() -> void:
 var hud := main.get_node_or_null("HUD") as CanvasLayer
 if not is_instance_valid(hud):
  return
 if is_instance_valid(_boss_panel):
  _boss_panel.queue_free()
 _boss_panel = PanelContainer.new()
 _boss_panel.anchor_left = 0.5
 _boss_panel.anchor_right = 0.5
 _boss_panel.anchor_top = 0.03
 _boss_panel.anchor_bottom = 0.03
 _boss_panel.offset_left = -310.0
 _boss_panel.offset_right = 310.0
 _boss_panel.offset_top = 0.0
 _boss_panel.offset_bottom = 84.0
 var style := StyleBoxFlat.new()
 style.bg_color = Color(0.012, 0.020, 0.035, 0.92)
 style.border_color = Color(0.69, 0.48, 0.30)
 style.set_border_width_all(2)
 style.content_margin_left = 16.0
 style.content_margin_right = 16.0
 style.content_margin_top = 8.0
 style.content_margin_bottom = 8.0
 _boss_panel.add_theme_stylebox_override("panel", style)
 hud.add_child(_boss_panel)
 var box := VBoxContainer.new()
 box.add_theme_constant_override("separation", 3)
 _boss_panel.add_child(box)
 _boss_title = Label.new()
 _boss_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 _boss_title.add_theme_font_size_override("font_size", 20)
 _boss_title.add_theme_color_override("font_color", Color(0.95, 0.88, 0.75))
 box.add_child(_boss_title)
 _boss_bar = ProgressBar.new()
 _boss_bar.min_value = 0.0
 _boss_bar.max_value = 100.0
 _boss_bar.value = 100.0
 _boss_bar.custom_minimum_size = Vector2(580.0, 20.0)
 _boss_bar.show_percentage = false
 box.add_child(_boss_bar)
 _boss_phase_label = Label.new()
 _boss_phase_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 _boss_phase_label.add_theme_font_size_override("font_size", 12)
 _boss_phase_label.add_theme_color_override("font_color", Color(0.83, 0.79, 0.70))
 box.add_child(_boss_phase_label)


func _on_boss_health_changed(current_hp: int, maximum_hp: int) -> void:
 if not is_instance_valid(_boss_bar):
  return
 _boss_bar.max_value = maxi(1, maximum_hp)
 _boss_bar.value = current_hp
 _on_boss_phase_changed(_boss.phase if is_instance_valid(_boss) else 1)


func _on_boss_phase_changed(next_phase: int) -> void:
 if next_phase >= 1 and next_phase <= FISK_BOSS_QUIPS.size() and next_phase != _last_boss_banter_phase and is_instance_valid(player) and player.has_method("try_say_combat_quip"):
  if bool(player.call("try_say_combat_quip", FISK_BOSS_QUIPS[next_phase - 1])):
   _last_boss_banter_phase = next_phase
 if is_instance_valid(_boss_title):
  _boss_title.text = "WILSON FISK  •  KINGPIN"
 if is_instance_valid(_boss_phase_label):
  var names := ["I  •  КОНТРОЛЬ", "II  •  ЯРОСТЬ", "III  •  ПОСЛЕДНИЙ ПРИКАЗ"]
  _boss_phase_label.text = names[clampi(next_phase - 1, 0, 2)]
 if next_phase == 2:
  SoundFX.set_music_phase_intensity(0.74)
  SoundFX.boost_music(0.92, 5.0)
 elif next_phase >= 3:
  SoundFX.set_music_phase_intensity(1.0)
  SoundFX.boost_music(1.0, 10.0)
 if is_instance_valid(_active_world) and _active_world.has_method("trigger_lightning"):
  _active_world.call("trigger_lightning", 0 if next_phase == 2 else 2)
 if is_instance_valid(_active_world) and _active_world.has_method("trigger_impact_flash"):
  _active_world.call("trigger_impact_flash", 0.72 if next_phase == 2 else 1.0)


func _process_boss() -> void:
 if not is_instance_valid(_boss) or not is_instance_valid(player):
  return
 # Combat and player damage are handled by the real CharacterBody2D actors.

func _on_boss_defeated(_boss_node: CharacterBody2D) -> void:
 if mode != Mode.BOSS:
  return
 mode = Mode.STORY
 if is_instance_valid(player):
  player.hp = clampi(int(player.hp), 24, 42)
  player.velocity = Vector2.ZERO
  player.set_cinematic_injured(true)
  player.set_process(true)
  player.set_physics_process(false)
  player.set_process_input(false)
  player.emit_signal("stats_changed", player.hp, player.max_hp, int(player.get("_hit_combo_count")), player.hype, player.max_hype)
 if is_instance_valid(_boss):
  _boss.global_position = player.global_position + Vector2(235.0, 0.0)
  _boss.velocity = Vector2.ZERO
 if is_instance_valid(_boss_panel):
  _boss_panel.queue_free()
 _boss_panel = null
 _remove_disc()
 _disc = DiscScene.instantiate() as FiskEvidenceDisc
 _disc.global_position = player.global_position + Vector2(104.0, -70.0)
 _disc.set_cracked(true)
 main.add_child(_disc)
 if is_instance_valid(_police_car):
  _police_car.queue_free()
 _police_car = PoliceArrivalScene.instantiate() as FiskPoliceArrival
 _police_car.global_position = player.global_position + Vector2(820.0, 0.0)
 main.add_child(_police_car)
 _police_car.arrive(player.global_position.x + 820.0, player.global_position.x + 210.0)
 _police_arrived = true
 SoundFX.play_sfx("police_siren")
 _begin_episode(20, "after_boss")
 SoundFX.set_music_theme("kingpin")

func _process_police_pickup() -> void:
 if not is_instance_valid(player) or not is_instance_valid(_disc):
  return
 if Input.is_action_just_pressed("investigate") and player.global_position.distance_to(_disc.global_position) < 150.0:
  _disc_collected = true
  SoundFX.play_sfx("evidence_pickup")
  _disc.queue_free()
  _disc = null
  if is_instance_valid(player):
   player.set_cinematic_injured(false)
  if is_instance_valid(_police_car):
   _police_car.queue_free()
   _police_car = null
  _begin_episode(23, "final_briefing")

func is_headless_testable() -> bool:
 return (
  EPISODE_TITLES.size() == 25
  and is_instance_valid(main)
  and is_instance_valid(player)
  and main.get("player") == player
 )


func recover_player() -> void:
 if not _active or not is_instance_valid(player):
  return
 Engine.time_scale = 1.0
 player.is_dead = false
 player.hp = maxi(34, int(player.max_hp) / 3)
 player.velocity = Vector2(0.0, -190.0)
 player.set_cinematic_injured(false)
 player.set_process(true)
 player.set_physics_process(true)
 player.set_process_input(true)
 player.set("_invuln_timer", 1.8)
 player.modulate = Color.WHITE
 player.emit_signal("stats_changed", player.hp, player.max_hp, int(player.get("_hit_combo_count")), player.hype, player.max_hype)
 var panel := main.get_node_or_null("HUD/GameOverPanel") as CanvasItem
 if is_instance_valid(panel):
  panel.visible = false
 var effect := ComicPopupScript.new()
 effect.setup(player.global_position + Vector2(0.0, -126.0), "NOT DONE YET!", Color(0.70, 0.95, 1.0), false, 0.85)
 main.add_child(effect)


func _start_final_mission() -> void:
 if is_instance_valid(player):
  player.set_cinematic_injured(false)
 _begin_world(ArchiveScene, FINAL_ORIGIN, Vector2(340.0, 580.0), 2600)
 mode = Mode.FINAL_MISSION
 if is_instance_valid(_boss):
  _boss.global_position = Vector2(FINAL_ORIGIN + 2320.0, 580.0)
  _boss.velocity = Vector2.ZERO
 _witness = WitnessScene.instantiate() as FiskWitness
 _witness.global_position = Vector2(FINAL_ORIGIN + 1440.0, 580.0)
 main.add_child(_witness)
 _guards.clear()
 _spawn_guard("armored", FINAL_ORIGIN + 1050.0, _witness)
 _spawn_guard("ranged", FINAL_ORIGIN + 1670.0, _witness)
 _spawn_guard("heavy", FINAL_ORIGIN + 1940.0, _witness)
 _spawn_guard("basic", FINAL_ORIGIN + 2180.0, _witness)
 _show_objective("ПОСЛЕДНЯЯ БАЗА ФИСКА  •  СОХРАНИ АРХИВ И ЗАЩИТИ ЛИНУ")

func _process_final_mission() -> void:
 if not is_instance_valid(player) or not is_instance_valid(_witness):
  return
 if int(_witness.get("health")) <= 0:
  _witness.set("health", 4)
  _witness.rescued = false
  _clear_mission_guards()
  _spawn_guard("armored", FINAL_ORIGIN + 1050.0, _witness)
  _spawn_guard("ranged", FINAL_ORIGIN + 1670.0, _witness)
  _spawn_guard("heavy", FINAL_ORIGIN + 1940.0, _witness)
  _spawn_guard("basic", FINAL_ORIGIN + 2180.0, _witness)
  _show_objective("ЛИНА ПОД УДАРОМ  •  ОТОГНАЙ ПОСЛЕДНЮЮ ОХРАНУ")
  return
 if _mission_guards_remaining() == 0:
  _witness.mark_rescued()
  _show_objective("ОХРАНА УСТРАНЕНА  •  G — СКОПИРОВАТЬ ПОСЛЕДНИЙ АРХИВ")
  if Input.is_action_just_pressed("investigate") and absf(player.global_position.x - (FINAL_ORIGIN + 2210.0)) < 180.0:
   _begin_episode(24, "ending")

func _complete_campaign() -> void:
 if not _active:
  return
 Engine.time_scale = 1.0
 if is_instance_valid(_ending_fisk_visual):
  _ending_fisk_visual.queue_free()
  _ending_fisk_visual = null
 _restore_city()
 _active = false
 mode = Mode.COMPLETE
 if is_instance_valid(_ui_panel):
  _ui_panel.queue_free()
 _ui_panel = null
 if is_instance_valid(_objective_label):
  _objective_label.queue_free()
 _objective_label = null
 if _developer_preview_mode:
  _developer_preview_mode = false
  _suppress_saved_resume = true
  return
 GameProgress.profile["fisk_end_completed"] = true
 GameProgress.profile["fisk_end_episode"] = 25
 GameProgress.add_experience(850)
 main.set("city_reputation", mini(100, int(main.get("city_reputation")) + 24))
 var wave_label := main.get_node_or_null("HUD/TopCenter/WaveLabel") as Label
 if is_instance_valid(wave_label):
  wave_label.text = "FISK END  •  ИМПЕРИЯ РАЗРУШЕНА"
 var hint := main.get_node_or_null("HUD/ControlsHint") as Label
 if is_instance_valid(hint):
  hint.text = "НЬЮ-ЙОРК СВОБОДЕН  •  АКТ VIII ЗАВЕРШЁН"
 var events: Node = main.get("_city_events")
 if is_instance_valid(events) and events.has_method("set_enabled"):
  events.set_enabled(true)
 SoundFX.set_music_theme("heroic_city")
 GameProgress.profile["fisk_end_completed"] = true
 GameProgress.profile["fisk_end_episode"] = 25
 if GameProgress.has_active_slot():
  var final_snapshot: Dictionary = main.call("_capture_save_state")
  final_snapshot["fisk_end_active"] = false
  final_snapshot["fisk_end_completed"] = true
  final_snapshot["fisk_end_episode"] = 25
  GameProgress.save_game(final_snapshot)

func _save_checkpoint(episode: int) -> void:
 if _developer_preview_mode or not is_instance_valid(main):
  return
 GameProgress.profile["fisk_end_episode"] = episode
 if episode < 25:
  GameProgress.profile["fisk_end_completed"] = false
 if not GameProgress.has_active_slot():
  return
 var snapshot: Dictionary = main.call("_capture_save_state")
 snapshot["fisk_end_active"] = episode < 25
 snapshot["fisk_end_episode"] = episode
 snapshot["fisk_end_completed"] = episode >= 25
 snapshot["fisk_end_resume_mode"] = _dialogue_resume
 snapshot["fisk_end_archive_step"] = _archive_step
 snapshot["fisk_end_return_x"] = _saved_player_position.x
 snapshot["fisk_end_return_y"] = _saved_player_position.y
 snapshot["fisk_end_return_camera_x"] = _saved_camera_position.x
 snapshot["fisk_end_return_camera_y"] = _saved_camera_position.y
 snapshot["fisk_end_return_zoom_x"] = _saved_camera_zoom.x
 snapshot["fisk_end_return_zoom_y"] = _saved_camera_zoom.y
 snapshot["fisk_end_return_limits"] = [
  _saved_camera_limits.x, _saved_camera_limits.y,
  _saved_camera_limits.z, _saved_camera_limits.w
 ]
 if episode < 25 and snapshot.has("hp"):
  snapshot["hp"] = maxi(50, int(snapshot["hp"]))
 GameProgress.save_game(snapshot)

func _update_main_hud(title: String) -> void:
 var wave_label := main.get_node_or_null("HUD/TopCenter/WaveLabel") as Label
 if is_instance_valid(wave_label):
  wave_label.text = title
 var hint := main.get_node_or_null("HUD/ControlsHint") as Label
 if is_instance_valid(hint):
  hint.text = "A/D — БЕГ  |  SPACE — ПРЫЖОК  |  J — КОМБО  |  K / ПКМ — ПАУТИНА  |  G — ВЗАИМОДЕЙСТВИЕ"
