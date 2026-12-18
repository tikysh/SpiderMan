extends Node2D

const SpiderManScene := preload("res://scenes/spider_man.tscn")
const IronManScene := preload("res://scenes/iron_man.tscn")
const ThugScene := preload("res://scenes/thug.tscn")
const BruiserScene := preload("res://scenes/bruiser.tscn")
const StreetShooterScene := preload("res://scenes/street_shooter.tscn")
const DoctorOctopusScene := preload("res://scenes/doc_ock.tscn")
const BossArenaScene := preload("res://scenes/boss_arena.tscn")
const StorySequenceScene := preload("res://scenes/story_sequence.tscn")
const ComicPopupScript := preload("res://scripts/comic_popup.gd")
const GadgetLabScript := preload("res://scripts/gadget_lab.gd")
const PizzaPickupScript := preload("res://scripts/pizza_pickup.gd")
const ThrowablePropScript := preload("res://scripts/throwable_prop.gd")
const RandomCityEventsScene := preload("res://scenes/random_city_events.tscn")
const VenomBossScene := preload("res://scenes/venom_boss.tscn")
const VenomHarborBackdropScene := preload("res://scenes/venom_harbor_backdrop.tscn")
const EchoChamberBackdropScene := preload("res://scenes/echo_chamber_backdrop.tscn")
const ShockerBossScene := preload("res://scenes/shocker_boss.tscn")
const EnergyPlantBackdropScene := preload("res://scenes/energy_plant_backdrop.tscn")
const ScorpionBossScene := preload("res://scenes/scorpion_boss.tscn")
const ScorpionArenaScene := preload("res://scenes/scorpion_arena.tscn")
const FiskSecurityGuardScene := preload("res://scenes/fisk_security_guard.tscn")
const FiskFacilityScene := preload("res://scenes/fisk_facility.tscn")
const StreetCivilianScene := preload("res://scenes/street_civilian.tscn")
const K7SequenceEnvironmentScene := preload("res://scenes/k7_sequence_environment.tscn")
const ActSixVenomScene := preload("res://scenes/act_six_venom.tscn")
const StorySequenceScript := preload("res://scripts/story_sequence.gd")
const SkillTreeScene := preload("res://scenes/skill_tree.tscn")
const PauseMenuScene := preload("res://scenes/pause_menu.tscn")
const PedestrianManagerScene := preload("res://scenes/pedestrian_manager.tscn")
const CombatAcademyScene := preload("res://scenes/combat_academy.tscn")
const TrainingDummyScene := preload("res://scenes/training_dummy.tscn")
const AcademyRooftopScene := preload("res://scenes/academy_rooftop.tscn")
const CombatStyleSystemScript := preload("res://scripts/combat_style_system.gd")
const FiskEndCampaignScript := preload("res://scripts/acts/act_eight/fisk_end_campaign.gd")
const MysterioCampaignScript := preload("res://scripts/acts/act_nine/mysterio_campaign.gd")
const DEBUG_CAMPAIGN_LEVELS := ["none", "act_one", "bugle", "act_two_complete", "act_three_complete", "act_four_complete", "act_five_complete", "act_six_complete"]

@onready var camera: Camera2D = $Camera2D
@onready var street_art: Node2D = $StreetArt
@onready var hp_fill: ColorRect = $HUD/TopLeft/HPBack/HPFill
@onready var hp_label: Label = $HUD/TopLeft/HPLabel
@onready var hero_label: Label = $HUD/TopLeft/HeroLabel
@onready var hype_fill: ColorRect = $HUD/TopLeft/HypeBack/HypeFill
@onready var hype_label: Label = $HUD/TopLeft/HypeLabel
@onready var score_label: Label = $HUD/TopRight/ScoreLabel
@onready var combo_label: Label = $HUD/TopRight/ComboLabel
@onready var wave_label: Label = $HUD/TopCenter/WaveLabel
@onready var controls_hint: Label = $HUD/ControlsHint
@onready var hero_select_panel: Control = $HUD/HeroSelectPanel
@onready var game_over_panel: Control = $HUD/GameOverPanel
@onready var btn_spider: Button = $HUD/HeroSelectPanel/CardBox/SpiderCard/PickSpiderBtn
@onready var btn_iron: Button = $HUD/HeroSelectPanel/CardBox/IronCard/PickIronBtn
@onready var hud_layer: CanvasLayer = $HUD

var player: CharacterBody2D = null
var _combat_style_system = CombatStyleSystemScript.new()
var _display_combo_count := 0
var _pause_menu: Control = null
var _gadget_lab: Control = null
var _skill_tree_menu: Control = null
var _pedestrian_manager: Node2D = null
var _academy_active := false
var _academy_overlay: Control = null
var _academy_dummy: Node2D = null
var _academy_rooftop: Node2D = null
var _academy_saved_street_art_visible := true
var _academy_frozen_nodes: Array[Dictionary] = []
var _academy_frozen_ids: Dictionary = {}
var _academy_saved_player: Dictionary = {}
var _academy_saved_camera := Vector2.ZERO
var _academy_saved_wave_label := ""
var _playtime_accumulator := 0.0
var _save_snapshot_refresh_timer := 0.0
var current_hero_id: String = "spider_man"
var score: int = 0
var wave: int = 1

var _game_started: bool = false
var _alive_enemies: int = 0
var _shake_amount: float = 0.0
var _hit_stop_until_ms: int = 0
var _boss_active: bool = false
var _boss_completed: bool = false
var _boss: CharacterBody2D = null
var _boss_arena: Node2D = null
var _act_six_environment: Node2D = null
var _act_six_saved_camera_position := Vector2.ZERO
var _act_six_saved_camera_zoom := Vector2.ONE
var _act_six_camera_state_saved := false
var _act_six_environment_hidden_nodes: Array[CanvasItem] = []
var _act_six_world_scene_active := false
var _act_six_world_gameplay_active := false
var _act_six_world_phase := ""
var _act_six_world_venom: CharacterBody2D = null
var _act_six_door_count := 0
var _act_six_city_visibility: Dictionary = {}
var _act_six_city_collision_states: Dictionary = {}
var _act_six_saved_camera_limits := Vector4i.ZERO
var _act_six_boss_hud: Control = null
var _act_six_boss_fill: ColorRect = null
var _act_six_boss_title: Label = null
var _boss_hud: Control = null
var _boss_bar_fill: ColorRect = null
var _boss_title_label: Label = null
var _open_world_active: bool = false
var _gang_encounter_active: bool = false
var _active_gang_zone: int = -1
var _gang_zones: Array[float] = []
var _gang_zone_triggered: Array[bool] = []
var _bandit_rewarded_zones: Array[bool] = []
var _first_venom_scene_done: bool = false
var _first_venom_scene_started: bool = false
var _street_story: Control = null
var _last_gang_enemy: CharacterBody2D = null
var _first_venom_frozen_enemies: Array[Node2D] = []
var _bugle_exit_watchdog := 0.0
var _debug_story_preview: bool = false
var _debug_return_watchdog := 0.0
var _debug_frozen_enemies: Array[Node2D] = []
var _debug_saved_city_events_enabled: bool = false
var _debug_saved_music_theme := "heroic_city"
var _debug_boss_preview: bool = false
var _debug_boss_arena_started: bool = false
var _debug_boss_return_watchdog := 0.0
var _city_controls_watchdog := 0.0
var _debug_boss_saved_city_events_enabled: bool = true
var _debug_boss_saved_symbiote_mode: bool = false
var _debug_paused_story: Control = null
var _debug_paused_kind := ""
var _debug_paused_part := ""
var _city_events = null
var _act_eight_campaign_manager: Node = null
var _debug_act_eight_state: Dictionary = {}
var _act_nine_campaign_manager: Node = null
var _act_nine_active := false
var _act_nine_world_active := false
var _debug_act_nine_state: Dictionary = {}
var _world_event_label: Label
var _news_headline_label: Label
var _rage_label: Label
var _rage_back: ColorRect
var _rage_fill: ColorRect
var _focus_label: Label
var _focus_back: ColorRect
var _focus_fill: ColorRect
var _news_headline_timer := 0.0
var _world_event_timer := 0.0
var city_reputation := 0
var _act_two_intro_pending := false
var _act_two_intro_timer := 0.0
var _pending_city_story_part := ""
var _pending_city_story_timer := 0.0
const CITY_STORY_DELAY_SECONDS := 5.0
var _act_two_segment_active := false
var _act_two_return_watchdog := 0.0
var _act_two_part := ""
var _act_three_segment_active := false
var _act_three_started := false
var _act_three_frozen_enemies: Array[Node2D] = []
var _act_three_events_completed := 0
var _act_three_campaign_complete := false
var _act_three_active_part := ""
var _act_three_return_watchdog := 0.0
var _act_four_segment_active := false
var _act_four_campaign_started := false
var _act_four_campaign_complete := false
var _act_four_events_completed := 0
var _act_four_active_part := ""
var _act_four_return_watchdog := 0.0
var _act_four_frozen_enemies: Array[Node2D] = []
var _venom_boss_act_four := false
var _act_five_segment_active := false
var _act_five_campaign_started := false
var _act_five_choice := ""
var _vibro_emitter_collected := false
var _act_five_campaign_complete := false
var _act_five_events_completed := 0
var _act_five_active_part := ""
var _act_five_return_watchdog := 0.0
var _act_five_frozen_enemies: Array[Node2D] = []
var _act_six_intro_pending := false
var _act_six_intro_timer := 0.0
var _act_six_segment_active := false
var _act_six_campaign_started := false
var _act_six_campaign_complete := false
var _act_six_part_one_complete := false
var _act_six_resume_part_two := false
var _act_six_resume_part_three := false
var _act_six_part_two_complete := false
var _act_six_active_part := ""
var _act_six_return_watchdog := 0.0
var _act_six_frozen_enemies: Array[Node2D] = []
var _shocker_boss_active := false
var _shocker_boss: CharacterBody2D = null
var _shocker_boss_hud: Control = null
var _shocker_boss_bar_fill: ColorRect = null
var _shocker_boss_title_label: Label = null
var _shocker_arena_backdrop: Node2D = null
var _shocker_frozen_enemies: Array[Node2D] = []
var _shocker_frozen_props: Array[Node2D] = []
var _shocker_saved_street_art_visible := true
var _shocker_saved_pizza_sign_visible := true
var _shocker_saved_taxi_visible := true
var _shocker_saved_dumpster_visible := true
var _shocker_saved_taxi_collision_disabled := false
var _shocker_saved_dumpster_collision_disabled := false
var _shocker_saved_player_position := Vector2(720.0, 580.0)
var _shocker_arena_origin_x := 0.0
var _scorpion_boss_active := false
var _scorpion_hunt_active := false
var _scorpion_boss: CharacterBody2D = null
var _scorpion_boss_hud: Control = null
var _scorpion_boss_bar_fill: ColorRect = null
var _scorpion_boss_title_label: Label = null
var _scorpion_arena_backdrop: Node2D = null
var _scorpion_frozen_enemies: Array[Node2D] = []
var _scorpion_frozen_props: Array[Node2D] = []
var _scorpion_saved_street_art_visible := true
var _scorpion_saved_pizza_sign_visible := true
var _scorpion_saved_taxi_visible := true
var _scorpion_saved_dumpster_visible := true
var _scorpion_saved_taxi_collision_disabled := false
var _scorpion_saved_dumpster_collision_disabled := false
var _scorpion_saved_player_position := Vector2(720.0, 580.0)
var _scorpion_arena_origin_x := 0.0
var _act_seven_intro_pending := false
var _act_seven_intro_timer := 0.0
var _act_seven_campaign_active := false
var _act_seven_campaign_complete := false
var _act_eight_active := false
var _act_eight_world_active := false
var _act_seven_story_active := false
var _act_seven_active_story_part := ""
var _act_seven_story_return_watchdog := 0.0
var _act_seven_final_boss_pending := false
var _act_seven_final_boss_launched := false
var _act_seven_final_boss_watchdog := 0.0
var _act_seven_stage := 0
var _act_seven_encounters_cleared := 0
var _act_seven_bystander: Node2D = null
var _act_seven_civilians_rescued := 0
var _act_seven_civilians_lost := 0
var _act_seven_zone_positions: Array[float] = [1540.0, 3320.0, 5260.0]
var _act_seven_zone_triggered: Array[bool] = [false, false, false]
var _act_seven_story_frozen_enemies: Array[Node2D] = []
var _act_seven_facility: Node2D = null
var _act_seven_infiltration_active := false
var _act_seven_infiltration_origin_x := 0.0
var _act_seven_saved_player_position := Vector2(720.0, 580.0)
var _act_seven_saved_street_art_visible := true
var _act_seven_saved_pizza_sign_visible := true
var _act_seven_saved_taxi_visible := true
var _act_seven_saved_dumpster_visible := true
var _act_seven_saved_taxi_collision_disabled := false
var _act_seven_saved_dumpster_collision_disabled := false
var _act_seven_frozen_enemies: Array[Node2D] = []
var _act_seven_frozen_props: Array[Node2D] = []
var _act_seven_infiltration_guards: Array[Node2D] = []
var _act_seven_evidence_collected := 0
var _act_seven_alarm := 0.0
var _act_seven_alarm_triggered := false
var _venom_boss_active := false
var _venom_boss: CharacterBody2D = null
var _venom_boss_hud: Control = null
var _venom_boss_bar_fill: ColorRect = null
var _venom_boss_title_label: Label = null
var _venom_harbor_backdrop: Node2D = null
var _venom_frozen_enemies: Array[Node2D] = []
var _venom_saved_street_art_visible := true
var _venom_saved_pizza_sign_visible := true
var _venom_saved_taxi_visible := true
var _venom_saved_dumpster_visible := true
var _venom_saved_taxi_collision_disabled := false
var _venom_saved_dumpster_collision_disabled := false
var _venom_saved_player_position := Vector2(720.0, 580.0)
var _venom_arena_origin_x := 0.0
var _venom_frozen_props: Array[Node2D] = []
var _act_two_progress := 0
var _act_two_events_completed := 0
var _act_two_frozen_enemies: Array[Node2D] = []


func _ready() -> void:
	add_to_group("main_game")
	game_over_panel.visible = false
	hero_select_panel.visible = true
	btn_spider.pressed.connect(_on_pick_spider)
	btn_iron.pressed.connect(_on_pick_iron)
	camera.global_position = Vector2(540.0, 440.0)
	street_art.set("camera_ref", camera)
	_spawn_street_props()
	_build_extra_hud()
	_pedestrian_manager = PedestrianManagerScene.instantiate() as Node2D
	_pedestrian_manager.name = "PedestrianManager"
	add_child(_pedestrian_manager)
	_pedestrian_manager.setup(self)
	_act_eight_campaign_manager = FiskEndCampaignScript.new()
	_act_eight_campaign_manager.name = "FiskEndCampaign"
	add_child(_act_eight_campaign_manager)
	_act_nine_campaign_manager = MysterioCampaignScript.new()
	_act_nine_campaign_manager.name = "MysterioCampaign"
	add_child(_act_nine_campaign_manager)
	if not GameProgress.experience_gained.is_connected(_on_experience_gained):
		GameProgress.experience_gained.connect(_on_experience_gained)
	var session_action := GameProgress.consume_session_action()
	if session_action == "new_game" or session_action == "load_game":
		hero_select_panel.visible = false
		call_deferred("_start_from_front_end", session_action)


func _start_from_front_end(action: String) -> void:
	if action == "new_game":
		_game_started = false
		wave = 1
		score = 0
		_boss_completed = false
		_start_with_hero("spider_man")
		return
	_restore_from_progress()


func _restore_from_progress() -> void:
	var snapshot: Dictionary = GameProgress.active_snapshot
	_game_started = true
	hero_select_panel.visible = false
	var hero_id := str(snapshot.get("hero_id", GameProgress.profile.get("hero_id", "spider_man")))
	var position := Vector2(float(snapshot.get("position_x", 400.0)), float(snapshot.get("position_y", 580.0)))
	var max_hp_saved := maxi(1, int(snapshot.get("max_hp", 100)))
	var hp_saved := clampi(int(snapshot.get("hp", max_hp_saved)), 1, max_hp_saved)
	var hp_ratio := float(hp_saved) / float(max_hp_saved)
	_spawn_hero(hero_id, position, hp_ratio, int(snapshot.get("hype", 0)), int(snapshot.get("focus", 0)), float(snapshot.get("focus_boost_time", 0.0)))
	wave = maxi(1, int(snapshot.get("wave", 1)))
	score = maxi(0, int(snapshot.get("score", 0)))
	city_reputation = clampi(int(snapshot.get("city_reputation", 0)), 0, 100)
	_boss_completed = bool(snapshot.get("boss_completed", false))
	score_label.text = "ОЧКИ: %d" % score
	if bool(snapshot.get("open_world", false)):
		_activate_open_world()
		_restore_campaign_flags(snapshot)
		if bool(snapshot.get("symbiote_suit", false)) and is_instance_valid(player) and player.has_method("set_symbiote_mode"):
			player.set_symbiote_mode(true)
		camera.global_position = player.global_position + Vector2(0.0, -110.0)
		var restored := ComicPopupScript.new()
		restored.setup(player.global_position + Vector2(0.0, -142.0), "ПРОГРЕСС ВОССТАНОВЛЕН", Color(0.34,0.93,1.0), false, 1.0)
		add_child(restored)
		# Some Act VII cutscenes are intentionally non-saveable. Their safe
		# checkpoints are saved immediately before the cutscene, so replay the
		# matching handoff after restoring the city rather than leaving stage 2/4 idle.
		if _act_seven_campaign_active and _act_seven_stage == 2:
			call_deferred("_start_act_seven_story", "investigation")
		elif _act_seven_campaign_active and _act_seven_stage == 4:
			call_deferred("_start_act_seven_story", "boss_gate")
	else:
		_spawn_wave(wave)


func _restore_campaign_flags(snapshot: Dictionary) -> void:
	var flags: Dictionary = snapshot.get("act_flags", {})
	for property in get_property_list():
		var property_name := str(property.get("name", ""))
		if flags.has(property_name):
			set(property_name, flags[property_name])
	if snapshot.has("gang_zone_triggered"):
		_gang_zone_triggered.clear()
		for value in snapshot["gang_zone_triggered"]:
			_gang_zone_triggered.append(bool(value))
	if snapshot.has("act_seven_zone_triggered"):
		_act_seven_zone_triggered.clear()
		for value in snapshot["act_seven_zone_triggered"]:
			_act_seven_zone_triggered.append(bool(value))
	if snapshot.has("bandit_rewarded_zones"):
		_bandit_rewarded_zones.clear()
		for value in snapshot["bandit_rewarded_zones"]:
			_bandit_rewarded_zones.append(bool(value))
	if is_instance_valid(_city_events):
		_city_events.player = player
		_city_events.set_enabled(not _act_seven_campaign_active)


func _capture_save_state() -> Dictionary:
	var position: Vector2 = player.global_position if is_instance_valid(player) else Vector2(400.0, 580.0)
	var hp_value: int = int(player.hp) if is_instance_valid(player) else 100
	var max_hp_value: int = int(player.max_hp) if is_instance_valid(player) else 100
	var hype_value: int = int(player.hype) if is_instance_valid(player) else 0
	var focus_value: int = int(player.get("focus")) if is_instance_valid(player) else 0
	var focus_boost_time: float = float(player.get("focus_boost_timer")) if is_instance_valid(player) else 0.0
	var symbiote: bool = bool(player.get("symbiote_suit")) if is_instance_valid(player) else false
	var flags: Dictionary = {}
	for property in get_property_list():
		var property_name := str(property.get("name", ""))
		var property_type := int(property.get("type", TYPE_NIL))
		if property_name.begins_with("_act_") and property_type in [TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_STRING]:
			flags[property_name] = get(property_name)
	flags["_first_venom_scene_done"] = _first_venom_scene_done
	return {
		"mission": _current_mission_label(),
		"hero_id": current_hero_id,
		"position_x": position.x,
		"position_y": position.y,
		"hp": hp_value,
		"max_hp": max_hp_value,
		"hype": hype_value,
		"focus": focus_value,
		"focus_boost_time": focus_boost_time,
		"wave": wave,
		"score": score,
		"city_reputation": city_reputation,
		"open_world": _open_world_active,
		"boss_completed": _boss_completed,
		"symbiote_suit": symbiote,
		"act_flags": flags,
		"gang_zone_triggered": _gang_zone_triggered.duplicate(),
		"act_seven_zone_triggered": _act_seven_zone_triggered.duplicate(),
		"bandit_rewarded_zones": _bandit_rewarded_zones.duplicate()
	}


func _current_mission_label() -> String:
	if _act_seven_campaign_active:
		return "АКТ VII  •  ЭТАП %d" % _act_seven_stage
	if _act_six_campaign_started and not _act_six_campaign_complete:
		return "АКТ VI  •  ГОРОД ПОМНИТ"
	if _act_five_campaign_started and not _act_five_campaign_complete:
		return "АКТ V  •  ЦЕНА ГЕРОИЗМА"
	if _act_four_campaign_started and not _act_four_campaign_complete:
		return "АКТ IV  •  ECHO"
	if _act_three_started and not _act_three_campaign_complete:
		return "АКТ III  •  ОХОТА"
	if _act_two_progress > 0:
		return "АКТ II  •  СИМБИОТ"
	return "НЬЮ-ЙОРК  •  СВОБОДНЫЙ ГОРОД" if _open_world_active else "АКТ I  •  ЧЁРНЫЙ ПРИЛИВ"


func _can_save_now() -> bool:
	if not GameProgress.has_active_slot() or not _game_started or not is_instance_valid(player) or player.is_dead:
		return false
	if _gang_encounter_active or _boss_active or _venom_boss_active or _shocker_boss_active or _scorpion_boss_active or _scorpion_hunt_active or _act_eight_active or _act_nine_active:
		return false
	if _act_two_segment_active or _act_three_segment_active or _act_four_segment_active or _act_five_segment_active or _act_six_segment_active or _act_seven_story_active or _act_seven_infiltration_active:
		return false
	if _act_six_world_scene_active or _first_venom_scene_started:
		return false
	if is_instance_valid(_street_story) and _street_story.visible:
		return false
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and not enemy.is_dead and not enemy.is_queued_for_deletion():
			return false
	return true


func _autosave_checkpoint() -> void:
	if _can_save_now():
		GameProgress.save_game(_capture_save_state())


func _open_pause_menu() -> void:
	if _academy_active or is_instance_valid(_pause_menu) or _debug_story_preview or _debug_boss_preview:
		return
	_pause_menu = PauseMenuScene.instantiate() as Control
	_pause_menu.main_scene = self
	hud_layer.add_child(_pause_menu)
	get_tree().paused = true


func _can_open_gadget_lab() -> bool:
	if not _game_started or current_hero_id != "spider_man" or not is_instance_valid(player) or player.is_dead:
		return false
	if _academy_active or _debug_story_preview or _debug_boss_preview:
		return false
	if is_instance_valid(_pause_menu) or is_instance_valid(_gadget_lab) or is_instance_valid(_skill_tree_menu):
		return false
	if _act_two_segment_active or _act_three_segment_active or _act_four_segment_active or _act_five_segment_active or _act_six_segment_active or _act_six_world_scene_active or _act_seven_story_active or _act_seven_infiltration_active:
		return false
	if is_instance_valid(_street_story) and _street_story.visible:
		return false
	return true


func _open_gadget_lab() -> void:
	if not _can_open_gadget_lab():
		return
	_gadget_lab = GadgetLabScript.new()
	_gadget_lab.name = "GadgetLab"
	_gadget_lab.main_scene = self
	_gadget_lab.closed.connect(_on_gadget_lab_closed)
	hud_layer.add_child(_gadget_lab)
	get_tree().paused = true


func _on_gadget_lab_closed() -> void:
	_gadget_lab = null
	get_tree().paused = false


func open_combat_academy() -> void:
	if _academy_active or not _game_started or not is_instance_valid(player) or player.is_dead:
		return
	if _debug_story_preview or _debug_boss_preview or _boss_active or _venom_boss_active or _shocker_boss_active or _scorpion_boss_active or _scorpion_hunt_active or _gang_encounter_active:
		return
	if _act_two_segment_active or _act_three_segment_active or _act_four_segment_active or _act_five_segment_active or _act_six_segment_active or _act_six_world_scene_active or _act_seven_story_active or _act_seven_infiltration_active:
		return
	var story_node := _street_story as CanvasItem
	if is_instance_valid(story_node) and story_node.visible:
		return

	_academy_active = true
	_academy_frozen_nodes.clear()
	_academy_frozen_ids.clear()
	_academy_saved_player = {
		"position": player.global_position,
		"velocity": player.velocity,
		"hp": int(player.get("hp")),
		"hype": int(player.get("hype")),
		"focus": int(player.get("focus")),
		"focus_boost_time": float(player.get("focus_boost_timer")),
		"combo_count": int(player.get("_hit_combo_count")),
		"combo_expire": float(player.get("_hit_combo_expire")) if player.get("_hit_combo_expire") != null else 0.0,
		"counter_buff": bool(player.get("_counter_buff")) if player.get("_counter_buff") != null else false,
		"symbiote_suit": bool(player.get("symbiote_suit")) if _academy_has_property(player,"symbiote_suit") else false,
		"symbiote_rage": float(player.get("symbiote_rage")) if _academy_has_property(player,"symbiote_rage") else 0.0,
		"symbiote_overdrive": float(player.get("symbiote_overdrive_timer")) if _academy_has_property(player,"symbiote_overdrive_timer") else 0.0,
	}
	_academy_saved_camera = camera.global_position
	_academy_saved_wave_label = wave_label.text
	_academy_saved_street_art_visible = street_art.visible
	street_art.visible = false

	# Freeze every active world actor/projectile and remove combat targets from the
	# live groups so training hits can only register against the practice dummy.
	for group_name in ["enemies","props","pedestrians"]:
		for node in get_tree().get_nodes_in_group(group_name):
			_academy_freeze_node(node)
	for child in get_children():
		if child == player or child == hud_layer or child == camera or child == street_art:
			continue
		if str(child.name) in ["FloorBody","TaxiPlatform","DumpsterPlatform"]:
			continue
		_academy_freeze_node(child)
	if is_instance_valid(_pedestrian_manager):
		_academy_freeze_node(_pedestrian_manager)

	if is_instance_valid(_pause_menu):
		_pause_menu.queue_free()
		_pause_menu = null
	_skill_tree_menu = null

	_academy_rooftop = AcademyRooftopScene.instantiate() as Node2D
	_academy_rooftop.name = "AcademyRooftop"
	_academy_rooftop.set("time_source", street_art)
	_academy_rooftop.set("camera_ref", camera)
	_academy_rooftop.set("player_ref", player)
	add_child(_academy_rooftop)
	player.global_position = Vector2(950.0, 560.0)
	player.velocity = Vector2.ZERO

	_academy_dummy = TrainingDummyScene.instantiate() as Node2D
	_academy_dummy.name = "AcademyTrainingDummy"
	add_child(_academy_dummy)
	_academy_dummy.global_position = player.global_position + Vector2(float(player.get("facing")) * 190.0, 0.0)

	_academy_overlay = CombatAcademyScene.instantiate() as Control
	_academy_overlay.set("main_scene", self)
	_academy_overlay.set("player", player)
	_academy_overlay.set("dummy", _academy_dummy)
	hud_layer.add_child(_academy_overlay)

	player.set("hp", int(player.get("max_hp")))
	player.set("hype", int(player.get("max_hype")))
	player.set("focus", int(player.get("max_focus")))
	player.set("focus_boost_timer", 0.0)
	if player.has_signal("focus_changed"):
		player.emit_signal("focus_changed", int(player.get("focus")), int(player.get("max_focus")), 0.0)
	if player.has_method("_emit_rage_changed"):
		player.call("_emit_rage_changed")
	player.emit_signal(
		"stats_changed",
		int(player.get("hp")),
		int(player.get("max_hp")),
		int(player.get("_hit_combo_count")),
		int(player.get("hype")),
		int(player.get("max_hype"))
	)
	player.velocity = Vector2.ZERO
	if is_instance_valid(_pedestrian_manager):
		_pedestrian_manager.set_process(false)
	get_tree().paused = false
	update_academy_camera()
	if is_instance_valid(_academy_rooftop):
		_academy_rooftop.call("reset_parallax_origin")


func _academy_freeze_node(node: Node) -> void:
	if not is_instance_valid(node) or node == player or node == hud_layer or node == camera or node == street_art:
		return
	var instance_id := node.get_instance_id()
	if _academy_frozen_ids.has(instance_id):
		return
	_academy_frozen_ids[instance_id] = true
	var state: Dictionary = {
		"node": node,
		"process": node.is_processing(),
		"physics": node.is_physics_processing(),
		"input": node.is_processing_input(),
		"enemy_group": node.is_in_group("enemies"),
		"props_group": node.is_in_group("props"),
	}
	if node is CanvasItem:
		state["visible"] = (node as CanvasItem).visible
	if node is CollisionObject2D:
		var collision := node as CollisionObject2D
		state["collision_layer"] = collision.collision_layer
		state["collision_mask"] = collision.collision_mask
	_academy_frozen_nodes.append(state)
	node.set_process(false)
	node.set_physics_process(false)
	node.set_process_input(false)
	if node is CanvasItem:
		(node as CanvasItem).visible = false
	if node is CollisionObject2D:
		var frozen_collision := node as CollisionObject2D
		frozen_collision.collision_layer = 0
		frozen_collision.collision_mask = 0
	if bool(state["enemy_group"]):
		node.remove_from_group("enemies")
	if bool(state["props_group"]):
		node.remove_from_group("props")


func _academy_has_property(target: Object, property_name: String) -> bool:
	for property in target.get_property_list():
		if str(property.get("name","")) == property_name:
			return true
	return false


func update_academy_camera() -> void:
	if _academy_active and is_instance_valid(player):
		camera.global_position = player.global_position + Vector2(0.0, -110.0)


func end_combat_academy() -> void:
	if not _academy_active:
		return
	_academy_active = false
	if is_instance_valid(_academy_overlay):
		_academy_overlay.queue_free()
	_academy_overlay = null
	if is_instance_valid(_academy_dummy):
		_academy_dummy.queue_free()
	_academy_dummy = null
	if is_instance_valid(_academy_rooftop):
		_academy_rooftop.queue_free()
	_academy_rooftop = null
	street_art.visible = _academy_saved_street_art_visible

	if is_instance_valid(player):
		player.global_position = _academy_saved_player.get("position", player.global_position)
		player.velocity = _academy_saved_player.get("velocity", Vector2.ZERO)
		player.set("hp", int(_academy_saved_player.get("hp", player.get("hp"))))
		player.set("hype", int(_academy_saved_player.get("hype", player.get("hype"))))
		player.set("focus", int(_academy_saved_player.get("focus", player.get("focus"))))
		player.set("focus_boost_timer", float(_academy_saved_player.get("focus_boost_time", 0.0)))
		if player.has_signal("focus_changed"):
			player.emit_signal("focus_changed", int(player.get("focus")), int(player.get("max_focus")), float(player.get("focus_boost_timer")))
		if _academy_has_property(player, "_hit_combo_count"):
			player.set("_hit_combo_count", int(_academy_saved_player.get("combo_count", 0)))
		if _academy_has_property(player, "_hit_combo_expire"):
			player.set("_hit_combo_expire", float(_academy_saved_player.get("combo_expire", 0.0)))
		if _academy_has_property(player, "_counter_buff"):
			player.set("_counter_buff", bool(_academy_saved_player.get("counter_buff", false)))
		if player.has_method("set_symbiote_mode"):
			player.call("set_symbiote_mode", bool(_academy_saved_player.get("symbiote_suit", false)))
			if player.get("symbiote_rage") != null:
				player.set("symbiote_rage", float(_academy_saved_player.get("symbiote_rage", 0.0)))
			if player.get("symbiote_overdrive_timer") != null:
				player.set("symbiote_overdrive_timer", float(_academy_saved_player.get("symbiote_overdrive", 0.0)))
			if player.has_method("_emit_rage_changed"):
				player.call("_emit_rage_changed")
		player.emit_signal(
			"stats_changed",
			int(player.get("hp")),
			int(player.get("max_hp")),
			int(player.get("_hit_combo_count")),
			int(player.get("hype")),
			int(player.get("max_hype"))
		)

	for state in _academy_frozen_nodes:
		var node := state.get("node") as Node
		if not is_instance_valid(node):
			continue
		node.set_process(bool(state.get("process", false)))
		node.set_physics_process(bool(state.get("physics", false)))
		node.set_process_input(bool(state.get("input", false)))
		if node is CanvasItem and state.has("visible"):
			(node as CanvasItem).visible = bool(state["visible"])
		if node is CollisionObject2D:
			var collision := node as CollisionObject2D
			collision.collision_layer = int(state.get("collision_layer", collision.collision_layer))
			collision.collision_mask = int(state.get("collision_mask", collision.collision_mask))
		if bool(state.get("enemy_group", false)):
			node.add_to_group("enemies")
		if bool(state.get("props_group", false)):
			node.add_to_group("props")

	_academy_frozen_nodes.clear()
	_academy_frozen_ids.clear()
	if is_instance_valid(_pedestrian_manager):
		_pedestrian_manager.set_process(true)
	camera.global_position = _academy_saved_camera
	wave_label.text = _academy_saved_wave_label
	_academy_saved_player.clear()
	get_tree().paused = false


func _open_skill_tree() -> void:
	if _academy_active or is_instance_valid(_skill_tree_menu) or _debug_story_preview or _debug_boss_preview:
		return
	# Skill purchases persist the latest safe world checkpoint with the profile.
	if _can_save_now():
		GameProgress.active_snapshot = _capture_save_state()
	_skill_tree_menu = SkillTreeScene.instantiate() as Control
	_skill_tree_menu.closed.connect(_on_skill_tree_closed)
	hud_layer.add_child(_skill_tree_menu)


func _on_skill_tree_closed() -> void:
	_skill_tree_menu = null


func _on_experience_gained(amount: int, levelled_up: bool) -> void:
	if not is_instance_valid(player) or not _game_started:
		return
	if levelled_up:
		var popup := ComicPopupScript.new()
		popup.setup(player.global_position + Vector2(0.0,-172.0), "УРОВЕНЬ ПОВЫШЕН!  •  +1 ОЧКО НАВЫКОВ", Color(0.35,0.94,1.0), false, 1.25)
		add_child(popup)
	else:
		var popup := ComicPopupScript.new()
		popup.setup(player.global_position + Vector2(0.0,-112.0), "+%d XP" % amount, Color(0.68,0.86,1.0), false, 0.55)
		add_child(popup)


func _build_extra_hud() -> void:
	_rage_label = Label.new()
	_rage_label.position = Vector2(0.0, 132.0)
	_rage_label.size = Vector2(320.0, 23.0)
	_rage_label.add_theme_font_size_override("font_size", 15)
	_rage_label.add_theme_color_override("font_color", Color(0.82, 0.87, 0.96))
	_rage_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_rage_label.add_theme_constant_override("outline_size", 4)
	_rage_label.text = "ЯРОСТЬ СИМБИОТА: 0%"
	_rage_label.visible = false
	$HUD/TopLeft.add_child(_rage_label)

	_rage_back = ColorRect.new()
	_rage_back.position = Vector2(0.0, 156.0)
	_rage_back.size = Vector2(240.0, 10.0)
	_rage_back.color = Color(0.045, 0.05, 0.075, 0.96)
	_rage_back.visible = false
	$HUD/TopLeft.add_child(_rage_back)
	_rage_fill = ColorRect.new()
	_rage_fill.position = Vector2(3.0, 3.0)
	_rage_fill.size = Vector2(234.0, 4.0)
	_rage_fill.color = Color(0.12, 0.48, 0.82)
	_rage_back.add_child(_rage_fill)

	_focus_label = Label.new()
	_focus_label.position = Vector2(0.0, 181.0)
	_focus_label.size = Vector2(360.0, 22.0)
	_focus_label.add_theme_font_size_override("font_size", 14)
	_focus_label.add_theme_color_override("font_color", Color(0.70, 0.91, 1.0))
	_focus_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_focus_label.add_theme_constant_override("outline_size", 4)
	_focus_label.text = "ФОКУС: 0%  •  H — ЛЕЧЕНИЕ  /  T — УСИЛЕНИЕ"
	$HUD/TopLeft.add_child(_focus_label)

	_focus_back = ColorRect.new()
	_focus_back.position = Vector2(0.0, 205.0)
	_focus_back.size = Vector2(240.0, 11.0)
	_focus_back.color = Color(0.025, 0.055, 0.095, 0.97)
	$HUD/TopLeft.add_child(_focus_back)
	_focus_fill = ColorRect.new()
	_focus_fill.position = Vector2(2.0, 2.0)
	_focus_fill.size = Vector2(0.0, 7.0)
	_focus_fill.color = Color(0.24, 0.82, 1.0)
	_focus_back.add_child(_focus_fill)

	_world_event_label = Label.new()
	_world_event_label.position = Vector2(210.0, 78.0)
	_world_event_label.size = Vector2(860.0, 34.0)
	_world_event_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_world_event_label.add_theme_font_size_override("font_size", 20)
	_world_event_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.36))
	_world_event_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_world_event_label.add_theme_constant_override("outline_size", 5)
	_world_event_label.visible = false
	hud_layer.add_child(_world_event_label)

	_news_headline_label = Label.new()
	_news_headline_label.position = Vector2(210.0, 116.0)
	_news_headline_label.size = Vector2(860.0, 30.0)
	_news_headline_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_news_headline_label.add_theme_font_size_override("font_size", 15)
	_news_headline_label.add_theme_color_override("font_color", Color(0.78, 0.88, 0.98))
	_news_headline_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_news_headline_label.add_theme_constant_override("outline_size", 4)
	_news_headline_label.visible = false
	hud_layer.add_child(_news_headline_label)


func _on_pick_spider() -> void:
	_start_with_hero("spider_man")


func _on_pick_iron() -> void:
	_start_with_hero("iron_man")


func _start_with_hero(hero_id: String) -> void:
	if _game_started:
		return
	_game_started = true
	hero_select_panel.visible = false
	_spawn_hero(hero_id, Vector2(400.0, 580.0), 1.0, 0)
	_spawn_wave(wave)


func _spawn_hero(hero_id: String, pos: Vector2, hp_ratio: float, start_hype: int, start_focus: int = 0, start_focus_boost: float = 0.0) -> void:
	if is_instance_valid(player):
		player.queue_free()
	current_hero_id = hero_id
	var scene: PackedScene = SpiderManScene if hero_id == "spider_man" else IronManScene
	player = scene.instantiate()
	player.global_position = pos
	player.main_scene = self
	player.stats_changed.connect(_on_player_stats_changed)
	if player.has_signal("combat_action_performed"):
		player.combat_action_performed.connect(_on_player_combat_action_performed)
	_combat_style_system.reset()
	_display_combo_count = 0
	_refresh_combo_display()
	if player.has_signal("focus_changed"):
		player.focus_changed.connect(_on_player_focus_changed)
	player.died.connect(_on_player_died)
	add_child(player)
	player.set_initial_state(hp_ratio, start_hype, start_focus)
	player.set("focus_boost_timer", maxf(0.0, start_focus_boost))
	if player.has_signal("focus_changed"):
		_on_player_focus_changed(int(player.get("focus")), int(player.get("max_focus")), float(player.get("focus_boost_timer")))
	if player.has_signal("rage_changed"):
		player.rage_changed.connect(_on_player_rage_changed)
		_on_player_rage_changed(0, 100, false)
	else:
		_set_rage_hud_visible(false)
	if _boss_active and is_instance_valid(_boss):
		_boss.target_player = player
	_update_hero_ui()
	if _open_world_active and not _gang_encounter_active and not _boss_active and not _venom_boss_active and not _shocker_boss_active and not _scorpion_boss_active and not _scorpion_hunt_active and not _act_two_segment_active and not _act_three_segment_active and not _act_four_segment_active and not _act_five_segment_active and not _act_six_segment_active and not _act_six_world_scene_active and not _act_seven_campaign_active and not _act_seven_story_active and not _act_seven_infiltration_active and not _act_eight_active and not _act_nine_active and not _debug_story_preview and not _debug_boss_preview:
		_set_free_roam_music()


func _update_hero_ui() -> void:
	if current_hero_id == "spider_man":
		hero_label.text = "SPIDER-MAN  [F2: СМЕНА]"
		controls_hint.text = "A/D: Бег | W/Space: Прыжок | J: Комбо • W+J: Подброс • S+J в воздухе: Slam | K: Паутина | E: Стянуть/бросить | 1–4: Гаджет | R: Применить | Tab: Снаряжение | F2: Герой"
		if is_instance_valid(player) and player.get("symbiote_suit") == true:
			hero_label.text = "SPIDER-MAN  •  SYMBIOTE"
			controls_hint.text = "A/D: Бег | Space: Прыжок | J: Комбо • W+J: Подброс | K: Паутина | E: Стянуть/бросить | 1–4: Гаджет | R: Применить | V: Щупальце | B: Щит | Tab: Снаряжение | F2: Герой"
	else:
		hero_label.text = "IRON MAN  [F2: СМЕНА]"
		controls_hint.text = "A/D: Движение | W/Space: Полёт | J: Комбо | K: Репульсор | Shift: Таран | E: Ракета | F2: СМЕНА ГЕРОЯ"
	_set_rage_hud_visible(current_hero_id == "spider_man" and is_instance_valid(player) and bool(player.get("symbiote_suit")))


func _set_rage_hud_visible(visible: bool) -> void:
	if is_instance_valid(_rage_label):
		_rage_label.visible = visible
	if is_instance_valid(_rage_back):
		_rage_back.visible = visible


func _on_player_rage_changed(rage: int, max_rage: int, dangerous: bool) -> void:
	if not is_instance_valid(_rage_label) or not is_instance_valid(_rage_fill):
		return
	var has_symbiote := is_instance_valid(player) and current_hero_id == "spider_man" and bool(player.get("symbiote_suit"))
	_set_rage_hud_visible(has_symbiote)
	if not has_symbiote:
		return
	var ratio := clampf(float(rage) / float(maxi(1, max_rage)), 0.0, 1.0)
	_rage_label.text = "ЯРОСТЬ СИМБИОТА: %d%s  %s" % [rage, "%", "• СРЫВ КОНТРОЛЯ" if dangerous else ""]
	_rage_fill.size.x = 234.0 * ratio
	_rage_fill.color = Color(0.88, 0.14, 0.16) if dangerous else Color(0.12, 0.48, 0.82)


func _input(event: InputEvent) -> void:
	if _academy_active:
		return
	# F10 is handled here. Story return input is deliberately left to the
	# StorySequence Control so its real GUI button and keyboard handler run first,
	# but every path below funnels into the same exit_developer_preview().
	if not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	if key_event.keycode == KEY_TAB:
		if is_instance_valid(_gadget_lab):
			if _gadget_lab.visible:
				_gadget_lab.call("_close")
				get_viewport().set_input_as_handled()
				return
			return
		if is_instance_valid(_skill_tree_menu):
			return
		if _can_open_gadget_lab():
			_open_gadget_lab()
		get_viewport().set_input_as_handled()
		return
	if key_event.keycode == KEY_N and _game_started and is_instance_valid(player) and not _debug_story_preview and not _debug_boss_preview:
		if is_instance_valid(_gadget_lab) and _gadget_lab.visible:
			_gadget_lab.call("_open_skill_tree")
		elif not is_instance_valid(_gadget_lab):
			_open_skill_tree()
		get_viewport().set_input_as_handled()
		return
	if key_event.keycode == KEY_ESCAPE and _game_started and is_instance_valid(player) and not _debug_story_preview and not _debug_boss_preview:
		if is_instance_valid(_gadget_lab):
			if _gadget_lab.visible:
				_gadget_lab.call("_close")
				get_viewport().set_input_as_handled()
				return
			return
		if is_instance_valid(_skill_tree_menu):
			return
		_open_pause_menu()
		get_viewport().set_input_as_handled()
		return
	if key_event.keycode == KEY_F10:
		if _debug_story_preview or _debug_boss_preview:
			# The sandbox exit must also work when the preview node is already
			# gone (Venom boss gate) or its signal never reached Main.
			exit_developer_preview("F10")
			get_viewport().set_input_as_handled()
		elif _game_started and is_instance_valid(player):
			# F10 is a city-level tool and works in every live state: free city,
			# campaign story and boss fight. Whatever owns the screen is paused
			# underneath and the campaign is re-armed on exit, so a developer
			# jump can never strand the story.
			_open_openworld_debug_panel()
			get_viewport().set_input_as_handled()
	elif key_event.keycode == KEY_ESCAPE and (_debug_story_preview or _debug_boss_preview):
		# Keyboard fallback in case the preview node cannot receive input.
		exit_developer_preview("ESC")
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if _academy_active:
		return
	# Fallback only after Controls had a chance to process the actual button.
	# This preserves the Button.pressed signal and prevents _input from eating
	# the mouse click before Godot's GUI phase.
	var wants_return := false
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		wants_return = mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT
	elif event is InputEventKey:
		var return_key := event as InputEventKey
		wants_return = return_key.pressed and not return_key.echo and return_key.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_J, KEY_Z, KEY_SPACE]
	if not wants_return or not is_instance_valid(_street_story):
		return
	if _street_story.has_method("_is_returnable_stage") and bool(_street_story.call("_is_returnable_stage")):
		_street_story.call("_finish_returnable_story")
		get_viewport().set_input_as_handled()



func _capture_act_eight_debug_state() -> void:
	_debug_act_eight_state.clear()
	var state: Dictionary = {}

	if is_instance_valid(player):
		state["player"] = {
			"node": player,
			"position": player.global_position,
			"velocity": player.velocity,
			"visible": player.visible,
			"process": player.is_processing(),
			"physics": player.is_physics_processing(),
			"input": player.is_processing_input()
		}

	if is_instance_valid(camera):
		state["camera"] = {
			"node": camera,
			"position": camera.global_position,
			"zoom": camera.zoom,
			"limit_left": camera.limit_left,
			"limit_top": camera.limit_top,
			"limit_right": camera.limit_right,
			"limit_bottom": camera.limit_bottom
		}

	var hud_states: Array[Dictionary] = []
	for node in [
		$HUD/TopLeft, $HUD/TopRight, $HUD/TopCenter, $HUD/ControlsHint,
		_world_event_label, _news_headline_label,
		_boss_hud, _venom_boss_hud, _shocker_boss_hud
	]:
		if is_instance_valid(node) and node is CanvasItem:
			hud_states.append({"node": node, "visible": (node as CanvasItem).visible})
	state["hud"] = hud_states

	var city_states: Array[Dictionary] = []
	for node in [street_art, get_node_or_null("PizzaSign"), get_node_or_null("TaxiPlatform"), get_node_or_null("DumpsterPlatform")]:
		if not is_instance_valid(node):
			continue
		var entry: Dictionary = {"node": node}
		if node is CanvasItem:
			entry["visible"] = (node as CanvasItem).visible
		if node is CollisionObject2D:
			entry["layer"] = (node as CollisionObject2D).collision_layer
			entry["mask"] = (node as CollisionObject2D).collision_mask
		city_states.append(entry)
	state["city"] = city_states

	var shape_states: Array[Dictionary] = []
	for path in ["TaxiPlatform/TaxiShape", "DumpsterPlatform/DumpsterShape"]:
		var shape := get_node_or_null(path) as CollisionShape2D
		if is_instance_valid(shape):
			shape_states.append({"node": shape, "disabled": shape.disabled})
	state["collision_shapes"] = shape_states

	var enemy_states: Array[Dictionary] = []
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and not enemy.is_queued_for_deletion() and not enemy.is_dead:
			enemy_states.append({
				"node": enemy,
				"process": enemy.is_processing(),
				"physics": enemy.is_physics_processing(),
				"input": enemy.is_processing_input(),
				"visible": enemy.visible if enemy is CanvasItem else true
			})
	state["enemies"] = enemy_states

	state["time_scale"] = Engine.time_scale
	if is_instance_valid(_act_eight_campaign_manager) and _act_eight_campaign_manager.has_method("suspend_for_developer_preview"):
		state["manager"] = _act_eight_campaign_manager.call("suspend_for_developer_preview")
	_debug_act_eight_state = state
	# The picker is not part of the Fisk slow-motion setpiece.
	Engine.time_scale = 1.0


func _restore_act_eight_debug_state() -> void:
	if _debug_act_eight_state.is_empty():
		return
	var state := _debug_act_eight_state

	for entry in state.get("city", []):
		var node_value: Variant = entry.get("node")
		if not is_instance_valid(node_value) or not node_value is Node:
			continue
		var node := node_value as Node
		if node is CanvasItem and entry.has("visible"):
			(node as CanvasItem).visible = bool(entry["visible"])
		if node is CollisionObject2D:
			(node as CollisionObject2D).collision_layer = int(entry.get("layer", 0))
			(node as CollisionObject2D).collision_mask = int(entry.get("mask", 0))

	for entry in state.get("collision_shapes", []):
		var shape_value: Variant = entry.get("node")
		if not is_instance_valid(shape_value) or not shape_value is CollisionShape2D:
			continue
		var shape := shape_value as CollisionShape2D
		shape.set_deferred("disabled", bool(entry.get("disabled", false)))

	for entry in state.get("enemies", []):
		var enemy_value: Variant = entry.get("node")
		if not is_instance_valid(enemy_value) or not enemy_value is Node:
			continue
		var enemy := enemy_value as Node
		if enemy.is_queued_for_deletion():
			continue
		enemy.set_process(bool(entry.get("process", false)))
		enemy.set_physics_process(bool(entry.get("physics", false)))
		enemy.set_process_input(bool(entry.get("input", false)))
		if enemy is CanvasItem:
			(enemy as CanvasItem).visible = bool(entry.get("visible", true))
	_debug_frozen_enemies.clear()

	for entry in state.get("hud", []):
		var node_value: Variant = entry.get("node")
		if not is_instance_valid(node_value) or not node_value is CanvasItem:
			continue
		var node := node_value as CanvasItem
		node.visible = bool(entry.get("visible", true))

	var camera_state: Dictionary = state.get("camera", {})
	var camera_value: Variant = camera_state.get("node")
	if is_instance_valid(camera_value) and camera_value is Camera2D:
		var saved_camera := camera_value as Camera2D
		saved_camera.zoom = camera_state.get("zoom", Vector2.ONE)
		saved_camera.limit_left = int(camera_state.get("limit_left", saved_camera.limit_left))
		saved_camera.limit_top = int(camera_state.get("limit_top", saved_camera.limit_top))
		saved_camera.limit_right = int(camera_state.get("limit_right", saved_camera.limit_right))
		saved_camera.limit_bottom = int(camera_state.get("limit_bottom", saved_camera.limit_bottom))
		saved_camera.global_position = camera_state.get("position", saved_camera.global_position)
		saved_camera.reset_smoothing()

	var player_state: Dictionary = state.get("player", {})
	var player_value: Variant = player_state.get("node")
	if is_instance_valid(player_value) and player_value is CharacterBody2D:
		var saved_player := player_value as CharacterBody2D
		saved_player.global_position = player_state.get("position", saved_player.global_position)
		saved_player.velocity = player_state.get("velocity", saved_player.velocity)
		saved_player.visible = bool(player_state.get("visible", true))
		saved_player.set_process(bool(player_state.get("process", true)))
		saved_player.set_physics_process(bool(player_state.get("physics", true)))
		saved_player.set_process_input(bool(player_state.get("input", true)))

	if is_instance_valid(_act_eight_campaign_manager) and _act_eight_campaign_manager.has_method("resume_after_developer_preview"):
		_act_eight_campaign_manager.call("resume_after_developer_preview", state.get("manager", {}))
	Engine.time_scale = float(state.get("time_scale", 1.0))
	_debug_act_eight_state.clear()


func _open_openworld_debug_panel() -> void:
	if not _game_started or not is_instance_valid(player) or _debug_story_preview or _debug_boss_preview:
		return
	# F10 is a sandbox overlay. Preserve every pending campaign beat and the
	# current city-event/music state; Main's timers are paused while previewing.
	# It can be opened from the free city, from a live campaign story and from a
	# boss fight: the campaign content that owns the screen is paused (never
	# detached) and the exit path cancels and re-arms it.
	_debug_saved_city_events_enabled = is_instance_valid(_city_events) and bool(_city_events.get("_enabled"))
	_debug_saved_music_theme = "heroic_city"
	var sound_node := get_node_or_null("/root/SoundFX")
	if sound_node != null:
		var active_theme: Variant = sound_node.get("_current_music")
		if active_theme is String and not active_theme.is_empty():
			_debug_saved_music_theme = active_theme
	_debug_paused_kind = _detect_debug_interruption()
	_debug_paused_story = null
	if _debug_paused_kind == "act_eight":
		_capture_act_eight_debug_state()
	elif _debug_paused_kind == "act_nine":
		_debug_act_nine_state.clear()
		if is_instance_valid(_act_nine_campaign_manager) and _act_nine_campaign_manager.has_method("suspend_for_developer_preview"):
			_debug_act_nine_state = _act_nine_campaign_manager.call("suspend_for_developer_preview")
	_debug_paused_part = _act_two_part if _debug_paused_kind == "act_two" else (_act_six_active_part if _debug_paused_kind == "act_six" else "")
	if _debug_paused_kind == "act_one_story":
		var legacy_story := hud_layer.get_node_or_null("StorySequence")
		if legacy_story is Control and not legacy_story.is_queued_for_deletion():
			_debug_paused_story = legacy_story as Control
	elif _debug_paused_kind in ["first_venom", "act_two", "act_three", "act_four", "act_five", "act_six"] and is_instance_valid(_street_story):
		_debug_paused_story = _street_story
	if is_instance_valid(_debug_paused_story):
		_debug_paused_story.visible = false
		_debug_paused_story.set_process(false)
		_debug_paused_story.set_process_input(false)
	# F10 starts a separate sandbox scene. Remove a campaign-owned K-7 setpiece
	# first so it cannot leak into an unrelated preview stage.
	_clear_act_six_environment()
	_debug_return_watchdog = 0.0
	_debug_story_preview = true
	_debug_frozen_enemies.clear()
	player.visible = false
	player.set_process(false)
	player.set_physics_process(false)
	player.set_process_input(false)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and not enemy.is_dead:
			_debug_frozen_enemies.append(enemy)
			enemy.set_process(false)
			enemy.set_physics_process(false)
	for boss_hud in [_boss_hud, _venom_boss_hud, _shocker_boss_hud]:
		if is_instance_valid(boss_hud):
			(boss_hud as Control).visible = false
	$HUD/TopLeft.visible = false
	$HUD/TopRight.visible = false
	$HUD/TopCenter.visible = false
	$HUD/ControlsHint.visible = false
	if is_instance_valid(_world_event_label):
		_world_event_label.visible = false
	if is_instance_valid(_news_headline_label):
		_news_headline_label.visible = false
	_street_story = StorySequenceScene.instantiate() as Control
	_street_story.name = "WorldDeveloperPreview"
	_street_story.symbiote_patrol_started.connect(_on_debug_preview_finished)
	_street_story.venom_bugle_story_finished.connect(_on_debug_preview_finished)
	_street_story.act_two_story_finished.connect(_on_debug_preview_finished)
	_street_story.act_three_story_finished.connect(_on_debug_preview_finished)
	_street_story.act_three_boss_requested.connect(_on_debug_preview_boss_requested)
	_street_story.act_four_story_finished.connect(_on_debug_preview_finished)
	_street_story.act_four_boss_requested.connect(_on_debug_preview_boss_requested.bind(true))
	_street_story.act_five_story_finished.connect(_on_debug_preview_finished)
	_street_story.act_six_story_finished.connect(_on_debug_preview_finished)
	_street_story.act_six_environment_changed.connect(_on_act_six_environment_changed)
	# F9's standalone story preview uses the same real K-7 actors as campaign play.
	# Without these connections, Main built the corridor but left Peter hidden and
	# never instantiated the world-space Venom chase/boss actors.
	_street_story.act_six_chase_started.connect(_on_act_six_chase_started)
	_street_story.act_six_boss_started.connect(_on_act_six_boss_started)
	_street_story.act_six_final_impulse.connect(_on_act_six_final_impulse)
	_street_story.act_six_final_finished.connect(_on_act_six_final_finished)
	_street_story.act_six_part_two_finished.connect(_on_debug_preview_act_six_part_two_finished)
	_street_story.act_seven_story_finished.connect(_on_debug_preview_finished)
	_street_story.act_seven_boss_requested.connect(_on_debug_preview_act_seven_boss_requested)
	_street_story.act_eight_episode_requested.connect(_on_debug_preview_act_eight_episode_requested)
	_street_story.act_nine_episode_requested.connect(_on_debug_preview_act_nine_episode_requested)
	_street_story.act_five_boss_requested.connect(_on_debug_preview_boss_requested.bind(false, true))
	_street_story.developer_session_cancelled.connect(_on_debug_preview_finished)
	hud_layer.add_child(_street_story)
	_street_story.open_developer_panel()


func _detect_debug_interruption() -> String:
	if _act_nine_active:
		return "act_nine"
	# Act VIII owns a separate world and must be resumed in place, not cancelled
	# and re-armed through the city-event system.
	if _act_eight_active:
		return "act_eight"
	# Which campaign owner (if any) has to be cancelled and re-armed when the
	# developer overlay closes. Bosses are checked first: they hide the hero and
	# the HUD too, so they must win over the segment flags.
	if _boss_active:
		return "doc_ock"
	if _shocker_boss_active:
		return "act_five_boss"
	if _venom_boss_active:
		return "act_four_boss" if _venom_boss_act_four else "act_three_boss"
	if _first_venom_scene_started:
		return "first_venom"
	if _act_two_segment_active:
		return "act_two"
	if _act_three_segment_active:
		return "act_three"
	if _act_four_segment_active:
		return "act_four"
	if _act_six_segment_active:
		return "act_six"
	if _act_five_segment_active:
		return "act_five"
	if _act_one_story_active():
		return "act_one_story"
	return ""


func _act_one_story_active() -> bool:
	var story := hud_layer.get_node_or_null("StorySequence")
	return is_instance_valid(story) and not story.is_queued_for_deletion()

func _clear_boss_arena_backdrops() -> void:
	# Remove every lingering copy, including nodes left behind by an earlier
	# interrupted boss handoff. Hide and detach immediately; queue_free alone
	# leaves the Oscorp drawing visible until the end of the frame.
	var arenas: Array[Node] = []
	if is_instance_valid(_boss_arena):
		arenas.append(_boss_arena)
	for arena in get_tree().get_nodes_in_group("boss_arena_backdrop"):
		if is_instance_valid(arena) and not arenas.has(arena):
			arenas.append(arena)
	for arena in find_children("BossArena*", "Node2D", true, false):
		if is_instance_valid(arena) and not arenas.has(arena):
			arenas.append(arena)
	for arena in arenas:
		if not is_instance_valid(arena):
			continue
		if arena is CanvasItem:
			(arena as CanvasItem).visible = false
		arena.set_process(false)
		arena.set_physics_process(false)
		var parent := arena.get_parent()
		if parent != null:
			parent.remove_child(arena)
		arena.queue_free()
	_boss_arena = null


func _ensure_city_player() -> void:
	# A story return must never leave the world with a stale player reference.
	if not is_instance_valid(player) or player.is_queued_for_deletion():
		var existing_player := get_tree().get_first_node_in_group("player")
		if existing_player is CharacterBody2D and not existing_player.is_queued_for_deletion():
			player = existing_player as CharacterBody2D
		else:
			_spawn_hero(current_hero_id, Vector2(720.0, 580.0), 1.0, 0)
	if not is_instance_valid(player):
		push_error("CITY RETURN RECOVERY: unable to restore a player node.")
		return
	if player.get_parent() != self:
		if player.is_inside_tree():
			player.reparent(self)
		else:
			add_child(player)
	player.add_to_group("player")
	player.process_mode = Node.PROCESS_MODE_INHERIT
	player.visible = true
	player.modulate.a = 1.0
	player.self_modulate.a = 1.0
	player.z_index = 15
	player.set_process(true)
	player.set_physics_process(true)
	player.set_process_input(true)
	player.velocity = Vector2.ZERO
	# Keep the last city position, but recover from invalid/off-world coordinates.
	var px := player.global_position.x
	var py := player.global_position.y
	if not is_finite(px) or px < 64.0 or px > 6936.0:
		px = 720.0
	if not is_finite(py) or py < 120.0 or py > 620.0:
		py = 580.0
	player.global_position = Vector2(px, py)


func _restore_interactive_city_state() -> void:
	# One single recovery path is shared by F10 previews and every real story
	# handoff. Restore the scene tree, player, camera, HUD and city systems.
	Engine.time_scale = 1.0
	get_tree().paused = false
	_game_started = true
	_clear_boss_arena_backdrops()
	if _open_world_active or _boss_completed:
		street_art.visible = true
		$PizzaSign.visible = true
		$TaxiPlatform.visible = true
		$DumpsterPlatform.visible = true
		$TaxiPlatform/TaxiShape.set_deferred("disabled", false)
		$DumpsterPlatform/DumpsterShape.set_deferred("disabled", false)
		_spawn_street_props()
	_ensure_city_player()
	if is_instance_valid(player):
		player.visible = true
		player.set_process(true)
		player.set_physics_process(true)
		player.set_process_input(true)
		player.velocity = Vector2.ZERO
	# CanvasLayer visibility is independent of its child Controls. Restore both.
	hud_layer.visible = true
	hero_select_panel.visible = false
	game_over_panel.visible = false
	$HUD/TopLeft.visible = true
	$HUD/TopRight.visible = true
	$HUD/TopCenter.visible = true
	$HUD/ControlsHint.visible = true
	if is_instance_valid(_rage_label):
		_rage_label.visible = current_hero_id == "spider_man" and is_instance_valid(player) and bool(player.get("symbiote_suit"))
	if is_instance_valid(_rage_back):
		_rage_back.visible = _rage_label.visible
	if is_instance_valid(_boss_hud):
		_boss_hud.visible = false
	if is_instance_valid(_venom_boss_hud):
		_venom_boss_hud.visible = false
	if is_instance_valid(_city_events):
		_city_events.player = player
		if _open_world_active:
			_city_events.set_enabled(_pending_city_story_part.is_empty() and not _debug_story_preview and not _act_six_intro_pending)
	if is_instance_valid(player):
		camera.enabled = true
		camera.make_current()
		camera.global_position = player.global_position + Vector2(0.0, -110.0)
		camera.reset_smoothing()
	_update_hero_ui()
	$HUD/TopLeft/HPBack/HPFill.queue_redraw()
	street_art.queue_redraw()


func _restore_city_after_debug_preview() -> void:
	_restore_interactive_city_state()


func _apply_debug_preview_campaign_progress(finished_story: Control) -> String:
	# A completed Act II preview selected through F10 is also a completed
	# campaign beat. Preserve the same next-event progression as a normal run.
	if not is_instance_valid(finished_story):
		return ""
	if not bool(finished_story.get("_act_two_finished_emitted")):
		return ""
	if finished_story.get("_stage") != finished_story.Stage.ACT_TWO_CARD:
		return ""
	var completed_part := str(finished_story.get("_act_two_part"))
	match completed_part:
		"home":
			_act_two_progress = maxi(_act_two_progress, 1)
			if is_instance_valid(player) and player.has_method("set_symbiote_mode"):
				player.set_symbiote_mode(true)
		"eddie":
			_act_two_progress = maxi(_act_two_progress, 2)
			_act_two_events_completed = maxi(_act_two_events_completed, 1)
			if is_instance_valid(player) and player.has_method("set_symbiote_mode"):
				player.set_symbiote_mode(true)
		"harry":
			_act_two_progress = maxi(_act_two_progress, 3)
			_act_two_events_completed = maxi(_act_two_events_completed, 2)
			if is_instance_valid(player) and player.has_method("set_symbiote_mode"):
				player.set_symbiote_mode(true)
		"church", "":
			_act_two_progress = maxi(_act_two_progress, 4)
			_act_two_events_completed = maxi(_act_two_events_completed, 3)
			if is_instance_valid(player) and player.has_method("set_symbiote_mode"):
				player.set_symbiote_mode(false)
	return completed_part


func _show_act_two_city_followup(completed_part: String) -> void:
	if not is_instance_valid(_world_event_label):
		return
	if completed_part == "harry":
		_world_event_label.text = "СЛЕДУЮЩАЯ СЮЖЕТНАЯ ГЛАВА — СТАРАЯ ЦЕРКОВЬ. ЗАВЕРШИ ГОРОДСКОЕ СОБЫТИЕ."
	elif completed_part == "church":
		_world_event_label.text = "ПИТЕР ОСВОБОДИЛСЯ ОТ СИМБИОТА. СЛЕДУЮЩИЙ СЮЖЕТНЫЙ СЛЕД ЖДЁТ В ГОРОДЕ."
	else:
		return
	_world_event_label.visible = true
	_world_event_timer = 8.0


func _on_debug_preview_act_nine_episode_requested(episode_index: int) -> void:
	if not _debug_story_preview or episode_index < 0 or episode_index >= 20:
		return
	exit_developer_preview("act_nine_f10_episode_%02d" % (episode_index + 1))
	if not is_instance_valid(_act_nine_campaign_manager) or not _act_nine_campaign_manager.has_method("debug_jump_to_episode"):
		push_error("F10 Act IX handoff failed: MysterioCampaign is unavailable.")
		return
	var launched := bool(_act_nine_campaign_manager.call("debug_jump_to_episode", episode_index))
	if not launched:
		push_error("F10 Act IX handoff failed: episode %d could not be opened." % (episode_index + 1))
		return
	_write_debug_log("F10 Act IX selected episode %02d: %s" % [episode_index + 1, str(_act_nine_campaign_manager.get("mode"))])


func _on_debug_preview_act_eight_episode_requested(episode_index: int) -> void:
	if not _debug_story_preview or episode_index < 0 or episode_index >= 25:
		return
	# The Act VIII F10 item must enter its real campaign manager/world, not
	# remain as a decorative StorySequence stage. Exiting first restores the
	# suspended campaign (if any) or the live city before the manager rebuilds
	# the requested episode with the canonical gameplay Spider-Man actor.
	exit_developer_preview("act_eight_f10_episode_%02d" % (episode_index + 1))
	_act_seven_campaign_complete = true
	_act_seven_campaign_active = false
	_act_seven_story_active = false
	_act_seven_infiltration_active = false
	if not is_instance_valid(_act_eight_campaign_manager) or not _act_eight_campaign_manager.has_method("debug_jump_to_episode"):
		push_error("F10 Act VIII handoff failed: FiskEndCampaign is unavailable.")
		return
	var launched := bool(_act_eight_campaign_manager.call("debug_jump_to_episode", episode_index))
	if not launched:
		push_error("F10 Act VIII handoff failed: episode %d could not be opened." % (episode_index + 1))
		return
	_write_debug_log("F10 Act VIII selected episode %02d: %s" % [
		episode_index + 1,
		str(_act_eight_campaign_manager.get("mode"))
	])


func _on_debug_preview_act_seven_boss_requested() -> void:
	if not _debug_story_preview or not is_instance_valid(_street_story):
		return
	# The developer picker is a jump into the real final encounter, not a
	# decorative story card. Restore the city and advance the campaign milestone
	# first, then launch the same physical world-space Scorpion used in Act VII.
	exit_developer_preview("act_seven_boss_requested")
	_act_seven_campaign_active = true
	_act_seven_campaign_complete = false
	_act_seven_stage = 4
	_act_seven_intro_pending = false
	_act_seven_final_boss_pending = true
	_act_seven_final_boss_launched = false
	_act_seven_final_boss_watchdog = 0.0
	_pending_city_story_part = ""
	_pending_city_story_timer = 0.0
	_launch_act_seven_final_scorpion("f10_boss_gate")


func _on_debug_preview_boss_requested(act_four_variant: bool = false, act_five_variant: bool = false) -> void:
	if not _debug_story_preview:
		return
	# F10 boss access is a combat sandbox, not a campaign milestone.
	# Preserve the live city state, close the story overlay through the same
	# universal exit, then build the arena beside the untouched city.
	_debug_boss_saved_symbiote_mode = is_instance_valid(player) and current_hero_id == "spider_man" and bool(player.get("symbiote_suit"))
	exit_developer_preview("boss_requested")
	_debug_boss_saved_city_events_enabled = is_instance_valid(_city_events) and bool(_city_events.get("_enabled"))
	_debug_boss_preview = true
	_debug_boss_arena_started = false
	_debug_boss_return_watchdog = 0.0
	if act_five_variant:
		_start_shocker_boss_encounter(true)
		_debug_boss_arena_started = _shocker_boss_active
	else:
		_start_venom_boss_encounter(act_four_variant)
		_debug_boss_arena_started = _venom_boss_active


func _on_debug_preview_finished() -> void:
	# Kept as the one signal/watchdog entry point used by StorySequence.
	exit_developer_preview("preview_finished")


func _on_debug_preview_act_six_part_two_finished() -> void:
	# "Peter surrounded" is a cliffhanger, not an end-of-preview signal.
	# Keep the selected Act VI scene alive and advance to the limiter finale.
	if not _debug_story_preview or not is_instance_valid(_street_story):
		return
	_street_story.call("start_act_six_part_three")
	SoundFX.set_music_theme("echo")


func exit_developer_preview(_reason: String = "") -> bool:
	# ONE universal exit for the F10 sandbox, valid for every story stage:
	# ordinary, interactive, never-ending, lost-signal and the boss gates.
	# The city below is never reloaded. Idempotent: completion signal + F10 +
	# watchdog may all call it safely.
	var had_story_preview := _debug_story_preview
	var had_boss_preview := _debug_boss_preview
	if not had_story_preview and not had_boss_preview:
		return false
	var interrupted_kind := _debug_paused_kind
	var picked_stage := _picked_debug_stage()
	_clear_act_six_environment()
	_debug_story_preview = false
	_debug_boss_preview = false
	_debug_return_watchdog = 0.0
	_debug_boss_return_watchdog = 0.0
	_return_debug_boss_to_city(had_boss_preview)
	if interrupted_kind == "act_nine":
		# Plain F10 resumes live chapter; selected stage jumps are disposable sandboxes.
		_detach_developer_preview_story()
		var act_nine_sandbox := is_instance_valid(_act_nine_campaign_manager) and bool(_act_nine_campaign_manager.get("_developer_preview_mode"))
		if act_nine_sandbox:
			if _act_nine_campaign_manager.has_method("exit_debug_preview_to_city"):
				_act_nine_campaign_manager.call("exit_debug_preview_to_city")
		elif picked_stage >= 0:
			if _act_nine_campaign_manager.has_method("cancel_for_developer_jump"):
				_act_nine_campaign_manager.call("cancel_for_developer_jump")
		else:
			if _act_nine_campaign_manager.has_method("resume_after_developer_preview"):
				_act_nine_campaign_manager.call("resume_after_developer_preview", _debug_act_nine_state)
			_restore_debug_city_state(false)
			_restore_city_hud_after_debug_preview()
			_restore_debug_frozen_enemies()
			_debug_act_nine_state.clear()
			_debug_paused_kind = ""
			_debug_paused_story = null
			_debug_paused_part = ""
			_write_debug_log("Act IX F10 overlay closed; active chapter resumed in place.")
			return true
		_debug_act_nine_state.clear()
		_restore_debug_city_state(false)
		_restore_city_hud_after_debug_preview()
		_ensure_playable_city_player()
		_force_city_controls()
		_debug_paused_kind = ""
		_debug_paused_story = null
		_debug_paused_part = ""
		_apply_debug_stage_progress(picked_stage)
		_write_debug_log("Act IX F10 sandbox exited; live city restored without changing the save.")
		return true
	if interrupted_kind == "act_eight":
		# A regular campaign F10 overlay resumes in place. A deliberately chosen
		# Act VIII F10 scene is a sandbox: closing that sandbox must restore the
		# city instead of trapping the player in a developer-selected episode.
		_detach_developer_preview_story()
		var act_eight_sandbox := (
			is_instance_valid(_act_eight_campaign_manager)
			and bool(_act_eight_campaign_manager.get("_developer_preview_mode"))
		)
		if act_eight_sandbox and _act_eight_campaign_manager.has_method("exit_debug_preview_to_city"):
			_act_eight_campaign_manager.call("exit_debug_preview_to_city")
			_debug_act_eight_state.clear()
			_restore_debug_city_state(false)
			_restore_city_hud_after_debug_preview()
			_ensure_playable_city_player()
			_force_city_controls()
			_debug_paused_kind = ""
			_debug_paused_story = null
			_debug_paused_part = ""
			_apply_debug_stage_progress(picked_stage)
			_write_debug_log("Act VIII F10 sandbox exited; restored the live city without changing the save.")
			return true
		_restore_act_eight_debug_state()
		_restore_debug_city_state(false)
		_debug_paused_kind = ""
		_debug_paused_story = null
		_debug_paused_part = ""
		_write_debug_log("Act VIII F10 overlay exited; active chapter state resumed in place.")
		return true
	_cancel_paused_campaign_content()
	_detach_developer_preview_story()
	_restore_city_after_debug_preview()
	_restore_debug_frozen_enemies()
	_restore_city_hud_after_debug_preview()
	_restore_debug_city_state(not interrupted_kind.is_empty())
	_ensure_playable_city_player()
	_force_city_controls()
	if is_instance_valid(player):
		camera.global_position = player.global_position + Vector2(0.0, -110.0)
		camera.reset_smoothing()
	_rearm_campaign_after_debug_exit(interrupted_kind, picked_stage >= 0)
	# Picking a stage in the F10 list is a developer jump: the campaign
	# fast-forwards to that stage, so the returned city continues with the next
	# chapter instead of replaying the prologue.
	_apply_debug_stage_progress(picked_stage)
	_write_debug_log("exit reason=%s story=%s boss=%s hud=%s player_visible=%s" % [
		_reason,
		str(had_story_preview),
		str(had_boss_preview),
		str(hud_layer.visible and $HUD/TopLeft.visible),
		str(is_instance_valid(player) and player.visible),
	])
	return true


func _force_city_controls() -> void:
	# The last word on the sandbox contract: Peter must be attached to Main,
	# visible, animated and playable, and the city HUD must be back. Played after
	# every sandbox exit so a partially restored city can never stay on screen.
	_ensure_city_player()
	if not is_instance_valid(player):
		return
	player.visible = true
	player.modulate.a = 1.0
	player.self_modulate.a = 1.0
	player.z_index = 15
	player.set_process(true)
	player.set_physics_process(true)
	player.set_process_input(true)
	hud_layer.visible = true
	$HUD/TopLeft.visible = true
	$HUD/TopRight.visible = true
	$HUD/TopCenter.visible = true
	$HUD/ControlsHint.visible = true
	hero_select_panel.visible = false
	if not player.is_dead:
		game_over_panel.visible = false
	camera.enabled = true
	camera.make_current()


func _write_debug_log(message: String) -> void:
	# Release builds print nothing, so keep a tiny diagnostic log in the user
	# folder: it shows why and how a sandbox exit restored the city.
	var path := "user://f10_exit.log"
	var previous := ""
	if FileAccess.file_exists(path):
		var reader := FileAccess.open(path, FileAccess.READ)
		if reader != null:
			previous = reader.get_as_text()
			reader.close()
			if previous.length() > 6000:
				previous = previous.substr(previous.length() - 6000)
	var writer := FileAccess.open(path, FileAccess.WRITE)
	if writer == null:
		return
	writer.store_string(previous + Time.get_datetime_string_from_system() + " | " + message + "\n")
	writer.close()


func _watch_city_controls(delta: float) -> void:
	# Safety net: F10 previews, campaign segments and boss fights hide the hero
	# and the HUD on purpose. If none of them owns the screen but they are still
	# hidden, the city is stranded - take the controls back.
	if not is_instance_valid(player) or player.is_dead or get_tree().paused:
		_city_controls_watchdog = 0.0
		return
	if _debug_story_preview or _debug_boss_preview or _act_nine_active or _venom_boss_active or _shocker_boss_active or _scorpion_boss_active or _boss_active or _act_seven_story_active or _act_seven_infiltration_active:
		_city_controls_watchdog = 0.0
		return
	if _first_venom_scene_started or _act_two_segment_active or _act_three_segment_active or _act_four_segment_active or _act_five_segment_active or _act_six_segment_active:
		_city_controls_watchdog = 0.0
		return
	if is_instance_valid(_street_story):
		_city_controls_watchdog = 0.0
		return
	var controls_lost: bool = not player.visible or not player.is_physics_processing()
	var hud_lost: bool = not hud_layer.visible or not $HUD/TopLeft.visible
	if not controls_lost and not hud_lost:
		_city_controls_watchdog = 0.0
		return
	_city_controls_watchdog += delta
	if _city_controls_watchdog < 0.75:
		return
	_city_controls_watchdog = 0.0
	_force_city_controls()
	_restore_city_hud_after_debug_preview()
	_write_debug_log("watchdog restored city controls (controls_lost=%s hud_lost=%s)" % [str(controls_lost), str(hud_lost)])


func _detach_developer_preview_story() -> void:
	var finished_story := _street_story
	_street_story = null
	if not is_instance_valid(finished_story):
		return
	# Detach immediately so the preview cannot draw over the city or receive input.
	finished_story.visible = false
	finished_story.set_process(false)
	finished_story.set_process_input(false)
	var story_parent := finished_story.get_parent()
	if story_parent != null:
		story_parent.remove_child(finished_story)
	finished_story.queue_free()


func _restore_debug_frozen_enemies() -> void:
	for enemy in _debug_frozen_enemies:
		if is_instance_valid(enemy) and not enemy.is_queued_for_deletion() and not enemy.is_dead:
			enemy.target_player = player
			enemy.set_process(true)
			enemy.set_physics_process(true)
	_debug_frozen_enemies.clear()


func _cancel_paused_campaign_content() -> void:
	# F10 may be opened over a live campaign story or a boss fight. The campaign
	# node is paused at open; here it is cancelled for good and the campaign
	# owner is put back into a state that its normal trigger can restart.
	var kind := _debug_paused_kind
	_debug_paused_kind = ""
	var paused_story := _debug_paused_story
	var paused_act_six_part_two := kind == "act_six" and (bool(paused_story.get("_act_six_part_two_mode")) and not bool(paused_story.get("_act_six_part_three_mode")) if is_instance_valid(paused_story) else _act_six_active_part == "part_two")
	var paused_act_six_part_three := kind == "act_six" and (bool(paused_story.get("_act_six_part_three_mode")) if is_instance_valid(paused_story) else _act_six_active_part == "part_three")
	_debug_paused_story = null
	if is_instance_valid(paused_story):
		paused_story.visible = false
		paused_story.set_process(false)
		paused_story.set_process_input(false)
		var story_parent := paused_story.get_parent()
		if story_parent != null:
			story_parent.remove_child(paused_story)
		paused_story.queue_free()
	match kind:
		"first_venom":
			_first_venom_scene_started = false
			_first_venom_frozen_enemies.clear()
			_bugle_exit_watchdog = 0.0
		"act_two":
			_act_two_segment_active = false
			_act_two_part = ""
			_act_two_return_watchdog = 0.0
			_act_two_frozen_enemies.clear()
		"act_three":
			_act_three_segment_active = false
			_act_three_active_part = ""
			_act_three_return_watchdog = 0.0
			_act_three_frozen_enemies.clear()
		"act_four":
			_act_four_segment_active = false
			_act_four_active_part = ""
			_act_four_return_watchdog = 0.0
			_act_four_frozen_enemies.clear()
		"act_five":
			_act_five_segment_active = false
			_act_five_active_part = ""
			_act_five_return_watchdog = 0.0
			_act_five_frozen_enemies.clear()
		"act_eight":
			# Act VIII is suspended and resumed in place by its dedicated exit path.
			pass
		"act_nine":
			# Act IX is suspended and resumed in place by its dedicated exit path.
			pass
		"act_six":
			# F10 destroys the isolated preview node, but the live campaign resumes at
			# the exact Act VI part that was active when the overlay was opened.
			_act_six_resume_part_two = paused_act_six_part_two
			_act_six_resume_part_three = paused_act_six_part_three
			_act_six_segment_active = false
			_act_six_active_part = ""
			_act_six_return_watchdog = 0.0
			_act_six_frozen_enemies.clear()
			_act_six_intro_pending = false
		"doc_ock":
			_abort_doc_ock_encounter()
		"act_three_boss", "act_four_boss":
			_return_debug_boss_to_city(true)
		"act_five_boss":
			_return_debug_shocker_to_city()


func _abort_doc_ock_encounter() -> void:
	# The Oscorp fight belongs to the wave mode: clearing it must put the
	# street back (the open-world restore path is not active this early).
	_boss_active = false
	if is_instance_valid(_boss):
		_boss.set_process(false)
		_boss.set_physics_process(false)
		var boss_parent := _boss.get_parent()
		if boss_parent != null:
			boss_parent.remove_child(_boss)
		_boss.queue_free()
	_boss = null
	if is_instance_valid(_boss_hud):
		_boss_hud.visible = false
		_boss_hud.queue_free()
	_boss_hud = null
	_boss_bar_fill = null
	_boss_title_label = null
	_clear_boss_arena_backdrops()
	street_art.visible = true
	$PizzaSign.visible = true
	$TaxiPlatform.visible = true
	$DumpsterPlatform.visible = true
	$TaxiPlatform/TaxiShape.set_deferred("disabled", false)
	$DumpsterPlatform/DumpsterShape.set_deferred("disabled", false)
	_spawn_street_props()


func _picked_debug_stage() -> int:
	# The stage the developer selected in the F10 picker, or -1 when the
	# overlay was only opened and closed.
	if not is_instance_valid(_street_story):
		return -1
	if not bool(_street_story.get("_debug_selected_stage")):
		return -1
	var value: Variant = _street_story.get("_debug_selected_stage_value")
	if value == null:
		return -1
	return int(value)


func _debug_progress_after_stage(stage: int) -> String:
	# Act VII begins only after the Act VI ending. Developer jumps into any
	# Act VII scene therefore fast-forward the city to the completed Act VI
	# milestone; the selected Act VII event itself is handled by its own signal.
	if stage >= StorySequenceScript.Stage.ACT_SEVEN_OPENING:
		return "act_six_complete"
	# Act VI finale stages were appended to preserve all previous stage indices.
	# Only the explicit end card completes the campaign; earlier finale checkpoints
	# re-arm from the Act VI milestone instead of fast-forwarding past the ending.
	if stage == StorySequenceScript.Stage.ACT_SIX_FINAL_CARD:
		return "act_six_complete"
	if stage >= StorySequenceScript.Stage.ACT_SIX_LIMITER:
		return "act_five_complete"
	if stage >= StorySequenceScript.Stage.ACT_FIVE_AFTER_BOSS:
		return "act_five_complete"
	if stage >= StorySequenceScript.Stage.ACT_FIVE_PATROL:
		return "act_four_complete"
	if stage >= StorySequenceScript.Stage.ACT_FOUR_AFTER_BOSS:
		return "act_four_complete"
	if stage >= StorySequenceScript.Stage.ACT_FOUR_BRIEFING:
		return "act_three_complete"
	if stage >= StorySequenceScript.Stage.ACT_THREE_SEGMENT_DONE:
		return "act_three_complete"
	if stage >= StorySequenceScript.Stage.ACT_THREE_HUNT:
		return "act_two_complete"
	if stage >= StorySequenceScript.Stage.ACT_TWO_CARD:
		return "act_two_complete"
	if stage >= StorySequenceScript.Stage.ACT_TWO_HOME:
		return "bugle"
	if stage >= StorySequenceScript.Stage.VENOM_LAST_STAND:
		return "bugle"
	return "act_one"


func _current_debug_campaign_level() -> String:
	if _act_six_campaign_complete:
		return "act_six_complete"
	if _act_five_campaign_complete:
		return "act_five_complete"
	if _act_four_campaign_complete:
		return "act_four_complete"
	if _act_three_campaign_complete:
		return "act_three_complete"
	if _act_two_progress >= 4:
		return "act_two_complete"
	if _first_venom_scene_done:
		return "bugle"
	if _open_world_active:
		return "act_one"
	return "none"


func _apply_debug_stage_progress(selected_stage: int) -> void:
	# A developer jump through F10 also moves the campaign to the milestone of
	# the selected stage: the returned city then triggers the next chapter (for
	# example stage 67 means Act IV is complete and the city events lead into
	# Act V). Selecting an earlier stage never rolls the campaign back.
	if selected_stage < 0:
		return
	var target := _debug_progress_after_stage(selected_stage)
	var target_index := DEBUG_CAMPAIGN_LEVELS.find(target)
	var current_index := DEBUG_CAMPAIGN_LEVELS.find(_current_debug_campaign_level())
	if target_index <= current_index:
		return
	if not _open_world_active:
		_on_symbiote_patrol_started()
	if target == "act_one":
		_debug_refresh_city_events_after_advance()
		return
	_first_venom_scene_started = false
	_first_venom_scene_done = true
	_first_venom_frozen_enemies.clear()
	_bugle_exit_watchdog = 0.0
	if target == "bugle":
		if not _act_two_intro_pending and not _act_two_segment_active and _act_two_progress == 0:
			_act_two_intro_pending = true
			_act_two_intro_timer = 24.0
		_debug_refresh_city_events_after_advance()
		return
	# Act II is over: the symbiote left Peter in the church chapter.
	_act_two_intro_pending = false
	_act_two_intro_timer = 0.0
	_act_two_segment_active = false
	_act_two_part = ""
	_act_two_return_watchdog = 0.0
	_act_two_progress = 4
	_act_two_events_completed = 3
	_act_three_segment_active = false
	_act_three_active_part = ""
	_act_three_return_watchdog = 0.0
	_act_three_started = false
	_act_three_events_completed = 0
	_act_three_campaign_complete = false
	_act_four_segment_active = false
	_act_four_active_part = ""
	_act_four_return_watchdog = 0.0
	_act_four_campaign_started = false
	_act_four_events_completed = 0
	_act_four_campaign_complete = false
	_act_five_segment_active = false
	_act_five_active_part = ""
	_act_five_return_watchdog = 0.0
	_act_five_campaign_started = false
	_act_five_events_completed = 0
	_act_five_campaign_complete = false
	_pending_city_story_part = ""
	_pending_city_story_timer = 0.0
	if is_instance_valid(player) and player.has_method("set_symbiote_mode"):
		player.set_symbiote_mode(false)
	if target == "act_two_complete":
		_debug_refresh_city_events_after_advance()
		return
	_act_three_started = true
	_act_three_events_completed = 2
	_act_three_campaign_complete = true
	if target == "act_three_complete":
		_debug_refresh_city_events_after_advance()
		return
	_act_four_campaign_started = true
	_act_four_events_completed = 2
	_act_four_campaign_complete = true
	if target == "act_four_complete":
		_debug_refresh_city_events_after_advance()
		return
	_act_five_campaign_started = true
	_act_five_events_completed = 2
	_act_five_campaign_complete = true
	if target == "act_six_complete":
		_act_six_campaign_started = false
		_act_six_campaign_complete = true
		_act_six_part_one_complete = true
		_act_six_part_two_complete = true
		_act_six_resume_part_two = false
		_act_six_resume_part_three = false
		_act_six_intro_pending = false
		_act_six_segment_active = false
	_debug_refresh_city_events_after_advance()


func _debug_refresh_city_events_after_advance() -> void:
	if is_instance_valid(_city_events):
		_city_events.player = player
		_city_events.set_enabled(_open_world_active and _pending_city_story_part.is_empty() and not _debug_story_preview and not _debug_boss_preview)


func _rearm_campaign_after_debug_exit(kind: String, skip_boss_restart: bool = false) -> void:
	# Put the interrupted campaign step back on its natural track. Chapters with
	# a city-event trigger simply re-arm (two fresh events replay them). The two
	# cutscene gates (Act I and the Daily Bugle) hand over their city right away:
	# a developer jumping around with F10 wants the free city back, not the same
	# cutscene replayed on top of it.
	var part := _debug_paused_part
	_debug_paused_part = ""
	if kind.is_empty():
		return
	match kind:
		"act_one_story":
			# Same handoff the Act I cinematic performs when it ends.
			var keep_position := Vector2(720.0, 580.0)
			if is_instance_valid(player):
				keep_position = Vector2(clampf(player.global_position.x, 120.0, 6900.0), 580.0)
			_on_symbiote_patrol_started()
			if is_instance_valid(player):
				player.global_position = keep_position
				player.velocity = Vector2.ZERO
			if is_instance_valid(_city_events):
				_city_events.player = player
				_city_events.set_enabled(_pending_city_story_part.is_empty())
		"first_venom":
			# Same handoff the Daily Bugle scene performs when it ends.
			_first_venom_scene_started = true
			_on_venom_bugle_story_finished()
		"act_two":
			# Eddie/Harry/Church re-arm themselves: progress only advances on
			# completion, so the next city event queues the same chapter again.
			# The Act II intro (Peter at home) has no city-event trigger.
			if part == "home":
				_act_two_intro_pending = true
				_act_two_intro_timer = 2.0
		"act_three", "act_three_boss":
			# Two fresh city events replay the trail and the harbor chapter.
			_act_three_events_completed = 0
		"act_four", "act_four_boss":
			_act_four_campaign_started = false
			_act_four_events_completed = 0
		"act_five", "act_five_boss":
			_act_five_campaign_started = false
			_act_five_events_completed = 0
		"act_eight":
			# The Fisk campaign manager retains its exact episode/mode/world state.
			pass
		"act_six":
			# Keep the persistent campaign facts; only re-arm the Act VI scene.
			_act_six_campaign_started = false
			_act_six_intro_pending = true
			_act_six_intro_timer = 2.0
			if is_instance_valid(_city_events):
				_city_events.set_enabled(false)
		"doc_ock":
			# A picked stage moves the campaign forward instead of restarting
			# the fight the developer just jumped away from.
			if not skip_boss_restart:
				_start_boss_encounter()


func _restore_city_hud_after_debug_preview() -> void:
	$HUD/TopLeft.visible = true
	$HUD/TopRight.visible = true
	$HUD/TopCenter.visible = true
	$HUD/ControlsHint.visible = true
	if is_instance_valid(_world_event_label):
		_world_event_label.visible = not _pending_city_story_part.is_empty()
	if is_instance_valid(_news_headline_label):
		_news_headline_label.visible = _news_headline_timer > 0.0
	wave_label.text = "NEW YORK  •  СВОБОДНЫЙ ГОРОД"
	_update_hero_ui()


func _restore_debug_city_state(force_city_events: bool = false) -> void:
	# Restore exactly the city-event and music state saved when F10 was opened.
	# When a campaign step was interrupted its events must come back, because
	# they are the natural trigger that re-arms the chapter.
	if is_instance_valid(_city_events):
		_city_events.player = player
		var events_enabled := _debug_saved_city_events_enabled and _pending_city_story_part.is_empty()
		if force_city_events and _open_world_active and _pending_city_story_part.is_empty():
			events_enabled = true
		_city_events.set_enabled(events_enabled)
	SoundFX.set_music_theme(_debug_saved_music_theme if not _debug_saved_music_theme.is_empty() else "heroic_city")
	var sound_node := get_node_or_null("/root/SoundFX")
	if sound_node != null and sound_node.has_method("set_story_ambience"):
		sound_node.set_story_ambience("none")


func _return_debug_boss_to_city(boss_preview_active: bool) -> void:
	# Abort the F10 boss sandbox: campaign flags are untouched.
	if not boss_preview_active:
		return
	if _return_debug_shocker_to_city():
		_debug_boss_arena_started = false
		return
	_venom_boss_act_four = false
	_venom_boss_active = false
	if is_instance_valid(_venom_boss):
		_venom_boss.set_process(false)
		_venom_boss.set_physics_process(false)
		var boss_parent := _venom_boss.get_parent()
		if boss_parent != null:
			boss_parent.remove_child(_venom_boss)
		_venom_boss.queue_free()
	_venom_boss = null
	if is_instance_valid(_venom_boss_hud):
		_venom_boss_hud.visible = false
		_venom_boss_hud.queue_free()
	_venom_boss_hud = null
	_venom_boss_bar_fill = null
	_venom_boss_title_label = null
	if is_instance_valid(_venom_harbor_backdrop):
		_venom_harbor_backdrop.visible = false
		var backdrop_parent := _venom_harbor_backdrop.get_parent()
		if backdrop_parent != null:
			backdrop_parent.remove_child(_venom_harbor_backdrop)
		_venom_harbor_backdrop.queue_free()
	_venom_harbor_backdrop = null
	_restore_venom_frozen_enemies()
	_restore_venom_frozen_props()
	_restore_act_three_enemies()
	if _debug_boss_arena_started:
		street_art.visible = _venom_saved_street_art_visible
		$PizzaSign.visible = _venom_saved_pizza_sign_visible
		$TaxiPlatform.visible = _venom_saved_taxi_visible
		$DumpsterPlatform.visible = _venom_saved_dumpster_visible
		$TaxiPlatform/TaxiShape.set_deferred("disabled", _venom_saved_taxi_collision_disabled)
		$DumpsterPlatform/DumpsterShape.set_deferred("disabled", _venom_saved_dumpster_collision_disabled)
		if is_instance_valid(player):
			player.global_position = _venom_saved_player_position
			player.velocity = Vector2.ZERO
			if current_hero_id == "spider_man" and player.has_method("set_symbiote_mode"):
				player.set_symbiote_mode(_debug_boss_saved_symbiote_mode)
	_debug_boss_arena_started = false


func _ensure_playable_city_player() -> void:
	# A sandbox exit must always hand back a visible, controllable hero, even if
	# the preview dropped the node or the boss sandbox killed Peter.
	_ensure_city_player()
	if not is_instance_valid(player):
		return
	if not bool(player.get("is_dead")):
		return
	# Respawn without discarding the unlocked black suit. The story/boss
	# sandbox may have killed Peter while the city below still owns enemies
	# and random events that reference the old player node.
	var preserve_symbiote_suit := current_hero_id == "spider_man" and bool(player.get("symbiote_suit"))
	var respawn_position := player.global_position
	if not is_finite(respawn_position.x) or respawn_position.x < 64.0 or respawn_position.x > 6936.0:
		respawn_position = Vector2(720.0, 580.0)
	_spawn_hero(current_hero_id, Vector2(respawn_position.x, 580.0), 1.0, 0)
	if preserve_symbiote_suit and is_instance_valid(player) and player.has_method("set_symbiote_mode"):
		player.set_symbiote_mode(true)
	_ensure_city_player()
	if is_instance_valid(_city_events):
		_city_events.player = player
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and not enemy.is_dead:
			enemy.target_player = player


func _process(delta: float) -> void:
	var act_eight_owns_slow_motion := (
		_act_eight_active
		and is_instance_valid(_act_eight_campaign_manager)
		and _act_eight_campaign_manager.has_method("owns_time_scale")
		and bool(_act_eight_campaign_manager.call("owns_time_scale"))
	)
	if Engine.time_scale < 1.0 and Time.get_ticks_msec() >= _hit_stop_until_ms and not act_eight_owns_slow_motion:
		Engine.time_scale = 1.0
	if _academy_active:
		return
	if _game_started and GameProgress.has_active_slot():
		_playtime_accumulator += delta
		_save_snapshot_refresh_timer += delta
		if _playtime_accumulator >= 1.0:
			var whole_seconds := int(_playtime_accumulator)
			GameProgress.profile["playtime_seconds"] = int(GameProgress.profile.get("playtime_seconds",0)) + whole_seconds
			_playtime_accumulator -= float(whole_seconds)
		if _save_snapshot_refresh_timer >= 2.0:
			_save_snapshot_refresh_timer = 0.0
			if _can_save_now():
				GameProgress.active_snapshot = _capture_save_state()
	if not _game_started:
		if Input.is_action_just_pressed("select_1"):
			_start_with_hero("spider_man")
		elif Input.is_action_just_pressed("select_2"):
			_start_with_hero("iron_man")
		return

	if _act_eight_active or _act_nine_active:
		return
	_watch_city_controls(delta)
	if _combat_style_system.tick(delta):
		_refresh_combo_display()

	if not _debug_story_preview:
		if _news_headline_timer > 0.0:
			_news_headline_timer = maxf(0.0, _news_headline_timer - delta)
			if _news_headline_timer <= 0.0 and is_instance_valid(_news_headline_label):
				_news_headline_label.visible = false
		if _world_event_timer > 0.0:
			_world_event_timer = maxf(0.0, _world_event_timer - delta)
			if _world_event_timer <= 0.0 and is_instance_valid(_world_event_label):
				_world_event_label.visible = false
	if _debug_story_preview:
		var act_seven_boss_gate_finished := (
			is_instance_valid(_street_story)
			and str(_street_story.get("_act_seven_part")) == "boss_gate"
			and bool(_street_story.get("_act_seven_finished_emitted"))
		)
		if act_seven_boss_gate_finished:
			# The F10 copy of StorySequence may lose its dedicated boss signal.
			# Do not route a completed final hunt card back to the city.
			_debug_return_watchdog += delta
			if _debug_return_watchdog >= 0.45:
				_on_debug_preview_act_seven_boss_requested()
		else:
			var preview_handoff_started := not is_instance_valid(_street_story)
			if is_instance_valid(_street_story):
				preview_handoff_started = (
					not _street_story.visible
					or _street_story.get_parent() != hud_layer
					or bool(_street_story.get("_venom_bugle_finished_emitted"))
					or bool(_street_story.get("_act_two_finished_emitted"))
					or bool(_street_story.get("_act_three_finished_emitted"))
					or bool(_street_story.get("_act_four_finished_emitted"))
					or bool(_street_story.get("_act_five_finished_emitted"))
					or bool(_street_story.get("_act_six_finished_emitted"))
					or bool(_street_story.get("_act_seven_finished_emitted"))
				)
			if preview_handoff_started:
				_debug_return_watchdog += delta
				if _debug_return_watchdog >= 0.45:
					exit_developer_preview("preview_watchdog")
			else:
				_debug_return_watchdog = 0.0
	else:
		_debug_return_watchdog = 0.0
	if _debug_boss_preview:
		var preview_boss_alive := (_venom_boss_active and is_instance_valid(_venom_boss)) or (_shocker_boss_active and is_instance_valid(_shocker_boss)) or (_scorpion_boss_active and is_instance_valid(_scorpion_boss))
		if preview_boss_alive:
			_debug_boss_return_watchdog = 0.0
		else:
			_debug_boss_return_watchdog += delta
			if _debug_boss_return_watchdog >= 1.0:
				# The sandbox boss vanished or never spawned: hand the city back.
				exit_developer_preview("boss_watchdog")
	else:
		_debug_boss_return_watchdog = 0.0
	# A paused campaign story under the developer overlay owns `_street_story`
	# through the preview node; its watchdogs must stay quiet until exit.
	var campaign_watchdogs := not _debug_story_preview and not _debug_boss_preview
	if campaign_watchdogs and _first_venom_scene_started:
		if not is_instance_valid(_street_story) or _street_story.is_queued_for_deletion():
			# If the story node vanished before its signal reached Main, recover
			# the player and city instead of leaving a permanent empty scene.
			_bugle_exit_watchdog += delta
			if _bugle_exit_watchdog >= 1.0:
				_on_venom_bugle_story_finished()
		elif _street_story._stage == _street_story.Stage.BUGLE_EXIT:
			_bugle_exit_watchdog += delta
			var story_already_finished := bool(_street_story.get("_venom_bugle_finished_emitted")) or not _street_story.visible
			var watchdog_limit := 0.55 if story_already_finished else 4.5
			if _bugle_exit_watchdog >= watchdog_limit:
				# Normal exit is 3.2 seconds; this is only a fallback for a lost
				# signal or disabled story processing.
				_on_venom_bugle_story_finished()
		else:
			_bugle_exit_watchdog = 0.0
	else:
		_bugle_exit_watchdog = 0.0
	if campaign_watchdogs and _act_two_segment_active:
		if not is_instance_valid(_street_story):
			_act_two_return_watchdog += delta
			if _act_two_return_watchdog >= 1.0:
				# Recover if the Harry/Eddie/Peter story node is unexpectedly removed.
				_on_act_two_segment_finished()
		elif bool(_street_story.get("_act_two_finished_emitted")) or not _street_story.visible:
			_act_two_return_watchdog += delta
			if _act_two_return_watchdog >= 0.45:
				# The scene tried to return, but its handoff signal was missed.
				_on_act_two_segment_finished()
		else:
			_act_two_return_watchdog = 0.0
	else:
		_act_two_return_watchdog = 0.0
	if campaign_watchdogs and _act_three_segment_active:
		if is_instance_valid(_street_story):
			if bool(_street_story.get("_act_three_finished_emitted")) or not _street_story.visible:
				_act_three_return_watchdog += delta
				if _act_three_return_watchdog >= 0.45:
					# Recover even when the signal was emitted but the receiver missed it.
					_on_act_three_hunt_finished()
			elif _street_story._stage == _street_story.Stage.ACT_THREE_SEGMENT_DONE:
				_act_three_return_watchdog += delta
				if _act_three_return_watchdog >= 5.5:
					# Last-resort recovery if the story node stops processing before emitting.
					_on_act_three_hunt_finished()
			else:
				_act_three_return_watchdog = 0.0
		else:
			_act_three_return_watchdog += delta
			if _act_three_return_watchdog >= 1.0:
				# A missing story node must never leave the player frozen.
				_on_act_three_hunt_finished()
	else:
		_act_three_return_watchdog = 0.0
	if campaign_watchdogs and _act_four_segment_active:
		if is_instance_valid(_street_story):
			if bool(_street_story.get("_act_four_finished_emitted")) or not _street_story.visible:
				_act_four_return_watchdog += delta
				if _act_four_return_watchdog >= 0.45:
					_on_act_four_story_finished()
			else:
				_act_four_return_watchdog = 0.0
		else:
			_act_four_return_watchdog += delta
			if _act_four_return_watchdog >= 1.0:
				_on_act_four_story_finished()
	else:
		_act_four_return_watchdog = 0.0
	if campaign_watchdogs and _act_five_segment_active:
		if is_instance_valid(_street_story):
			if bool(_street_story.get("_act_five_finished_emitted")) or not _street_story.visible:
				_act_five_return_watchdog += delta
				if _act_five_return_watchdog >= 0.45:
					_on_act_five_story_finished()
			else:
				_act_five_return_watchdog = 0.0
		else:
			_act_five_return_watchdog += delta
			if _act_five_return_watchdog >= 1.0:
				_on_act_five_story_finished()
	else:
		_act_five_return_watchdog = 0.0

	if campaign_watchdogs and _act_six_segment_active:
		if not is_instance_valid(_street_story) or _street_story.is_queued_for_deletion():
			_act_six_return_watchdog += delta
			if _act_six_return_watchdog >= 1.0:
				_on_act_six_story_node_lost()
		else:
			_act_six_return_watchdog = 0.0
	else:
		_act_six_return_watchdog = 0.0

	if campaign_watchdogs and _act_seven_final_boss_pending and not _act_seven_final_boss_launched:
		var boss_gate_finished := not is_instance_valid(_street_story) or _street_story.is_queued_for_deletion()
		if is_instance_valid(_street_story) and not _street_story.is_queued_for_deletion():
			# The pending flag is set only for this boss gate, so completion
			# is determined by the story's terminal state, not its private label.
			boss_gate_finished = bool(_street_story.get("_act_seven_finished_emitted")) or not _street_story.visible
		if boss_gate_finished and not (_scorpion_boss_active and is_instance_valid(_scorpion_boss)):
			_act_seven_final_boss_watchdog += delta
			if _act_seven_final_boss_watchdog >= 0.55:
				_finish_act_seven_boss_gate_handoff("watchdog")
		else:
			_act_seven_final_boss_watchdog = 0.0
	elif campaign_watchdogs and _act_seven_story_active:
		if is_instance_valid(_street_story):
			if bool(_street_story.get("_act_seven_finished_emitted")) or not _street_story.visible:
				_act_seven_story_return_watchdog += delta
				if _act_seven_story_return_watchdog >= 0.45:
					_on_act_seven_story_finished()
			else:
				_act_seven_story_return_watchdog = 0.0
		else:
			_act_seven_story_return_watchdog += delta
			if _act_seven_story_return_watchdog >= 1.0:
				_on_act_seven_story_finished()
	else:
		_act_seven_story_return_watchdog = 0.0
		_act_seven_final_boss_watchdog = 0.0



	if _act_two_intro_pending and _open_world_active and not _act_two_segment_active and not _debug_story_preview and not _debug_boss_preview and not _venom_boss_active and not _shocker_boss_active:
		_act_two_intro_timer -= delta
		if _act_two_intro_timer <= 0.0:
			_act_two_intro_pending = false
			_start_act_two_segment("home")
	if _act_seven_intro_pending and _act_six_campaign_complete and _open_world_active and not _debug_story_preview and not _debug_boss_preview and not _act_two_segment_active and not _act_three_segment_active and not _act_four_segment_active and not _act_five_segment_active and not _act_six_segment_active and not _act_seven_story_active and not _venom_boss_active and not _shocker_boss_active and not _scorpion_boss_active:
		_act_seven_intro_timer = maxf(0.0, _act_seven_intro_timer - delta)
		if _act_seven_intro_timer <= 0.0:
			_act_seven_intro_pending = false
			_start_act_seven_story("opening")
	if _act_six_intro_pending and not _act_six_campaign_complete and _open_world_active and not _act_six_segment_active and not _debug_story_preview and not _debug_boss_preview and not _act_two_segment_active and not _act_three_segment_active and not _act_four_segment_active and not _act_five_segment_active and not _venom_boss_active and not _shocker_boss_active:
		_act_six_intro_timer = maxf(0.0, _act_six_intro_timer - delta)
		if _act_six_intro_timer <= 0.0:
			_act_six_intro_pending = false
			_start_act_six_segment()
	if not _pending_city_story_part.is_empty() and not _debug_story_preview and not _act_two_segment_active and not _act_three_segment_active and not _act_four_segment_active and not _act_five_segment_active and not _act_six_segment_active and not _venom_boss_active and not _shocker_boss_active and not _scorpion_boss_active and not _act_seven_final_boss_pending and not _act_seven_campaign_active:
		_pending_city_story_timer = maxf(0.0, _pending_city_story_timer - delta)
		if _pending_city_story_timer <= 0.0:
			var queued_part := _pending_city_story_part
			_pending_city_story_part = ""
			_start_scheduled_city_story(queued_part)
	if _act_six_world_scene_active:
		_process_act_six_world_camera(delta)
	if _act_seven_infiltration_active:
		_process_act_seven_infiltration(delta)
	if campaign_watchdogs and _act_seven_campaign_active and _act_seven_stage == 3 and not _gang_encounter_active and not _act_seven_story_active and not _act_seven_infiltration_active and not _scorpion_boss_active:
		_update_act_seven_security_route_hint()
	if _act_two_segment_active or _act_three_segment_active or _act_four_segment_active or _act_five_segment_active or _act_six_segment_active or _act_seven_story_active:
		return

	if _open_world_active and not _first_venom_scene_started and not _debug_story_preview:
		_update_open_world_gangs(delta)

	if is_instance_valid(player):
		var target_cam: Vector2
		if _boss_active and is_instance_valid(_boss):
			var center_x := (player.global_position.x + _boss.global_position.x) * 0.5
			target_cam = Vector2(clampf(center_x, 640.0, 1760.0), clampf(player.global_position.y - 110.0, 260.0, 470.0))
		elif _venom_boss_active and is_instance_valid(_venom_boss):
			var venom_center_x := (player.global_position.x + _venom_boss.global_position.x) * 0.5
			target_cam = Vector2(
				clampf(venom_center_x, _venom_arena_origin_x + 640.0, _venom_arena_origin_x + 1760.0),
				360.0
			)
		elif _shocker_boss_active and is_instance_valid(_shocker_boss):
			var shocker_center_x := (player.global_position.x + _shocker_boss.global_position.x) * 0.5
			target_cam = Vector2(
				clampf(shocker_center_x, _shocker_arena_origin_x + 640.0, _shocker_arena_origin_x + 1760.0),
				360.0
			)
		elif _scorpion_boss_active and is_instance_valid(_scorpion_boss):
			var scorpion_center_x := (player.global_position.x + _scorpion_boss.global_position.x) * 0.5
			target_cam = Vector2(clampf(scorpion_center_x, _scorpion_arena_origin_x + 640.0, _scorpion_arena_origin_x + 1860.0), 360.0)
		else:
			target_cam = Vector2(player.global_position.x, clampf(player.global_position.y - 110.0, 260.0, 470.0))
		camera.global_position = camera.global_position.lerp(target_cam, clampf(8.0 * delta, 0.0, 1.0))

	if _shake_amount > 0.0:
		_shake_amount = maxf(0.0, _shake_amount - 38.0 * delta)
		camera.offset = Vector2(randf_range(-_shake_amount, _shake_amount), randf_range(-_shake_amount, _shake_amount))
	else:
		camera.offset = Vector2.ZERO

	if not _boss_completed and not _debug_story_preview and not _debug_boss_preview and not _act_four_segment_active and not _act_five_segment_active and not _shocker_boss_active and not _scorpion_boss_active and not _act_eight_active and not _act_nine_active and Input.is_action_just_pressed("switch_hero") and is_instance_valid(player) and not player.is_dead:
		var next_hero := "iron_man" if current_hero_id == "spider_man" else "spider_man"
		var ratio := float(player.hp) / float(player.max_hp)
		var cur_hype: int = player.hype
		var cur_focus: int = int(player.get("focus"))
		var cur_focus_boost: float = float(player.get("focus_boost_timer"))
		var cur_pos := player.global_position
		_spawn_hero(next_hero, cur_pos, ratio, cur_hype, cur_focus, cur_focus_boost)
		var pop := ComicPopupScript.new()
		pop.setup(cur_pos + Vector2(0, -110), "HERO SWAP!", Color(0.4, 0.95, 1.0), false, 0.75)
		add_child(pop)


func add_shake(amount: float) -> void:
	_shake_amount = maxf(_shake_amount, amount)


func trigger_hit_stop(duration_sec: float) -> void:
	var target := Time.get_ticks_msec() + int(duration_sec * 1000.0)
	if target > _hit_stop_until_ms:
		_hit_stop_until_ms = target
	Engine.time_scale = 0.06


func trigger_perfect_dodge_slowmo() -> void:
	var target := Time.get_ticks_msec() + 230
	if target > _hit_stop_until_ms:
		_hit_stop_until_ms = target
	Engine.time_scale = 0.28


func _spawn_street_props() -> void:
	var existing := get_tree().get_nodes_in_group("props").size()
	if existing >= 2:
		return
	var spots := [
		{"x": 640.0, "kind": "trash_can"},
		{"x": 1160.0, "kind": "crate"},
		{"x": 1720.0, "kind": "hydrant"},
	]
	for spot in spots:
		var prop := ThrowablePropScript.new()
		prop.setup(Vector2(spot["x"], 580.0), spot["kind"], self)
		add_child(prop)


func _spawn_wave(wave_num: int) -> void:
	if _open_world_active or wave_num > 6:
		return
	if _boss_completed and is_instance_valid(player) and player.get("symbiote_suit") == true:
		wave_label.text = "ЧЁРНЫЙ ПРИЛИВ  •  ВОЛНА %d / 6" % wave_num
	else:
		wave_label.text = "ВОЛНА %d" % wave_num
	var types: Array[String] = []
	if wave_num == 1:
		types = ["thug", "thug", "thug"]
	elif wave_num == 2:
		types = ["thug", "thug", "thug", "shooter"]
	elif wave_num == 3:
		types = ["thug", "shield", "bruiser", "sniper", "tech"]
	else:
		var total := 8
		for i in range(total):
			if i % 5 == 0:
				types.append("heavy")
			elif i % 5 == 1:
				types.append("sniper")
			elif i % 5 == 2:
				types.append("tech")
			elif i % 5 == 3:
				types.append("shield")
			else:
				types.append("hunter")

	_alive_enemies = types.size()
	for i in range(types.size()):
		var kind := types[i]
		var scene: PackedScene = ThugScene
		if kind in ["bruiser", "heavy"]:
			scene = BruiserScene
		elif kind in ["shooter", "sniper", "tech"]:
			scene = StreetShooterScene
		var enemy: CharacterBody2D = scene.instantiate()
		var side := 1 if i % 2 == 0 else -1
		var base_x := player.global_position.x if is_instance_valid(player) else 400.0
		var spawn_x := clampf(base_x + side * (280.0 + float(i) * 120.0), 140.0, 2060.0)
		enemy.global_position = Vector2(spawn_x, 580.0)
		enemy.target_player = player
		if _academy_has_property(enemy, "combat_role"):
			enemy.set("combat_role", kind)
		enemy.defeated.connect(_on_enemy_defeated)
		add_child(enemy)


func _on_enemy_defeated(enemy: CharacterBody2D) -> void:
	score += int(enemy.score_value)
	score_label.text = "ОЧКИ: %d" % score
	_alive_enemies -= 1
	GameProgress.add_experience(28)

	if randf() < 0.45:
		var pizza := PizzaPickupScript.new()
		pizza.global_position = Vector2(enemy.global_position.x, 580.0)
		add_child(pizza)

	if _open_world_active and _gang_encounter_active:
		if _alive_enemies == 1 and not _act_seven_campaign_active and not _first_venom_scene_done and not _first_venom_scene_started:
			_start_first_venom_scene()
		elif _alive_enemies <= 0:
			_finish_gang_encounter()
		return

	if _alive_enemies <= 0:
		var cleared_wave := wave
		var p_pos := player.global_position if is_instance_valid(player) else Vector2(500, 580)
		var popup := ComicPopupScript.new()
		popup.setup(p_pos + Vector2(0, -135), "WAVE CLEAR!", Color(0.3, 1.0, 0.45), false, 1.1)
		add_child(popup)
		await get_tree().create_timer(1.25).timeout
		if not is_instance_valid(self) or not is_instance_valid(player) or player.is_dead:
			return
		if _boss_completed:
			if cleared_wave >= 6:
				_activate_open_world()
			else:
				wave = cleared_wave + 1
				_spawn_street_props()
				_autosave_checkpoint()
				_spawn_wave(wave)
		elif cleared_wave >= 3:
			_start_boss_encounter()
		else:
			wave = cleared_wave + 1
			_spawn_street_props()
			_autosave_checkpoint()
			_spawn_wave(wave)




func _start_boss_encounter() -> void:
	if _boss_active or _boss_completed or not is_instance_valid(player):
		return
	_boss_active = true
	wave_label.text = "БОСС 1: ДОКТОР ОСЬМИНОГ"

	street_art.visible = false
	$PizzaSign.visible = false
	$TaxiPlatform.visible = false
	$DumpsterPlatform.visible = false
	$TaxiPlatform/TaxiShape.set_deferred("disabled", true)
	$DumpsterPlatform/DumpsterShape.set_deferred("disabled", true)

	for prop in get_tree().get_nodes_in_group("props"):
		if is_instance_valid(prop):
			prop.queue_free()

	player.global_position = Vector2(720.0, 580.0)
	player.velocity = Vector2.ZERO
	player.facing = 1

	_clear_boss_arena_backdrops()
	_boss_arena = BossArenaScene.instantiate() as Node2D
	_boss_arena.name = "BossArena"
	_boss_arena.add_to_group("boss_arena_backdrop")
	add_child(_boss_arena)

	_boss = DoctorOctopusScene.instantiate()
	_boss.global_position = Vector2(1480.0, 580.0)
	_boss.target_player = player
	_boss.main_scene = self
	_boss.health_changed.connect(_on_boss_health_changed)
	_boss.defeated.connect(_on_boss_defeated)
	add_child(_boss)

	_create_boss_hud()
	_on_boss_health_changed(_boss.hp, _boss.max_hp)

	var intro := ComicPopupScript.new()
	intro.setup(Vector2(1480.0, 340.0), "ОКТАВИУС: ТЫ ПРЕРЫВАЕШЬ МОЙ ЭКСПЕРИМЕНТ!", Color(1.0, 0.83, 0.2), true, 2.1)
	add_child(intro)
	var hero_intro := ComicPopupScript.new()
	hero_intro.setup(player.global_position + Vector2(0, -145), "ТВОИ ЩУПАЛЬЦА СЕГОДНЯ НЕ В ТЕМЕ!", Color.WHITE, true, 1.8)
	add_child(hero_intro)


func _create_boss_hud() -> void:
	_boss_hud = Control.new()
	_boss_hud.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_boss_hud.offset_left = -280.0
	_boss_hud.offset_top = 72.0
	_boss_hud.offset_right = 280.0
	_boss_hud.offset_bottom = 124.0
	_boss_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(_boss_hud)

	_boss_title_label = Label.new()
	_boss_title_label.position = Vector2(0.0, 0.0)
	_boss_title_label.size = Vector2(560.0, 23.0)
	_boss_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_title_label.text = "DOCTOR OCTOPUS  •  ФАЗА 1"
	_boss_title_label.add_theme_font_size_override("font_size", 18)
	_boss_title_label.add_theme_color_override("font_color", Color(0.9, 0.96, 1.0))
	_boss_title_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_boss_title_label.add_theme_constant_override("outline_size", 5)
	_boss_hud.add_child(_boss_title_label)

	var bar_back := ColorRect.new()
	bar_back.position = Vector2(0.0, 27.0)
	bar_back.size = Vector2(560.0, 22.0)
	bar_back.color = Color(0.035, 0.045, 0.065, 0.94)
	_boss_hud.add_child(bar_back)

	_boss_bar_fill = ColorRect.new()
	_boss_bar_fill.position = Vector2(4.0, 31.0)
	_boss_bar_fill.size = Vector2(552.0, 14.0)
	_boss_bar_fill.color = Color(0.24, 0.76, 0.38)
	_boss_hud.add_child(_boss_bar_fill)


func _on_boss_health_changed(current_hp: int, maximum_hp: int) -> void:
	if not is_instance_valid(_boss_bar_fill):
		return
	var ratio := clampf(float(current_hp) / float(maximum_hp), 0.0, 1.0)
	_boss_bar_fill.size.x = 552.0 * ratio
	if is_instance_valid(_boss_title_label):
		_boss_title_label.text = "DOCTOR OCTOPUS  •  ФАЗА 2" if ratio <= 0.5 else "DOCTOR OCTOPUS  •  ФАЗА 1"
		_boss_bar_fill.color = Color(0.9, 0.25, 0.19) if ratio <= 0.5 else Color(0.24, 0.76, 0.38)


func _on_boss_defeated(_boss_node: CharacterBody2D) -> void:
	_boss_active = false
	_boss_completed = true
	_clear_boss_arena_backdrops()
	# Restore the regular city layer immediately after the Oscorp encounter.
	street_art.visible = true
	$PizzaSign.visible = true
	$TaxiPlatform.visible = true
	$DumpsterPlatform.visible = true
	$TaxiPlatform/TaxiShape.set_deferred("disabled", false)
	$DumpsterPlatform/DumpsterShape.set_deferred("disabled", false)
	score += 1500
	score_label.text = "ОЧКИ: %d" % score
	wave_label.text = "ЭТАП 4 ЗАВЕРШЁН!"
	if is_instance_valid(_boss_hud):
		_boss_hud.visible = false

	GameProgress.add_experience(220)
	_start_act_one_story()


func _start_act_one_story() -> void:
	# The new story chapter belongs to Peter Parker, regardless of the hero
	# selected for the street/boss combat. Preserve the current health and hype.
	# Also used to replay the cinematic when it was interrupted by F10.
	var carry_hp_ratio := 1.0
	var carry_hype := 0
	var carry_focus := 0
	var carry_focus_boost := 0.0
	if is_instance_valid(player):
		carry_hp_ratio = float(player.hp) / float(player.max_hp)
		carry_hype = player.hype
		carry_focus = int(player.get("focus"))
		carry_focus_boost = float(player.get("focus_boost_timer"))
		player.global_position = Vector2(720.0, 580.0)
		player.velocity = Vector2.ZERO
	if current_hero_id != "spider_man":
		_spawn_hero("spider_man", Vector2(720.0, 580.0), carry_hp_ratio, carry_hype, carry_focus, carry_focus_boost)
	if is_instance_valid(player):
		player.visible = false
		player.set_process(false)
		player.set_physics_process(false)
		player.set_process_input(false)

	$HUD/TopLeft.visible = false
	$HUD/TopRight.visible = false
	$HUD/TopCenter.visible = false
	$HUD/ControlsHint.visible = false
	hero_select_panel.visible = false
	game_over_panel.visible = false

	var story := StorySequenceScene.instantiate() as Control
	story.name = "StorySequence"
	story.act_one_started.connect(_on_story_act_one_started)
	story.symbiote_patrol_started.connect(_on_symbiote_patrol_started)
	hud_layer.add_child(story)


func _on_story_act_one_started() -> void:
	wave_label.text = "АКТ I: ЧЁРНЫЙ ПРИЛИВ"


func get_web_swing_anchors() -> Array[Vector2]:
	if _act_six_world_scene_active and is_instance_valid(_act_six_environment) and _act_six_environment.has_method("get_web_swing_anchors"):
		return _act_six_environment.get_web_swing_anchors()
	if is_instance_valid(street_art) and street_art.has_method("get_web_swing_anchors"):
		return street_art.get_web_swing_anchors()
	return []


func get_web_zip_anchor(player_position: Vector2, facing: int) -> Vector2:
	if _act_six_world_scene_active and is_instance_valid(_act_six_environment) and _act_six_environment.has_method("get_web_zip_anchor"):
		return _act_six_environment.get_web_zip_anchor(player_position, facing)
	return Vector2.ZERO


func _set_free_roam_music() -> void:
	var theme_name := "iron_man" if current_hero_id == "iron_man" else "spider_main"
	SoundFX.set_music_theme(theme_name)


func _set_street_combat_music() -> void:
	var theme_name := "kingpin" if _act_seven_campaign_active or _act_seven_final_boss_pending else "street_combat"
	SoundFX.set_music_theme(theme_name)
	SoundFX.boost_music(0.84, 4.2)


func _activate_open_world() -> void:
	_set_free_roam_music()
	_open_world_active = true
	_gang_encounter_active = false
	_first_venom_scene_started = false
	wave = 6
	var floor_shape := $FloorBody/FloorShape.shape as RectangleShape2D
	floor_shape.size = Vector2(7100.0, 160.0)
	$FloorBody/FloorShape.position = Vector2(3450.0, 660.0)
	$FloorBody/RightWall.position = Vector2(7000.0, 320.0)
	camera.limit_right = 7000
	street_art.time_of_day = 0.78
	_gang_zones = [1550.0, 2850.0, 4150.0, 5450.0, 6750.0]
	if _bandit_rewarded_zones.size() != _gang_zones.size():
		_bandit_rewarded_zones.resize(_gang_zones.size())
	_gang_zone_triggered.clear()
	for zone in _gang_zones:
		_gang_zone_triggered.append(false)
	if not is_instance_valid(_city_events):
		_city_events = RandomCityEventsScene.instantiate() as Node2D
		_city_events.name = "RandomCityEvents"
		add_child(_city_events)
		_city_events.setup(self, player)
		_city_events.event_started.connect(_on_city_event_started)
		_city_events.event_completed.connect(_on_city_event_completed)
		_city_events.event_failed.connect(_on_city_event_failed)
		_city_events.status_changed.connect(_on_city_event_status_changed)
		_city_events.set_enabled(false)
	else:
		_city_events.player = player
	wave_label.text = "NEW YORK  •  СВОБОДНЫЙ ГОРОД"
	controls_hint.text = "A/D: Бег | Space: Прыжок | K/ПКМ (удерж.): ЦЕПЛЯТЬСЯ / КАЧАТЬСЯ | Отпустить K: ОТЦЕПИТЬСЯ | C: РЫВОК | J: УДАР | V: ЩУПАЛЬЦЕ | B: ЩИТ"
	var popup := ComicPopupScript.new()
	popup.setup(player.global_position + Vector2(0.0, -150.0), "NEW YORK IS YOURS!", Color(0.3, 0.95, 1.0), false, 1.4)
	add_child(popup)


func _update_open_world_gangs(_delta: float) -> void:
	if not is_instance_valid(player) or player.is_dead or _gang_encounter_active or _first_venom_scene_started or _act_two_segment_active or _act_three_segment_active or _act_four_segment_active or _act_five_segment_active or _act_six_segment_active or _act_seven_story_active or _act_seven_infiltration_active or _venom_boss_active or _shocker_boss_active or _scorpion_boss_active or _act_seven_intro_pending or not _pending_city_story_part.is_empty():
		return
	if _act_seven_campaign_active:
		if _act_seven_stage != 1 and _act_seven_stage != 3:
			return
		for i in range(_act_seven_zone_positions.size()):
			if _act_seven_zone_triggered[i]:
				continue
			if absf(player.global_position.x - _act_seven_zone_positions[i]) <= 390.0:
				_start_act_seven_security_encounter(i)
				return
		return
	if is_instance_valid(_city_events) and _city_events.has_method("is_busy") and _city_events.is_busy():
		return
	for i in range(_gang_zones.size()):
		if _gang_zone_triggered[i]:
			continue
		if absf(player.global_position.x - _gang_zones[i]) <= 390.0:
			_spawn_gang_encounter(i)
			return


func _spawn_gang_encounter(zone_index: int) -> void:
	if zone_index < 0 or zone_index >= _gang_zones.size() or not is_instance_valid(player):
		return
	_gang_zone_triggered[zone_index] = true
	_active_gang_zone = zone_index
	_gang_encounter_active = true
	_set_street_combat_music()
	var types: Array[String]
	match zone_index:
		0:
			types = ["thug", "thug", "shooter"]
		1:
			types = ["thug", "bruiser", "thug", "shooter"]
		2:
			types = ["bruiser", "thug", "shooter", "thug"]
		3:
			types = ["thug", "sniper", "bruiser", "shield"]
		_:
			types = ["heavy", "sniper", "tech", "shield", "hunter"]
	_alive_enemies = types.size()
	wave_label.text = "УЛИЧНАЯ БАНДА  •  РАЙОН %d" % (zone_index + 1)
	var center_x: float = _gang_zones[zone_index]
	for i in range(types.size()):
		var kind := types[i]
		var scene: PackedScene = ThugScene
		if kind in ["bruiser", "heavy"]:
			scene = BruiserScene
		elif kind in ["shooter", "sniper", "tech"]:
			scene = StreetShooterScene
		var enemy: CharacterBody2D = scene.instantiate()
		enemy.global_position = Vector2(clampf(center_x + (float(i) - float(types.size() - 1) * 0.5) * 115.0, 120.0, 6900.0), 580.0)
		enemy.target_player = player
		if _academy_has_property(enemy, "combat_role"):
			enemy.set("combat_role", kind)
		enemy.defeated.connect(_on_enemy_defeated)
		add_child(enemy)
	if zone_index == 0:
		var intro := ComicPopupScript.new()
		intro.setup(player.global_position + Vector2(0.0, -152.0), "ОНИ ТЕБЯ ЗАМЕТИЛИ!", Color(1.0, 0.35, 0.24), false, 1.1)
		add_child(intro)


func _on_city_event_started(title: String, event_x: float) -> void:
	_set_street_combat_music()
	if is_instance_valid(_world_event_label):
		_world_event_label.text = "СРОЧНЫЙ ВЫЗОВ  •  %s" % title
		_world_event_label.visible = true
		_world_event_timer = 7.0
	wave_label.text = "ГОРОДСКОЕ СОБЫТИЕ  •  РАЙОН %.0f" % event_x


func _on_city_event_status_changed(message: String) -> void:
	if _act_two_segment_active or _act_three_segment_active or _act_four_segment_active or _act_five_segment_active or _venom_boss_active or _shocker_boss_active or _scorpion_boss_active or _act_seven_campaign_active or _act_seven_final_boss_pending or not _pending_city_story_part.is_empty():
		return
	if is_instance_valid(_world_event_label):
		_world_event_label.text = message
		_world_event_label.visible = true
		_world_event_timer = 5.5


func _on_city_event_completed(title: String, reward: int, headline: String) -> void:
	if _act_seven_campaign_active or _act_seven_final_boss_pending or _scorpion_boss_active:
		return
	score += reward
	city_reputation += 1
	GameProgress.add_bandit_tokens(1)
	if is_instance_valid(player):
		var token_popup := ComicPopupScript.new()
		token_popup.setup(player.global_position + Vector2(0.0, -186.0), "BANDIT TOKEN  +1", Color(1.0, 0.78, 0.26), false, 0.95)
		add_child(token_popup)
	score_label.text = "ОЧКИ: %d" % score
	if is_instance_valid(player):
		if player.has_method("heal"):
			player.heal(8)
		if player.has_method("_add_hype"):
			player._add_hype(12)
		var rage_value := 0.0
		if current_hero_id == "spider_man" and player.get("symbiote_rage") != null:
			rage_value = float(player.get("symbiote_rage"))
		if rage_value >= 70.0:
			headline = "DAILY BUGLE: «ЧЁРНЫЙ КОСТЮМ СПАСАЕТ ГОРОД — НО КТО ОН ТАКОЙ?»"
	if is_instance_valid(_news_headline_label):
		_news_headline_label.text = headline
		_news_headline_label.visible = true
		_news_headline_timer = 13.0
	if is_instance_valid(_world_event_label):
		_world_event_label.text = "СПАСЕНИЕ УДАЛОСЬ  •  %s  •  РЕПУТАЦИЯ +1" % title
		_world_event_label.visible = true
		_world_event_timer = 7.0
	wave_label.text = "СВОБОДНЫЙ ГОРОД  •  ДОВЕРИЕ: %d" % city_reputation
	_set_free_roam_music()
	if not _pending_city_story_part.is_empty():
		return
	if _act_two_progress == 1 and _act_two_events_completed + 1 >= 1:
		_act_two_events_completed += 1
		_queue_city_story_after_delay("eddie")
	elif _act_two_progress == 2 and _act_two_events_completed + 1 >= 2:
		_act_two_events_completed += 1
		_queue_city_story_after_delay("harry")
	elif _act_two_progress == 3 and _act_two_events_completed + 1 >= 3:
		_act_two_events_completed += 1
		_queue_city_story_after_delay("church")
	elif _act_two_progress >= 4 and not _act_three_started:
		_act_two_events_completed += 1
		_queue_city_story_after_delay("act_three_hunt")
	elif _act_three_started and not _act_three_campaign_complete and not _act_three_segment_active and not _venom_boss_active:
		_act_three_events_completed += 1
		if _act_three_events_completed == 1:
			_queue_city_story_after_delay("trail")
		elif _act_three_events_completed == 2:
			_queue_city_story_after_delay("harbor_intro")
	elif _act_three_campaign_complete and not _act_four_campaign_started and not _act_four_segment_active and not _venom_boss_active:
		_act_four_events_completed += 1
		if _act_four_events_completed >= 2:
			_act_four_campaign_started = true
			_queue_city_story_after_delay("act_four_echo")
	elif _act_four_campaign_complete and not _act_five_campaign_started and not _act_five_segment_active and not _shocker_boss_active:
		_act_five_events_completed += 1
		if _act_five_events_completed >= 2:
			_act_five_campaign_started = true
			_queue_city_story_after_delay("act_five_raids")
	elif not _act_three_started:
		_act_two_events_completed += 1

func _queue_city_story_after_delay(part: String) -> void:
	if part.is_empty() or not _pending_city_story_part.is_empty():
		return
	if _act_seven_campaign_active or _act_seven_final_boss_pending or _scorpion_boss_active:
		return
	_pending_city_story_part = part
	_pending_city_story_timer = CITY_STORY_DELAY_SECONDS
	if is_instance_valid(_city_events) and _city_events.has_method("set_enabled"):
		_city_events.set_enabled(false)
	if is_instance_valid(_world_event_label):
		_world_event_label.text = "ГОРОДСКОЕ СОБЫТИЕ ЗАВЕРШЕНО  •  СЮЖЕТ ЧЕРЕЗ 5 СЕКУНД"
		_world_event_label.visible = true
		_world_event_timer = CITY_STORY_DELAY_SECONDS


func _start_scheduled_city_story(part: String) -> void:
	# No queued city chapter may interrupt Act VII's boss gate, final fight or epilogue.
	if _act_seven_campaign_active or _act_seven_final_boss_pending or _scorpion_boss_active:
		_pending_city_story_part = ""
		_pending_city_story_timer = 0.0
		return
	match part:
		"eddie":
			_start_act_two_segment("eddie")
		"harry":
			_start_act_two_segment("harry")
		"church":
			_start_act_two_segment("church")
		"act_three_hunt":
			_start_act_three_hunt()
		"trail":
			_start_act_three_segment("trail")
		"harbor_intro":
			_start_act_three_segment("harbor_intro")
		"act_four_echo":
			_start_act_four_segment("full")
		"act_five_raids":
			_start_act_five_segment("full")
		"act_six_opening":
			_start_act_six_segment()
		_:
			push_warning("Unknown delayed city story part: %s" % part)


func _on_city_event_failed(_title: String) -> void:
	if _open_world_active and not _act_seven_campaign_active:
		_set_free_roam_music()
	if is_instance_valid(_world_event_label):
		_world_event_label.text = "ПРЕСТУПНИКИ СКРЫЛИСЬ  •  ГОРОД ЖДЁТ ТЕБЯ"
		_world_event_label.visible = true
		_world_event_timer = 6.0


func _start_act_three_hunt() -> void:
	_start_act_three_segment("hunt")


func _start_act_three_segment(part: String) -> void:
	if _act_three_segment_active or _venom_boss_active or not is_instance_valid(player):
		return
	_act_three_active_part = part
	_act_three_return_watchdog = 0.0
	_act_three_segment_active = true
	if is_instance_valid(_city_events) and _city_events.has_method("set_enabled"):
		_city_events.set_enabled(false)
	_act_three_frozen_enemies.clear()
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and not enemy.is_dead:
			_act_three_frozen_enemies.append(enemy)
			enemy.set_process(false)
			enemy.set_physics_process(false)
	player.visible = false
	player.set_process(false)
	player.set_physics_process(false)
	player.set_process_input(false)
	$HUD/TopLeft.visible = false
	$HUD/TopRight.visible = false
	$HUD/TopCenter.visible = false
	$HUD/ControlsHint.visible = false
	if is_instance_valid(_world_event_label):
		_world_event_label.visible = false
	if is_instance_valid(_news_headline_label):
		_news_headline_label.visible = false
	_street_story = StorySequenceScene.instantiate() as Control
	_street_story.name = "ActThree_%s" % part
	_street_story.act_three_story_finished.connect(_on_act_three_hunt_finished)
	_street_story.act_three_boss_requested.connect(_start_venom_boss_encounter)
	hud_layer.add_child(_street_story)
	_street_story.start_act_three_story(part)
	SoundFX.set_music_theme("venom_hunt")


func _restore_act_three_enemies() -> void:
	for enemy in _act_three_frozen_enemies:
		if is_instance_valid(enemy) and not enemy.is_dead:
			enemy.target_player = player
			enemy.set_process(true)
			enemy.set_physics_process(true)
	_act_three_frozen_enemies.clear()


func _restore_venom_frozen_enemies() -> void:
	for enemy in _venom_frozen_enemies:
		if is_instance_valid(enemy) and not enemy.is_dead:
			enemy.target_player = player
			enemy.set_process(true)
			enemy.set_physics_process(true)
	_venom_frozen_enemies.clear()


func _restore_venom_frozen_props() -> void:
	for prop in _venom_frozen_props:
		if is_instance_valid(prop) and not prop.is_queued_for_deletion():
			prop.visible = true
			prop.set_process(true)
	_venom_frozen_props.clear()

func _on_act_three_hunt_finished() -> void:
	if not _act_three_segment_active:
		return
	var completed_part := _act_three_active_part if not _act_three_active_part.is_empty() else "hunt"
	if is_instance_valid(_street_story):
		completed_part = str(_street_story.get("_act_three_part"))
		_street_story.queue_free()
	_street_story = null
	_act_three_active_part = ""
	_act_three_return_watchdog = 0.0
	_restore_act_three_enemies()
	if is_instance_valid(player) and player.has_method("set_symbiote_mode"):
		player.set_symbiote_mode(false)
	_act_three_segment_active = false
	_act_three_started = true
	if completed_part == "after_harbor":
		_act_three_campaign_complete = true
	wave_label.text = "АКТ III  •  ДАННЫЕ СОХРАНЕНЫ" if completed_part == "after_harbor" else "АКТ III  •  ОХОТА ПРОДОЛЖАЕТСЯ"
	_restore_interactive_city_state()
	_set_free_roam_music()


func _start_venom_boss_encounter(act_four_variant: bool = false) -> void:
	if _venom_boss_active or not is_instance_valid(player):
		return
	if is_instance_valid(_street_story):
		_street_story.queue_free()
		_street_story = null
	_venom_boss_act_four = act_four_variant
	if act_four_variant:
		_act_four_segment_active = false
		_act_four_active_part = ""
		_act_four_return_watchdog = 0.0
		_restore_act_four_enemies()
	else:
		_act_three_segment_active = false
		_restore_act_three_enemies()
	_venom_boss_active = true

	# Save the live city and build a separate world-space arena beside it.
	_venom_saved_player_position = player.global_position
	_venom_arena_origin_x = clampf(player.global_position.x - 720.0, 0.0, 4600.0)
	_venom_saved_street_art_visible = street_art.visible
	_venom_saved_pizza_sign_visible = $PizzaSign.visible
	_venom_saved_taxi_visible = $TaxiPlatform.visible
	_venom_saved_dumpster_visible = $DumpsterPlatform.visible
	_venom_saved_taxi_collision_disabled = $TaxiPlatform/TaxiShape.disabled
	_venom_saved_dumpster_collision_disabled = $DumpsterPlatform/DumpsterShape.disabled
	street_art.visible = false
	$PizzaSign.visible = false
	$TaxiPlatform.visible = false
	$DumpsterPlatform.visible = false
	$TaxiPlatform/TaxiShape.set_deferred("disabled", true)
	$DumpsterPlatform/DumpsterShape.set_deferred("disabled", true)

	# Hide, but preserve, city props so they can be restored after the fight.
	_venom_frozen_props.clear()
	for prop in get_tree().get_nodes_in_group("props"):
		if is_instance_valid(prop) and prop is Node2D:
			var city_prop := prop as Node2D
			_venom_frozen_props.append(city_prop)
			city_prop.visible = false
			city_prop.set_process(false)

	if is_instance_valid(_city_events) and _city_events.has_method("set_enabled"):
		_city_events.set_enabled(false)
	_venom_frozen_enemies.clear()
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and not enemy.is_dead:
			_venom_frozen_enemies.append(enemy)
			enemy.set_process(false)
			enemy.set_physics_process(false)

	player.visible = true
	player.set_process(true)
	player.set_physics_process(true)
	player.set_process_input(true)
	player.velocity = Vector2.ZERO
	player.global_position = Vector2(_venom_saved_player_position.x, 580.0)
	if player.has_method("set_symbiote_mode"):
		player.set_symbiote_mode(false)

	$HUD/TopLeft.visible = true
	$HUD/TopRight.visible = true
	$HUD/TopCenter.visible = true
	$HUD/ControlsHint.visible = true
	controls_hint.text = "A/D — ДВИЖЕНИЕ  |  SPACE — ПРЫЖОК  |  J — КОМБО  |  K / ПКМ — ПАУТИНА (ОТКРЫВАЕТ ВЕНОМА)  |  C / SHIFT — РЫВОК"

	var arena_left := _venom_arena_origin_x + 120.0
	var arena_right := _venom_arena_origin_x + 2280.0
	var direction := 1.0 if player.global_position.x < _venom_arena_origin_x + 1440.0 else -1.0
	var boss := VenomBossScene.instantiate() as CharacterBody2D
	if act_four_variant and boss.has_method("configure_echo_variant"):
		boss.configure_echo_variant()
	boss.global_position = Vector2(
		clampf(player.global_position.x + direction * 520.0, arena_left + 120.0, arena_right - 120.0),
		580.0
	)
	boss.set_arena_bounds(arena_left, arena_right)
	boss.target_player = player
	boss.main_scene = self
	boss.health_changed.connect(_on_venom_boss_health_changed)
	boss.escaped.connect(_on_venom_boss_escaped)
	_venom_boss = boss
	add_child(_venom_boss)

	_create_venom_boss_hud()
	_on_venom_boss_health_changed(boss.hp, boss.max_hp)
	wave_label.text = "АКТ IV  •  КАМЕРА ECHO" if act_four_variant else "АКТ III  •  ПОРТ РЕД-ХУК"
	_world_event_timer = 0.0
	if is_instance_valid(_world_event_label):
		_world_event_label.visible = false
	SoundFX.set_music_theme("venom_battle")

	var intro := ComicPopupScript.new()
	intro.setup(boss.global_position + Vector2(0.0, -250.0), "PIER 41  •  BOSS ENCOUNTER", Color(1.0, 0.34, 0.25), true, 1.2)
	add_child(intro)

	camera.global_position = Vector2((player.global_position.x + boss.global_position.x) * 0.5, 360.0)
	_venom_harbor_backdrop = (EchoChamberBackdropScene if act_four_variant else VenomHarborBackdropScene).instantiate() as Node2D
	_venom_harbor_backdrop.position = Vector2(_venom_arena_origin_x, 0.0)
	add_child(_venom_harbor_backdrop)

func _create_venom_boss_hud() -> void:
	if is_instance_valid(_venom_boss_hud):
		_venom_boss_hud.queue_free()
	_venom_boss_hud = Control.new()
	_venom_boss_hud.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_venom_boss_hud.offset_left = -282.0
	_venom_boss_hud.offset_top = 72.0
	_venom_boss_hud.offset_right = 282.0
	_venom_boss_hud.offset_bottom = 148.0
	_venom_boss_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(_venom_boss_hud)
	_venom_boss_title_label = Label.new()
	_venom_boss_title_label.position = Vector2(0.0, 0.0)
	_venom_boss_title_label.size = Vector2(564.0, 22.0)
	_venom_boss_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_venom_boss_title_label.add_theme_font_size_override("font_size", 18)
	_venom_boss_title_label.add_theme_color_override("font_color", Color(0.95, 0.96, 1.0))
	_venom_boss_title_label.add_theme_color_override("font_outline_color", Color(0.01, 0.01, 0.02))
	_venom_boss_title_label.add_theme_constant_override("outline_size", 5)
	_venom_boss_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_venom_boss_hud.add_child(_venom_boss_title_label)
	var back := ColorRect.new()
	back.position = Vector2(0.0, 27.0)
	back.size = Vector2(564.0, 22.0)
	back.color = Color(0.018, 0.022, 0.032, 0.94)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_venom_boss_hud.add_child(back)
	_venom_boss_bar_fill = ColorRect.new()
	_venom_boss_bar_fill.position = Vector2(4.0, 4.0)
	_venom_boss_bar_fill.size = Vector2(556.0, 14.0)
	_venom_boss_bar_fill.color = Color(0.77, 0.10, 0.16)
	_venom_boss_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.add_child(_venom_boss_bar_fill)
	var boss_hint := Label.new()
	boss_hint.position = Vector2(0.0, 54.0)
	boss_hint.size = Vector2(564.0, 18.0)
	boss_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_hint.text = "ПАУТИНА СРЫВАЕТ ЗАЩИТУ  •  УКЛОНЯЙСЯ ОТ КРАСНЫХ МЕТОК"
	boss_hint.add_theme_font_size_override("font_size", 11)
	boss_hint.add_theme_color_override("font_color", Color(0.66, 0.82, 0.92))
	boss_hint.add_theme_color_override("font_outline_color", Color(0.005, 0.008, 0.018))
	boss_hint.add_theme_constant_override("outline_size", 3)
	boss_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_venom_boss_hud.add_child(boss_hint)


func _on_venom_boss_health_changed(current_hp: int, maximum_hp: int) -> void:
	if not is_instance_valid(_venom_boss_bar_fill):
		return
	var ratio := clampf(float(current_hp) / float(maximum_hp), 0.0, 1.0)
	_venom_boss_bar_fill.size.x = 556.0 * ratio
	if is_instance_valid(_venom_boss_title_label):
		_venom_boss_title_label.text = "VENOM  •  %s" % ("RAGE PHASE" if ratio <= 0.52 else "EDDIE BROCK / SYMBIOTE")
		_venom_boss_bar_fill.color = Color(0.98, 0.16, 0.12) if ratio <= 0.52 else Color(0.72, 0.82, 0.94)


func _on_venom_boss_escaped(_boss_node: CharacterBody2D) -> void:
	if not _venom_boss_active:
		return
	var escaped_during_act_four := _venom_boss_act_four
	_venom_boss_act_four = false
	_venom_boss_active = false
	score += 1100
	score_label.text = "ОЧКИ: %d" % score
	if is_instance_valid(_venom_boss_hud):
		_venom_boss_hud.queue_free()
	_venom_boss_hud = null
	_venom_boss_bar_fill = null
	_venom_boss_title_label = null
	if is_instance_valid(_venom_harbor_backdrop):
		_venom_harbor_backdrop.visible = false
		_venom_harbor_backdrop.queue_free()
	_venom_harbor_backdrop = null
	street_art.visible = _venom_saved_street_art_visible
	$PizzaSign.visible = _venom_saved_pizza_sign_visible
	_venom_boss = null
	_restore_venom_frozen_enemies()
	_restore_venom_frozen_props()
	$TaxiPlatform.visible = _venom_saved_taxi_visible
	$DumpsterPlatform.visible = _venom_saved_dumpster_visible
	$TaxiPlatform/TaxiShape.set_deferred("disabled", _venom_saved_taxi_collision_disabled)
	$DumpsterPlatform/DumpsterShape.set_deferred("disabled", _venom_saved_dumpster_collision_disabled)
	if is_instance_valid(player):
		player.global_position = _venom_saved_player_position
		player.heal(14)
		player.velocity = Vector2.ZERO
	var popup := ComicPopupScript.new()
	popup.setup(player.global_position + Vector2(0.0, -170.0), "VENOM RETREATED!  +1100", Color(0.42, 0.91, 1.0), false, 1.1)
	add_child(popup)
	if _debug_boss_preview:
		_debug_boss_preview = false
		_debug_boss_arena_started = false
		_debug_boss_return_watchdog = 0.0
		if is_instance_valid(player) and current_hero_id == "spider_man" and player.has_method("set_symbiote_mode"):
			player.set_symbiote_mode(_debug_boss_saved_symbiote_mode)
		_restore_city_after_debug_preview()
		_restore_city_hud_after_debug_preview()
		_restore_debug_city_state()
		_ensure_playable_city_player()
		return
	if escaped_during_act_four:
		SoundFX.set_music_theme("echo")
		_start_act_four_segment("epilogue")
	else:
		SoundFX.set_music_theme("venom_hunt")
		_start_act_three_segment("after_harbor")

func _start_act_four_segment(part: String = "full") -> void:
	if _act_four_segment_active or _venom_boss_active or not is_instance_valid(player):
		return
	_act_four_active_part = part
	_act_four_return_watchdog = 0.0
	_act_four_segment_active = true
	if is_instance_valid(_city_events) and _city_events.has_method("set_enabled"):
		_city_events.set_enabled(false)
	_act_four_frozen_enemies.clear()
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and not enemy.is_dead:
			_act_four_frozen_enemies.append(enemy)
			enemy.set_process(false)
			enemy.set_physics_process(false)
	player.visible = false
	player.set_process(false)
	player.set_physics_process(false)
	player.set_process_input(false)
	$HUD/TopLeft.visible = false
	$HUD/TopRight.visible = false
	$HUD/TopCenter.visible = false
	$HUD/ControlsHint.visible = false
	if is_instance_valid(_world_event_label):
		_world_event_label.visible = false
	if is_instance_valid(_news_headline_label):
		_news_headline_label.visible = false
	_street_story = StorySequenceScene.instantiate() as Control
	_street_story.name = "ActFour_%s" % part
	_street_story.act_four_story_finished.connect(_on_act_four_story_finished)
	_street_story.act_four_boss_requested.connect(_start_venom_boss_encounter.bind(true))
	hud_layer.add_child(_street_story)
	_street_story.start_act_four_story(part)
	SoundFX.set_music_theme("echo")


func _restore_act_four_enemies() -> void:
	for enemy in _act_four_frozen_enemies:
		if is_instance_valid(enemy) and not enemy.is_dead:
			enemy.target_player = player
			enemy.set_process(true)
			enemy.set_physics_process(true)
	_act_four_frozen_enemies.clear()


func _on_act_four_story_finished() -> void:
	if not _act_four_segment_active:
		return
	var completed_part := _act_four_active_part
	if is_instance_valid(_street_story):
		completed_part = "epilogue" if str(_street_story.get("_act_four_part")) == "epilogue" else completed_part
		_street_story.queue_free()
	_street_story = null
	_act_four_active_part = ""
	_act_four_return_watchdog = 0.0
	_restore_act_four_enemies()
	if is_instance_valid(player) and player.has_method("set_symbiote_mode"):
		player.set_symbiote_mode(false)
	_act_four_segment_active = false
	if completed_part == "epilogue":
		_act_four_campaign_complete = true
		wave_label.text = "АКТ IV  •  ЭХО СОХРАНЕНО"
	else:
		wave_label.text = "АКТ IV  •  ИССЛЕДОВАНИЕ ПРОДОЛЖАЕТСЯ"
	_restore_interactive_city_state()
	_set_free_roam_music()


func _start_act_five_segment(part: String = "full") -> void:
	if _act_five_segment_active or _shocker_boss_active or not is_instance_valid(player):
		return
	_act_five_active_part = part
	_act_five_return_watchdog = 0.0
	_act_five_segment_active = true
	if is_instance_valid(_city_events) and _city_events.has_method("set_enabled"):
		_city_events.set_enabled(false)
	_act_five_frozen_enemies.clear()
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and not enemy.is_dead:
			_act_five_frozen_enemies.append(enemy)
			enemy.set_process(false)
			enemy.set_physics_process(false)
	player.visible = false
	player.set_process(false)
	player.set_physics_process(false)
	player.set_process_input(false)
	$HUD/TopLeft.visible = false
	$HUD/TopRight.visible = false
	$HUD/TopCenter.visible = false
	$HUD/ControlsHint.visible = false
	if is_instance_valid(_world_event_label):
		_world_event_label.visible = false
	if is_instance_valid(_news_headline_label):
		_news_headline_label.visible = false
	_street_story = StorySequenceScene.instantiate() as Control
	_street_story.name = "ActFive_%s" % part
	_street_story.act_five_story_finished.connect(_on_act_five_story_finished)
	_street_story.act_five_boss_requested.connect(_start_shocker_boss_encounter)
	_street_story.act_five_choice_recorded.connect(_on_act_five_choice_recorded)
	_street_story.vibro_emitter_collected.connect(_on_vibro_emitter_collected)
	hud_layer.add_child(_street_story)
	_street_story.start_act_five_story(part)
	SoundFX.set_music_theme("shocker_story")



func _start_act_six_segment() -> void:
	if _act_six_segment_active or _act_six_campaign_complete or not _act_five_campaign_complete or not is_instance_valid(player):
		return
	if current_hero_id != "spider_man":
		var starting_ratio := float(player.hp) / float(maxi(1, player.max_hp))
		var starting_focus := int(player.get("focus"))
		var starting_focus_boost := float(player.get("focus_boost_timer"))
		_spawn_hero("spider_man", player.global_position, starting_ratio, int(player.hype), starting_focus, starting_focus_boost)
	var resume_part_three := _act_six_resume_part_three
	var resume_part_two := _act_six_resume_part_two
	_act_six_resume_part_three = false
	_act_six_resume_part_two = false
	_act_six_intro_pending = false
	_act_six_active_part = "part_three" if resume_part_three else ("part_two" if resume_part_two else "opening")
	_act_six_return_watchdog = 0.0
	_act_six_segment_active = true
	_act_six_campaign_started = true
	if is_instance_valid(_city_events) and _city_events.has_method("set_enabled"):
		_city_events.set_enabled(false)
	_act_six_frozen_enemies.clear()
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and not enemy.is_dead:
			_act_six_frozen_enemies.append(enemy)
			enemy.set_process(false)
			enemy.set_physics_process(false)
	player.visible = false
	player.set_process(false)
	player.set_physics_process(false)
	player.set_process_input(false)
	$HUD/TopLeft.visible = false
	$HUD/TopRight.visible = false
	$HUD/TopCenter.visible = false
	$HUD/ControlsHint.visible = false
	if is_instance_valid(_world_event_label):
		_world_event_label.visible = false
	if is_instance_valid(_news_headline_label):
		_news_headline_label.visible = false
	_street_story = StorySequenceScene.instantiate() as Control
	_street_story.name = "ActSix_part_three" if resume_part_three else ("ActSix_part_two" if resume_part_two else "ActSix_opening")
	_street_story.act_six_story_finished.connect(_on_act_six_story_finished)
	_street_story.act_six_part_two_started.connect(_on_act_six_part_two_started)
	_street_story.act_six_part_two_finished.connect(_on_act_six_part_two_finished)
	_street_story.act_six_final_impulse.connect(_on_act_six_final_impulse)
	_street_story.act_six_environment_changed.connect(_on_act_six_environment_changed)
	_street_story.act_six_chase_started.connect(_on_act_six_chase_started)
	_street_story.act_six_boss_started.connect(_on_act_six_boss_started)
	_street_story.act_six_final_finished.connect(_on_act_six_final_finished)
	hud_layer.add_child(_street_story)
	if resume_part_three:
		_street_story.start_act_six_part_three()
	elif resume_part_two:
		_street_story.start_act_six_part_two(_act_five_choice, _vibro_emitter_collected)
	else:
		_street_story.start_act_six_story(_act_five_choice, _vibro_emitter_collected)
	SoundFX.set_music_theme("echo")


func _on_act_six_environment_changed(mode: String) -> void:
	if not is_instance_valid(_street_story):
		return
	if mode.is_empty():
		_clear_act_six_environment()
		_street_story.call("set_act_six_world_backdrop_enabled", false)
		_street_story.call("set_act_six_world_space_active", false)
		return
	if not _act_six_world_scene_active:
		_act_six_world_scene_active = true
		_hide_city_for_act_six_world()
		if _act_six_environment_hidden_nodes.is_empty():
			for world_enemy in get_tree().get_nodes_in_group("enemies"):
				if world_enemy is CanvasItem:
					_act_six_environment_hidden_nodes.append(world_enemy as CanvasItem)
					(world_enemy as CanvasItem).visible = false
	if not is_instance_valid(_act_six_environment):
		_act_six_saved_camera_position = camera.global_position
		_act_six_saved_camera_zoom = camera.zoom
		_act_six_saved_camera_limits = Vector4i(camera.limit_left, camera.limit_top, camera.limit_right, camera.limit_bottom)
		_act_six_camera_state_saved = true
		_act_six_environment = K7SequenceEnvironmentScene.instantiate() as Node2D
		_act_six_environment.name = "K7SequenceEnvironment"
		add_child(_act_six_environment)
	camera.enabled = true
	camera.make_current()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 7000
	camera.limit_bottom = 720
	camera.global_position = Vector2(640.0, 360.0)
	camera.zoom = Vector2.ONE
	_act_six_environment.call("set_mode", mode)
	_street_story.call("set_act_six_world_backdrop_enabled", true)
	var stage_is_part_three_cinematic: bool = _street_story._stage in [
		_street_story.Stage.ACT_SIX_LIMITER,
		_street_story.Stage.ACT_SIX_EDDIE_REVEAL,
		_street_story.Stage.ACT_SIX_UNLOCK,
		_street_story.Stage.ACT_SIX_IMPULSE
	]
	var use_live_world_actors: bool = mode in ["chase", "arena", "nightmare", "aftermath"] and not stage_is_part_three_cinematic
	_street_story.call("set_act_six_world_space_active", use_live_world_actors)
	if mode == "arena" and _act_six_world_phase != "arena":
		# A normal chase hands the same Venom actor into the arena. A direct F9
		# jump to Boss Intro/Fight has no chase phase to prepare that actor, so
		# build the arena here as well; the following boss_started signal unfreezes it.
		_setup_act_six_boss_arena()
	elif mode == "nightmare" and _debug_story_preview:
		if _street_story._stage == _street_story.Stage.ACT_SIX_NIGHTMARE:
			_setup_act_six_nightmare_preview(false)
		elif _street_story._stage == _street_story.Stage.ACT_SIX_TRAPPED:
			_setup_act_six_nightmare_preview(true)
	elif mode == "aftermath":
		_act_six_world_gameplay_active = false


func _setup_act_six_nightmare_preview(trapped: bool) -> void:
	# F9 can jump straight to the transformation or the surrounded tableau.
	# Build the same physical K-7 actors rather than leaving an empty backdrop.
	if not is_instance_valid(player) or not is_instance_valid(_act_six_environment):
		return
	_setup_act_six_boss_arena()
	_on_act_six_boss_started()
	player.visible = true
	player.velocity = Vector2.ZERO
	player.global_position = Vector2(3660.0, 560.0)
	player.facing = 1
	_act_six_world_venom.call(
		"configure_nightmare_preview",
		player,
		self,
		Vector2(4100.0, 560.0),
		2380.0,
		6650.0,
		not trapped
	)
	if trapped:
		_act_six_world_gameplay_active = false
		_act_six_environment.call("trap_player_with_tendrils", player.global_position)
		player.velocity = Vector2.ZERO
		player.set_process(false)
		player.set_physics_process(false)
		player.set_process_input(false)
		_act_six_world_venom.call("set_frozen", true)
	else:
		_act_six_world_gameplay_active = true
		_act_six_world_venom.call("set_frozen", false)
	camera.global_position = Vector2(3880.0, 360.0)


func _hide_city_for_act_six_world() -> void:
	for node in [street_art, $PizzaSign, $TaxiPlatform, $DumpsterPlatform]:
		if is_instance_valid(node):
			_act_six_city_visibility[node] = node.visible
			node.visible = false
	for shape in [$FloorBody/FloorShape, $FloorBody/LeftWall, $FloorBody/RightWall, $TaxiPlatform/TaxiShape, $DumpsterPlatform/DumpsterShape]:
		if is_instance_valid(shape):
			_act_six_city_collision_states[shape] = shape.disabled
			shape.set_deferred("disabled", true)
	for prop in get_tree().get_nodes_in_group("props"):
		if is_instance_valid(prop) and prop is CanvasItem:
			_act_six_city_visibility[prop] = prop.visible
			prop.visible = false
			prop.set_process(false)
			prop.set_physics_process(false)


func _restore_act_six_city_world() -> void:
	for node in _act_six_city_visibility.keys():
		if is_instance_valid(node):
			node.visible = bool(_act_six_city_visibility[node])
			if node is Node:
				(node as Node).set_process(true)
				(node as Node).set_physics_process(true)
	_act_six_city_visibility.clear()
	for shape in _act_six_city_collision_states.keys():
		if is_instance_valid(shape):
			shape.set_deferred("disabled", bool(_act_six_city_collision_states[shape]))
	_act_six_city_collision_states.clear()


func _on_act_six_chase_started() -> void:
	_act_six_world_phase = "chase"
	_act_six_world_gameplay_active = true
	_act_six_door_count = 0
	if not is_instance_valid(_act_six_environment):
		return
	_act_six_environment.call("set_mode", "chase")
	if is_instance_valid(player):
		player.visible = true
		player.set_process(true)
		player.set_physics_process(true)
		player.set_process_input(true)
		player.velocity = Vector2.ZERO
		player.global_position = Vector2(170.0, 560.0)
		player.facing = 1
		player.set("symbiote_suit", false)
		player.set("_symbiote_shield_extend", 0.0)
		player.set("symbiote_rage", 0.0)
		if player.has_method("set_mask_expression"):
			player.set_mask_expression("squint", 1.1)
	_act_six_world_venom = ActSixVenomScene.instantiate() as CharacterBody2D
	_act_six_world_venom.name = "ActSixFinalVenom"
	_act_six_world_venom.global_position = Vector2(40.0, 560.0)
	add_child(_act_six_world_venom)
	_act_six_world_venom.call("configure_chase", player, self)
	_act_six_world_venom.connect("health_changed", Callable(self, "_on_act_six_boss_health_changed"))
	_act_six_world_venom.connect("phase_changed", Callable(self, "_on_act_six_boss_phase_changed"))
	_act_six_world_venom.connect("wall_breach_requested", Callable(self, "_on_act_six_venom_wall_breached"))
	_act_six_world_venom.connect("phase_three_started", Callable(self, "_on_act_six_venom_phase_three_started"))
	_act_six_world_venom.connect("cliffhanger_reached", Callable(self, "_on_act_six_world_cliffhanger_reached"))
	$HUD/TopLeft.visible = true
	$HUD/TopRight.visible = true
	$HUD/TopCenter.visible = true
	$HUD/ControlsHint.visible = true
	wave_label.text = "K-7  •  НИЖНИЙ УРОВЕНЬ"
	controls_hint.text = "A/D — БЕГ  |  SPACE — ПРЫЖОК  |  ПОСЛЕ ДВЕРИ: РАЗВЕРНИСЬ И НАЖМИ Y — ЗАПЕЧАТАТЬ  |  K/ПКМ — ПАУТИНА  |  C — WEB ZIP  |  ЛКМ — УДАР"
	camera.global_position = Vector2(640.0, 360.0)


func _setup_act_six_boss_arena() -> void:
	_act_six_world_phase = "arena"
	if is_instance_valid(_act_six_environment):
		_act_six_environment.call("set_mode", "arena")
	if is_instance_valid(player):
		player.velocity = Vector2.ZERO
		player.global_position = Vector2(3660.0, 560.0)
		player.facing = 1
		player.set_process(false)
		player.set_physics_process(false)
		player.set_process_input(false)
	if not is_instance_valid(_act_six_world_venom):
		_act_six_world_venom = ActSixVenomScene.instantiate() as CharacterBody2D
		_act_six_world_venom.name = "ActSixFinalVenom"
		add_child(_act_six_world_venom)
		_act_six_world_venom.connect("health_changed", Callable(self, "_on_act_six_boss_health_changed"))
		_act_six_world_venom.connect("phase_changed", Callable(self, "_on_act_six_boss_phase_changed"))
		_act_six_world_venom.connect("wall_breach_requested", Callable(self, "_on_act_six_venom_wall_breached"))
		_act_six_world_venom.connect("phase_three_started", Callable(self, "_on_act_six_venom_phase_three_started"))
		_act_six_world_venom.connect("cliffhanger_reached", Callable(self, "_on_act_six_world_cliffhanger_reached"))
	_act_six_world_venom.call("configure_boss", player, self, Vector2(4100.0, 560.0), 2380.0, 6650.0)
	_act_six_world_venom.call("set_frozen", true)
	_create_act_six_boss_hud()
	_on_act_six_boss_health_changed(int(_act_six_world_venom.get("hp")), int(_act_six_world_venom.get("max_hp")))
	camera.global_position = Vector2(3100.0, 360.0)


func _on_act_six_boss_started() -> void:
	_act_six_world_phase = "arena"
	_act_six_world_gameplay_active = true
	if is_instance_valid(player):
		player.visible = true
		player.set_process(true)
		player.set_physics_process(true)
		player.set_process_input(true)
	if is_instance_valid(_act_six_world_venom):
		_act_six_world_venom.call("set_frozen", false)
	$HUD/TopLeft.visible = true
	$HUD/TopRight.visible = true
	$HUD/TopCenter.visible = true
	$HUD/ControlsHint.visible = true
	wave_label.text = "ФИНАЛЬНЫЙ БОЙ  •  ВЕНОМ"
	controls_hint.text = "A/D — ДВИЖЕНИЕ  |  SPACE — ПРЫЖОК  |  K/ПКМ — ПАУТИНА  |  УДЕРЖ. ПКМ — КАЧАНИЕ  |  C — WEB ZIP  |  J/ЛКМ — КОМБО"


func try_act_six_door_close() -> bool:
	if not _act_six_world_gameplay_active or _act_six_world_phase != "chase" or not is_instance_valid(player) or not is_instance_valid(_act_six_environment):
		return false
	var door_states: Array = _act_six_environment.get("doors_succeeded")
	for i in range(door_states.size()):
		if bool(door_states[i]):
			continue
		var positions: Array[float] = [560.0, 1160.0, 1760.0]
		if player.facing < 0 and player.global_position.x >= positions[i] + 58.0 and player.global_position.x <= positions[i] + 158.0:
			if bool(_act_six_environment.call("close_blast_door", i)):
				_act_six_door_count += 1
				SoundFX.play_sfx("thwip", 0.025)
				SoundFX.play_sfx("metal_clang", 0.025)
				wave_label.text = "K-7  •  БАРЬЕРЫ %d / 3" % _act_six_door_count
				return true
	return false


func _process_act_six_world_camera(delta: float) -> void:
	if not _act_six_world_scene_active or not is_instance_valid(player):
		return
	var center_x := player.global_position.x
	if is_instance_valid(_act_six_world_venom):
		center_x = (player.global_position.x + _act_six_world_venom.global_position.x) * 0.5
	var target := Vector2(clampf(center_x, 640.0, 6360.0), 360.0)
	camera.global_position = camera.global_position.lerp(target, clampf(7.5 * delta, 0.0, 1.0))
	if not _act_six_world_gameplay_active or _act_six_world_phase != "chase":
		return
	if player.global_position.x >= 2180.0:
		if _act_six_door_count >= 3:
			_act_six_world_gameplay_active = false
			player.velocity = Vector2.ZERO
			player.set_process(false)
			player.set_physics_process(false)
			player.set_process_input(false)
			if is_instance_valid(_act_six_world_venom):
				_act_six_world_venom.call("set_frozen", true)
			if is_instance_valid(_street_story):
				_street_story.call("complete_act_six_chase")
		else:
			player.global_position.x = 2160.0
			player.velocity.x = 0.0
			wave_label.text = "ЗАКРОЙ ВСЕ ТРИ ВЗРЫВОЗАЩИТНЫЕ ДВЕРИ ПАУТИНОЙ"


func _on_act_six_boss_health_changed(current_hp: int, maximum_hp: int) -> void:
	if not is_instance_valid(_act_six_boss_fill):
		return
	var ratio := clampf(float(current_hp) / float(maximum_hp), 0.0, 1.0)
	_act_six_boss_fill.size.x = 584.0 * ratio


func _on_act_six_boss_phase_changed(next_phase: int) -> void:
	if is_instance_valid(_act_six_boss_title):
		_act_six_boss_title.text = "ВЕНОМ  •  ФАЗА %d" % next_phase


func _create_act_six_boss_hud() -> void:
	if is_instance_valid(_act_six_boss_hud):
		_act_six_boss_hud.queue_free()
	_act_six_boss_hud = Control.new()
	_act_six_boss_hud.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_act_six_boss_hud.offset_left = -300.0
	_act_six_boss_hud.offset_top = 82.0
	_act_six_boss_hud.offset_right = 300.0
	_act_six_boss_hud.offset_bottom = 134.0
	_act_six_boss_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(_act_six_boss_hud)
	_act_six_boss_title = Label.new()
	_act_six_boss_title.position = Vector2.ZERO
	_act_six_boss_title.size = Vector2(600.0, 24.0)
	_act_six_boss_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_act_six_boss_title.text = "ВЕНОМ  •  ФАЗА 1"
	_act_six_boss_title.add_theme_font_size_override("font_size", 19)
	_act_six_boss_title.add_theme_color_override("font_color", Color(0.94, 0.97, 1.0))
	_act_six_boss_title.add_theme_color_override("font_outline_color", Color.BLACK)
	_act_six_boss_title.add_theme_constant_override("outline_size", 5)
	_act_six_boss_hud.add_child(_act_six_boss_title)
	var bar_back := ColorRect.new()
	bar_back.position = Vector2(0.0, 29.0)
	bar_back.size = Vector2(600.0, 19.0)
	bar_back.color = Color(0.02, 0.025, 0.035, 0.94)
	_act_six_boss_hud.add_child(bar_back)
	_act_six_boss_fill = ColorRect.new()
	_act_six_boss_fill.position = Vector2(4.0, 4.0)
	_act_six_boss_fill.size = Vector2(584.0, 11.0)
	_act_six_boss_fill.color = Color(0.55, 0.07, 0.10)
	bar_back.add_child(_act_six_boss_fill)


func _on_act_six_venom_wall_breached() -> void:
	if is_instance_valid(_act_six_environment):
		_act_six_environment.call("breach_courtyard_wall")
		_act_six_environment.call("set_mode", "nightmare")
	if is_instance_valid(_act_six_world_venom) and _act_six_world_venom.has_method("advance_into_courtyard"):
		_act_six_world_venom.call("advance_into_courtyard")
	if is_instance_valid(player) and player.has_method("set_mask_expression"):
		player.set_mask_expression("fear", 3.6)
	SoundFX.play_sfx("metal_crash", 0.035)
	add_shake(18.0)


func _on_act_six_venom_phase_three_started() -> void:
	if is_instance_valid(_act_six_environment):
		_act_six_environment.call("set_mode", "nightmare")
		_act_six_environment.call("set_nightmare_focus", player.global_position if is_instance_valid(player) else Vector2(4100.0, 560.0))
	if is_instance_valid(player) and player.has_method("set_mask_expression"):
		player.set_mask_expression("fear", 5.0)
	if is_instance_valid(_act_six_boss_title):
		_act_six_boss_title.text = "ВЕНОМ  •  ФАЗА 3  •  СИМБИОТИЧЕСКАЯ МАССА"


func _on_act_six_world_cliffhanger_reached() -> void:
	if not _act_six_world_gameplay_active:
		return
	_act_six_world_gameplay_active = false
	if is_instance_valid(_act_six_environment) and is_instance_valid(player):
		_act_six_environment.call("trap_player_with_tendrils", player.global_position)
	if is_instance_valid(player):
		player.velocity = Vector2.ZERO
		player.set_process(false)
		player.set_physics_process(false)
		player.set_process_input(false)
	if is_instance_valid(_act_six_world_venom):
		_act_six_world_venom.call("set_frozen", true)
	if is_instance_valid(_street_story):
		_street_story.call("complete_act_six_boss_fight")


func _clear_act_six_environment() -> void:
	if is_instance_valid(_street_story) and _street_story.has_method("set_act_six_world_backdrop_enabled"):
		_street_story.call("set_act_six_world_backdrop_enabled", false)
	if is_instance_valid(_street_story) and _street_story.has_method("set_act_six_world_space_active"):
		_street_story.call("set_act_six_world_space_active", false)
	_act_six_world_scene_active = false
	_act_six_world_gameplay_active = false
	_act_six_world_phase = ""
	if is_instance_valid(_act_six_world_venom):
		_act_six_world_venom.queue_free()
	_act_six_world_venom = null
	if is_instance_valid(_act_six_boss_hud):
		_act_six_boss_hud.queue_free()
	_act_six_boss_hud = null
	_act_six_boss_fill = null
	_act_six_boss_title = null
	for hidden_node in _act_six_environment_hidden_nodes:
		if is_instance_valid(hidden_node):
			hidden_node.visible = true
	_act_six_environment_hidden_nodes.clear()
	if is_instance_valid(_act_six_environment):
		_act_six_environment.visible = false
		var environment_parent := _act_six_environment.get_parent()
		if environment_parent != null:
			environment_parent.remove_child(_act_six_environment)
		_act_six_environment.queue_free()
	_act_six_environment = null
	_restore_act_six_city_world()
	if _act_six_camera_state_saved and is_instance_valid(camera):
		camera.global_position = _act_six_saved_camera_position
		camera.zoom = _act_six_saved_camera_zoom
		camera.limit_left = _act_six_saved_camera_limits.x
		camera.limit_top = _act_six_saved_camera_limits.y
		camera.limit_right = _act_six_saved_camera_limits.z
		camera.limit_bottom = _act_six_saved_camera_limits.w
		camera.offset = Vector2.ZERO
		camera.reset_smoothing()
	_act_six_camera_state_saved = false


func _on_act_six_part_two_started() -> void:
	if _act_six_segment_active:
		_act_six_part_one_complete = true
		_act_six_active_part = "part_two"
		_act_six_resume_part_two = false


func _on_act_six_part_two_finished() -> void:
	if not _act_six_segment_active or not is_instance_valid(_street_story):
		return
	# The cliffhanger card is a chapter break, not a city handoff. Keep the
	# same StorySequence and the live third-form Venom state on screen.
	_act_six_part_two_complete = true
	_act_six_active_part = "part_three"
	_act_six_resume_part_two = false
	_act_six_resume_part_three = false
	_street_story.start_act_six_part_three()
	SoundFX.set_music_theme("echo")


func _on_act_six_final_impulse() -> void:
	if not is_instance_valid(player):
		return
	_act_six_world_gameplay_active = false
	var remains_position := Vector2(player.global_position.x + 140.0, player.global_position.y)
	if is_instance_valid(_act_six_world_venom):
		remains_position = _act_six_world_venom.global_position
		_act_six_world_venom.call("destroy_by_resonance")
		_act_six_world_venom = null
	if is_instance_valid(_act_six_environment):
		_act_six_environment.call("mark_symbiote_destroyed", remains_position)
		_act_six_environment.call("set_mode", "aftermath")
	player.global_position = Vector2(remains_position.x - 260.0, 560.0)
	player.velocity = Vector2.ZERO
	player.hp = 1
	player.emit_signal("stats_changed", 1, int(player.get("max_hp")), 0, int(player.get("hype")), int(player.get("max_hype")))
	if player.has_method("set_mask_expression"):
		player.set_mask_expression("fear", 2.8)
	if player.has_method("set_cinematic_injured"):
		player.set_cinematic_injured(true)
	player.set_process(true)
	player.set_physics_process(true)
	player.set_process_input(false)
	if is_instance_valid(_act_six_boss_hud):
		_act_six_boss_hud.visible = false


func _on_act_six_final_finished() -> void:
	if not _act_six_segment_active:
		return
	_clear_act_six_environment()
	if is_instance_valid(_street_story):
		_street_story.queue_free()
		_street_story = null
	_act_six_active_part = ""
	_act_six_return_watchdog = 0.0
	_restore_act_six_enemies()
	_act_six_segment_active = false
	_act_six_campaign_started = false
	_act_six_campaign_complete = true
	_act_six_part_one_complete = true
	_act_six_part_two_complete = true
	_act_six_resume_part_two = false
	_act_six_resume_part_three = false
	_act_six_intro_pending = false
	wave_label.text = "АКТ VI ЗАВЕРШЁН  •  ПОСЛЕДНИЙ ОТКЛИК"
	if is_instance_valid(player):
		player.visible = true
		player.set_process(true)
		player.set_physics_process(true)
		player.set_process_input(true)
		if player.has_method("set_cinematic_injured"):
			player.set_cinematic_injured(false)
	_restore_interactive_city_state()
	_set_free_roam_music()
	_act_seven_intro_pending = true
	_act_seven_intro_timer = 16.0
	if is_instance_valid(_city_events) and _city_events.has_method("set_enabled"):
		_city_events.set_enabled(false)




func _restore_act_six_enemies() -> void:
	for enemy in _act_six_frozen_enemies:
		if is_instance_valid(enemy) and not enemy.is_dead:
			enemy.target_player = player
			enemy.set_process(true)
			enemy.set_physics_process(true)
	_act_six_frozen_enemies.clear()


func _on_act_six_story_finished() -> void:
	if not _act_six_segment_active:
		return
	_clear_act_six_environment()
	if is_instance_valid(_street_story):
		_street_story.queue_free()
		_street_story = null
	_act_six_active_part = ""
	_act_six_return_watchdog = 0.0
	_restore_act_six_enemies()
	_act_six_segment_active = false
	_act_six_part_one_complete = true
	_act_six_campaign_started = false
	wave_label.text = "АКТ VI  •  ЧАСТОТА ЗАФИКСИРОВАНА"
	_restore_interactive_city_state()
	_set_free_roam_music()


func _on_act_six_story_node_lost() -> void:
	if not _act_six_segment_active:
		return
	_clear_act_six_environment()
	_act_six_resume_part_two = _act_six_active_part == "part_two"
	_act_six_resume_part_three = _act_six_active_part == "part_three"
	if is_instance_valid(_street_story):
		_street_story.queue_free()
		_street_story = null
	_act_six_active_part = ""
	_act_six_return_watchdog = 0.0
	_restore_act_six_enemies()
	_act_six_segment_active = false
	_act_six_campaign_started = false
	_act_six_intro_pending = true
	_act_six_intro_timer = 2.0
	_restore_interactive_city_state()
	_set_free_roam_music()


func _restore_act_five_enemies() -> void:
	for enemy in _act_five_frozen_enemies:
		if is_instance_valid(enemy) and not enemy.is_dead:
			enemy.target_player = player
			enemy.set_process(true)
			enemy.set_physics_process(true)
	_act_five_frozen_enemies.clear()


func _on_act_five_choice_recorded(choice: String) -> void:
	if choice in ["help", "chase"]:
		_act_five_choice = choice


func _on_vibro_emitter_collected() -> void:
	_vibro_emitter_collected = true


func _on_act_five_story_finished() -> void:
	if not _act_five_segment_active:
		return
	var completed_part := _act_five_active_part
	if is_instance_valid(_street_story):
		completed_part = "epilogue" if str(_street_story.get("_act_five_part")) == "epilogue" else completed_part
		_street_story.queue_free()
		_street_story = null
	_act_five_active_part = ""
	_act_five_return_watchdog = 0.0
	_restore_act_five_enemies()
	_act_five_segment_active = false
	if completed_part == "epilogue":
		_act_five_campaign_complete = true
		_act_six_intro_pending = true
		_act_six_intro_timer = 2.75
		wave_label.text = "АКТ V  •  ГОРОД СПАСЁН"
	else:
		wave_label.text = "АКТ V  •  ПАТРУЛЬ ПРОДОЛЖАЕТСЯ"
	_restore_interactive_city_state()
	_set_free_roam_music()


func _start_shocker_boss_encounter(debug_preview: bool = false) -> void:
	if _shocker_boss_active or not is_instance_valid(player):
		return
	if is_instance_valid(_street_story):
		_street_story.queue_free()
		_street_story = null
	if not debug_preview:
		_act_five_segment_active = false
		_act_five_active_part = ""
		_act_five_return_watchdog = 0.0
		_restore_act_five_enemies()
	_shocker_boss_active = true

	# Save the live city and build a separate world-space substation beside it.
	_shocker_saved_player_position = player.global_position
	_shocker_arena_origin_x = clampf(player.global_position.x - 720.0, 0.0, 4600.0)
	_shocker_saved_street_art_visible = street_art.visible
	_shocker_saved_pizza_sign_visible = $PizzaSign.visible
	_shocker_saved_taxi_visible = $TaxiPlatform.visible
	_shocker_saved_dumpster_visible = $DumpsterPlatform.visible
	_shocker_saved_taxi_collision_disabled = $TaxiPlatform/TaxiShape.disabled
	_shocker_saved_dumpster_collision_disabled = $DumpsterPlatform/DumpsterShape.disabled
	street_art.visible = false
	$PizzaSign.visible = false
	$TaxiPlatform.visible = false
	$DumpsterPlatform.visible = false
	$TaxiPlatform/TaxiShape.set_deferred("disabled", true)
	$DumpsterPlatform/DumpsterShape.set_deferred("disabled", true)

	_shocker_frozen_props.clear()
	for prop in get_tree().get_nodes_in_group("props"):
		if is_instance_valid(prop) and prop is Node2D:
			var city_prop := prop as Node2D
			_shocker_frozen_props.append(city_prop)
			city_prop.visible = false
			city_prop.set_process(false)

	if is_instance_valid(_city_events) and _city_events.has_method("set_enabled"):
		_city_events.set_enabled(false)
	_shocker_frozen_enemies.clear()
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and not enemy.is_dead:
			_shocker_frozen_enemies.append(enemy)
			enemy.set_process(false)
			enemy.set_physics_process(false)

	player.visible = true
	player.set_process(true)
	player.set_physics_process(true)
	player.set_process_input(true)
	player.velocity = Vector2.ZERO
	player.global_position = Vector2(_shocker_saved_player_position.x, 580.0)
	if player.has_method("set_symbiote_mode"):
		player.set_symbiote_mode(false)

	$HUD/TopLeft.visible = true
	$HUD/TopRight.visible = true
	$HUD/TopCenter.visible = true
	$HUD/ControlsHint.visible = true
	controls_hint.text = "A/D — ДВИЖЕНИЕ  |  SPACE — ПРЫЖОК  |  J — КОМБО  |  K / ПКМ — ПАУТИНА (КЗ ПЕРЧАТОК)  |  C / SHIFT — РЫВОК"

	var arena_left := _shocker_arena_origin_x + 120.0
	var arena_right := _shocker_arena_origin_x + 2280.0
	var direction := 1.0 if player.global_position.x < _shocker_arena_origin_x + 1440.0 else -1.0
	var boss := ShockerBossScene.instantiate() as CharacterBody2D
	boss.global_position = Vector2(
		clampf(player.global_position.x + direction * 520.0, arena_left + 120.0, arena_right - 120.0),
		580.0
	)
	boss.set_arena_bounds(arena_left, arena_right)
	boss.target_player = player
	boss.main_scene = self
	boss.health_changed.connect(_on_shocker_boss_health_changed)
	boss.defeated.connect(_on_shocker_boss_defeated)
	_shocker_boss = boss
	add_child(boss)

	_create_shocker_boss_hud()
	_on_shocker_boss_health_changed(boss.hp, boss.max_hp)
	wave_label.text = "АКТ V  •  ПОДСТАНЦИЯ 9"
	_world_event_timer = 0.0
	if is_instance_valid(_world_event_label):
		_world_event_label.visible = false
	SoundFX.set_music_theme("shocker_battle")

	var intro := ComicPopupScript.new()
	intro.setup(boss.global_position + Vector2(0.0, -246.0), "SUBSTATION 9  •  SHOCKER", Color(1.0, 0.84, 0.34), true, 1.2)
	add_child(intro)

	camera.global_position = Vector2((player.global_position.x + boss.global_position.x) * 0.5, 360.0)
	_shocker_arena_backdrop = EnergyPlantBackdropScene.instantiate() as Node2D
	_shocker_arena_backdrop.position = Vector2(_shocker_arena_origin_x, 0.0)
	add_child(_shocker_arena_backdrop)


func _create_shocker_boss_hud() -> void:
	if is_instance_valid(_shocker_boss_hud):
		_shocker_boss_hud.queue_free()
	_shocker_boss_hud = Control.new()
	_shocker_boss_hud.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_shocker_boss_hud.offset_left = -282.0
	_shocker_boss_hud.offset_top = 72.0
	_shocker_boss_hud.offset_right = 282.0
	_shocker_boss_hud.offset_bottom = 148.0
	_shocker_boss_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(_shocker_boss_hud)
	_shocker_boss_title_label = Label.new()
	_shocker_boss_title_label.position = Vector2(0.0, 0.0)
	_shocker_boss_title_label.size = Vector2(564.0, 22.0)
	_shocker_boss_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_shocker_boss_title_label.add_theme_font_size_override("font_size", 18)
	_shocker_boss_title_label.add_theme_color_override("font_color", Color(0.99, 0.94, 0.86))
	_shocker_boss_title_label.add_theme_color_override("font_outline_color", Color(0.02, 0.01, 0.01))
	_shocker_boss_title_label.add_theme_constant_override("outline_size", 5)
	_shocker_boss_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shocker_boss_hud.add_child(_shocker_boss_title_label)
	var back := ColorRect.new()
	back.position = Vector2(0.0, 27.0)
	back.size = Vector2(564.0, 22.0)
	back.color = Color(0.03, 0.024, 0.016, 0.94)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shocker_boss_hud.add_child(back)
	_shocker_boss_bar_fill = ColorRect.new()
	_shocker_boss_bar_fill.position = Vector2(4.0, 4.0)
	_shocker_boss_bar_fill.size = Vector2(556.0, 14.0)
	_shocker_boss_bar_fill.color = Color(0.95, 0.71, 0.18)
	_shocker_boss_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.add_child(_shocker_boss_bar_fill)
	var boss_hint := Label.new()
	boss_hint.position = Vector2(0.0, 54.0)
	boss_hint.size = Vector2(564.0, 18.0)
	boss_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_hint.text = "ПАУТИНА ЗАМЫКАЕТ ПЕРЧАТКИ  •  УКЛОНЯЙСЯ ОТ КРАСНЫХ МЕТОК  •  ПРЫГАЙ ЧЕРЕЗ ВОЛНУ"
	boss_hint.add_theme_font_size_override("font_size", 11)
	boss_hint.add_theme_color_override("font_color", Color(0.92, 0.84, 0.70))
	boss_hint.add_theme_color_override("font_outline_color", Color(0.01, 0.01, 0.012))
	boss_hint.add_theme_constant_override("outline_size", 3)
	boss_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shocker_boss_hud.add_child(boss_hint)


func _on_shocker_boss_health_changed(current_hp: int, maximum_hp: int) -> void:
	if not is_instance_valid(_shocker_boss_bar_fill):
		return
	var ratio := clampf(float(current_hp) / float(maximum_hp), 0.0, 1.0)
	_shocker_boss_bar_fill.size.x = 556.0 * ratio
	if is_instance_valid(_shocker_boss_title_label):
		_shocker_boss_title_label.text = "SHOCKER  •  %s" % ("ПЕРЕГРУЗКА" if ratio <= 0.5 else "ГЕРМАН ШУЛЬЦ")
		_shocker_boss_bar_fill.color = Color(0.98, 0.32, 0.16) if ratio <= 0.5 else Color(0.95, 0.71, 0.18)


func _on_shocker_boss_defeated(_boss_node: CharacterBody2D) -> void:
	if not _shocker_boss_active:
		return
	_shocker_boss_active = false
	score += 1500
	score_label.text = "ОЧКИ: %d" % score
	if is_instance_valid(_shocker_boss_hud):
		_shocker_boss_hud.queue_free()
	_shocker_boss_hud = null
	_shocker_boss_bar_fill = null
	_shocker_boss_title_label = null
	if is_instance_valid(_shocker_arena_backdrop):
		_shocker_arena_backdrop.visible = false
		_shocker_arena_backdrop.queue_free()
	_shocker_arena_backdrop = null
	street_art.visible = _shocker_saved_street_art_visible
	$PizzaSign.visible = _shocker_saved_pizza_sign_visible
	_shocker_boss = null
	_restore_shocker_frozen_enemies()
	_restore_shocker_frozen_props()
	$TaxiPlatform.visible = _shocker_saved_taxi_visible
	$DumpsterPlatform.visible = _shocker_saved_dumpster_visible
	$TaxiPlatform/TaxiShape.set_deferred("disabled", _shocker_saved_taxi_collision_disabled)
	$DumpsterPlatform/DumpsterShape.set_deferred("disabled", _shocker_saved_dumpster_collision_disabled)
	if is_instance_valid(player):
		player.global_position = _shocker_saved_player_position
		player.heal(16)
		player.velocity = Vector2.ZERO
	var popup := ComicPopupScript.new()
	popup.setup(player.global_position + Vector2(0.0, -170.0), "SHOCKER DEFEATED!  +1500", Color(1.0, 0.86, 0.32), false, 1.1)
	add_child(popup)
	if _debug_boss_preview:
		_debug_boss_preview = false
		_debug_boss_arena_started = false
		_debug_boss_return_watchdog = 0.0
		if is_instance_valid(player) and current_hero_id == "spider_man" and player.has_method("set_symbiote_mode"):
			player.set_symbiote_mode(_debug_boss_saved_symbiote_mode)
		_restore_city_after_debug_preview()
		_restore_city_hud_after_debug_preview()
		_restore_debug_city_state()
		_ensure_playable_city_player()
		return
	SoundFX.set_music_theme("shocker_story")
	GameProgress.add_experience(190)
	_start_act_five_segment("epilogue")


func _start_scorpion_hunt_encounter() -> void:
	if _scorpion_boss_active or not is_instance_valid(player):
		return
	_scorpion_hunt_active = true
	_scorpion_boss_active = true
	_scorpion_arena_origin_x = clampf(player.global_position.x - 620.0, 0.0, 5000.0)
	var boss := ScorpionBossScene.instantiate() as CharacterBody2D
	boss.global_position = Vector2(clampf(player.global_position.x + 520.0, _scorpion_arena_origin_x + 300.0, _scorpion_arena_origin_x + 1860.0), 580.0)
	boss.target_player = player
	boss.main_scene = self
	boss.start_hunt_mode(24.0, 520)
	boss.health_changed.connect(_on_scorpion_boss_health_changed)
	boss.retreated.connect(_on_scorpion_hunt_retreated)
	_scorpion_boss = boss
	add_child(boss)
	_create_scorpion_boss_hud()
	_on_scorpion_boss_health_changed(boss.hp, boss.max_hp)
	wave_label.text = "АКТ VII  •  ОХОТНИК"
	controls_hint.text = "A/D — БЕГ  |  SPACE — ПРЫЖОК  |  J — УДАР  |  K / ПКМ — ПАУТИНА  |  SHIFT — РЫВОК"
	SoundFX.set_music_theme("shocker_battle")
	var ambush := ComicPopupScript.new()
	ambush.setup(boss.global_position + Vector2(0.0, -245.0), "SCORPION HAS FOUND YOU!", Color(0.72, 1.0, 0.62), true, 1.2)
	add_child(ambush)
	camera.global_position = Vector2((player.global_position.x + boss.global_position.x) * 0.5, 360.0)
	camera.reset_smoothing()


func _on_scorpion_hunt_retreated(_boss_node: CharacterBody2D) -> void:
	if not _scorpion_hunt_active:
		return
	_scorpion_hunt_active = false
	_scorpion_boss_active = false
	if is_instance_valid(_scorpion_boss_hud):
		_scorpion_boss_hud.queue_free()
	_scorpion_boss_hud = null
	_scorpion_boss_bar_fill = null
	_scorpion_boss_title_label = null
	_scorpion_boss = null
	wave_label.text = "АКТ VII  •  СКОРПИОН СКРЫЛСЯ"
	var popup := ComicPopupScript.new()
	popup.setup(player.global_position + Vector2(0.0, -170.0), "ОН УШЁЛ. НО ВЕРНЁТСЯ.", Color(1.0, 0.62, 0.32), false, 1.2)
	add_child(popup)
	_set_free_roam_music()
	_start_act_seven_story("countermeasure")




func _start_scorpion_boss_encounter(debug_preview: bool = false) -> void:
	if _scorpion_boss_active or not is_instance_valid(player):
		return
	_scorpion_hunt_active = false
	if not debug_preview:
		# The final encounter is a clean one-on-one. Never freeze and later
		# restore city thugs on the arena floor (especially after an F10 jump).
		_clear_city_enemies_for_scorpion_finale()
	if is_instance_valid(_street_story):
		_street_story.queue_free()
		_street_story = null
	_act_seven_intro_pending = false
	_scorpion_boss_active = true
	_scorpion_saved_player_position = player.global_position
	_scorpion_arena_origin_x = clampf(player.global_position.x - 390.0, 80.0, 4300.0)
	_scorpion_saved_street_art_visible = street_art.visible
	_scorpion_saved_pizza_sign_visible = $PizzaSign.visible
	_scorpion_saved_taxi_visible = $TaxiPlatform.visible
	_scorpion_saved_dumpster_visible = $DumpsterPlatform.visible
	_scorpion_saved_taxi_collision_disabled = $TaxiPlatform/TaxiShape.disabled
	_scorpion_saved_dumpster_collision_disabled = $DumpsterPlatform/DumpsterShape.disabled
	street_art.visible = false
	$PizzaSign.visible = false
	$TaxiPlatform.visible = false
	$DumpsterPlatform.visible = false
	$TaxiPlatform/TaxiShape.set_deferred("disabled", true)
	$DumpsterPlatform/DumpsterShape.set_deferred("disabled", true)

	_scorpion_frozen_props.clear()
	for prop in get_tree().get_nodes_in_group("props"):
		if is_instance_valid(prop) and prop is Node2D:
			var city_prop := prop as Node2D
			_scorpion_frozen_props.append(city_prop)
			city_prop.visible = false
			city_prop.set_process(false)
	_scorpion_frozen_enemies.clear()
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and not enemy.is_dead:
			_scorpion_frozen_enemies.append(enemy)
			enemy.set_process(false)
			enemy.set_physics_process(false)
	if is_instance_valid(_city_events) and _city_events.has_method("set_enabled"):
		_city_events.set_enabled(false)

	player.visible = true
	player.set_process(true)
	player.set_physics_process(true)
	player.set_process_input(true)
	player.velocity = Vector2.ZERO
	player.global_position = Vector2(_scorpion_arena_origin_x + 390.0, 580.0)
	if player.has_method("set_symbiote_mode"):
		player.set_symbiote_mode(false)
	$HUD/TopLeft.visible = true
	$HUD/TopRight.visible = true
	$HUD/TopCenter.visible = true
	$HUD/ControlsHint.visible = true
	controls_hint.text = "A/D — ДВИЖЕНИЕ  |  SPACE — ПРЫЖОК  |  J — КОМБО  |  K / ПКМ — ПАУТИНА  |  C / SHIFT — РЫВОК"
	var arena := ScorpionArenaScene.instantiate() as Node2D
	arena.name = "ScorpionWorldArena"
	arena.global_position = Vector2(_scorpion_arena_origin_x, 0.0)
	_scorpion_arena_backdrop = arena
	add_child(arena)
	var boss := ScorpionBossScene.instantiate() as CharacterBody2D
	boss.global_position = Vector2(_scorpion_arena_origin_x + 1430.0, 580.0)
	boss.target_player = player
	boss.main_scene = self
	boss.health_changed.connect(_on_scorpion_boss_health_changed)
	boss.defeated.connect(_on_scorpion_boss_defeated)
	_scorpion_boss = boss
	add_child(boss)
	_create_scorpion_boss_hud()
	_on_scorpion_boss_health_changed(boss.hp, boss.max_hp)
	wave_label.text = "АКТ VII  •  ПОСЛЕДНЯЯ ОХОТА"
	if is_instance_valid(_world_event_label):
		_world_event_label.visible = false
	if is_instance_valid(_news_headline_label):
		_news_headline_label.visible = false
	SoundFX.set_music_theme("shocker_battle")
	var intro := ComicPopupScript.new()
	intro.setup(boss.global_position + Vector2(0.0, -258.0), "MAC GARGAN  •  SCORPION", Color(0.66, 1.0, 0.58), true, 1.4)
	add_child(intro)
	camera.global_position = Vector2((player.global_position.x + boss.global_position.x) * 0.5, 360.0)
	camera.reset_smoothing()


func _clear_city_enemies_for_scorpion_finale() -> int:
	var removed_enemies := 0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy == player:
			continue
		if enemy is CharacterBody2D:
			(enemy as CharacterBody2D).velocity = Vector2.ZERO
		if enemy is CanvasItem:
			(enemy as CanvasItem).visible = false
		enemy.set_process(false)
		enemy.set_physics_process(false)
		enemy.set_process_input(false)
		var enemy_parent := enemy.get_parent()
		if enemy_parent != null:
			enemy_parent.remove_child(enemy)
		enemy.queue_free()
		removed_enemies += 1

	var removed_projectiles := 0
	for projectile in get_tree().get_nodes_in_group("enemy_projectiles"):
		if not is_instance_valid(projectile):
			continue
		if projectile is CanvasItem:
			(projectile as CanvasItem).visible = false
		projectile.set_process(false)
		projectile.set_physics_process(false)
		var projectile_parent := projectile.get_parent()
		if projectile_parent != null:
			projectile_parent.remove_child(projectile)
		projectile.queue_free()
		removed_projectiles += 1

	_scorpion_frozen_enemies.clear()
	if removed_enemies > 0 or removed_projectiles > 0:
		var clear_popup := ComicPopupScript.new()
		clear_popup.setup(player.global_position + Vector2(0.0, -184.0), "АРЕНА ОЧИЩЕНА  •  УЛИЧНАЯ ОХРАНА УДАЛЕНА", Color(0.62, 1.0, 0.58), false, 1.0)
		add_child(clear_popup)
	return removed_enemies + removed_projectiles


func damage_boss_environment(world_x: float, impact: float = 1.0) -> void:
	if _scorpion_boss_active:
		scorpion_damage_environment(world_x)
		return
	var arena: Node2D = null
	var local_x := world_x
	if _boss_active and is_instance_valid(_boss_arena):
		arena = _boss_arena
		local_x = arena.to_local(Vector2(world_x, arena.global_position.y)).x
	elif _shocker_boss_active and is_instance_valid(_shocker_arena_backdrop):
		arena = _shocker_arena_backdrop
		local_x = arena.to_local(Vector2(world_x, arena.global_position.y)).x
	elif _venom_boss_active and is_instance_valid(_venom_harbor_backdrop):
		arena = _venom_harbor_backdrop
		local_x = arena.to_local(Vector2(world_x, arena.global_position.y)).x
	if not is_instance_valid(arena) or not arena.has_method("damage_near"):
		return
	var damaged_index := int(arena.call("damage_near", local_x, impact))
	if damaged_index < 0:
		return
	add_shake(8.5)
	var debris := ComicPopupScript.new()
	debris.setup(Vector2(world_x, 390.0), "STRUCTURE BREAK!", Color(1.0, 0.68, 0.26), false, 0.72)
	add_child(debris)
	if is_instance_valid(_world_event_label):
		_world_event_label.text = "АРЕНА МЕНЯЕТСЯ  •  ЭЛЕМЕНТЫ ОКРУЖЕНИЯ ПОВРЕЖДЕНЫ"
		_world_event_label.visible = true
		_world_event_timer = 2.5


func scorpion_damage_environment(world_x: float) -> void:
	if not is_instance_valid(_scorpion_arena_backdrop):
		return
	if _scorpion_arena_backdrop.has_method("damage_near"):
		var damaged_index: int = _scorpion_arena_backdrop.damage_near(world_x)
		if damaged_index >= 0:
			add_shake(8.5)
			var debris := ComicPopupScript.new()
			debris.setup(Vector2(world_x, 390.0), "STRUCTURE BREAK!", Color(1.0, 0.68, 0.26), false, 0.72)
			add_child(debris)
			if _scorpion_arena_backdrop.has_method("get_broken_count"):
				var broken_count: int = _scorpion_arena_backdrop.get_broken_count()
				if is_instance_valid(_world_event_label):
					_world_event_label.text = "АРЕНА МЕНЯЕТСЯ  •  ПОВРЕЖДЕНО ОПОР: %d / 3" % broken_count
					_world_event_label.visible = true
					_world_event_timer = 2.5


func _create_scorpion_boss_hud() -> void:
	if is_instance_valid(_scorpion_boss_hud):
		_scorpion_boss_hud.queue_free()
	_scorpion_boss_hud = Control.new()
	_scorpion_boss_hud.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_scorpion_boss_hud.offset_left = -304.0
	_scorpion_boss_hud.offset_top = 72.0
	_scorpion_boss_hud.offset_right = 304.0
	_scorpion_boss_hud.offset_bottom = 150.0
	_scorpion_boss_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(_scorpion_boss_hud)
	_scorpion_boss_title_label = Label.new()
	_scorpion_boss_title_label.position = Vector2(0.0, 0.0)
	_scorpion_boss_title_label.size = Vector2(608.0, 23.0)
	_scorpion_boss_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_scorpion_boss_title_label.add_theme_font_size_override("font_size", 19)
	_scorpion_boss_title_label.add_theme_color_override("font_color", Color(0.88, 1.0, 0.82))
	_scorpion_boss_title_label.add_theme_color_override("font_outline_color", Color(0.01, 0.025, 0.02))
	_scorpion_boss_title_label.add_theme_constant_override("outline_size", 5)
	_scorpion_boss_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scorpion_boss_hud.add_child(_scorpion_boss_title_label)
	var back := ColorRect.new()
	back.position = Vector2(0.0, 29.0)
	back.size = Vector2(608.0, 23.0)
	back.color = Color(0.025, 0.045, 0.035, 0.96)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scorpion_boss_hud.add_child(back)
	_scorpion_boss_bar_fill = ColorRect.new()
	_scorpion_boss_bar_fill.position = Vector2(4.0, 4.0)
	_scorpion_boss_bar_fill.size = Vector2(600.0, 15.0)
	_scorpion_boss_bar_fill.color = Color(0.40, 0.88, 0.46)
	_scorpion_boss_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.add_child(_scorpion_boss_bar_fill)
	var boss_hint := Label.new()
	boss_hint.position = Vector2(0.0, 57.0)
	boss_hint.size = Vector2(608.0, 18.0)
	boss_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_hint.text = "ПАУТИНА ВЫВОДИТ ХВОСТ ИЗ СТРОЯ  •  УКЛОНЯЙСЯ ОТ КРАСНЫХ ТЕЛЕГРАФОВ"
	boss_hint.add_theme_font_size_override("font_size", 11)
	boss_hint.add_theme_color_override("font_color", Color(0.83, 0.91, 0.78))
	boss_hint.add_theme_color_override("font_outline_color", Color(0.01, 0.02, 0.01))
	boss_hint.add_theme_constant_override("outline_size", 3)
	boss_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scorpion_boss_hud.add_child(boss_hint)


func _on_scorpion_boss_health_changed(current_hp: int, maximum_hp: int) -> void:
	if not is_instance_valid(_scorpion_boss_bar_fill):
		return
	var ratio := clampf(float(current_hp) / float(maximum_hp), 0.0, 1.0)
	_scorpion_boss_bar_fill.size.x = 600.0 * ratio
	if is_instance_valid(_scorpion_boss_title_label):
		var phase_label := "ФАЗА I" if ratio > 0.67 else ("ФАЗА II" if ratio > 0.34 else "ФАЗА III")
		_scorpion_boss_title_label.text = "SCORPION  •  MAC GARGAN  •  %s" % phase_label
		_scorpion_boss_bar_fill.color = Color(0.43, 0.92, 0.48) if ratio > 0.34 else Color(1.0, 0.34, 0.18)


func _on_scorpion_boss_defeated(_boss_node: CharacterBody2D) -> void:
	if not _scorpion_boss_active:
		return
	_scorpion_boss_active = false
	_act_seven_final_boss_pending = false
	_act_seven_final_boss_launched = true
	_act_seven_final_boss_watchdog = 0.0
	score += 2500
	score_label.text = "ОЧКИ: %d" % score
	if is_instance_valid(_scorpion_boss_hud):
		_scorpion_boss_hud.queue_free()
	_scorpion_boss_hud = null
	_scorpion_boss_bar_fill = null
	_scorpion_boss_title_label = null
	if is_instance_valid(_scorpion_arena_backdrop):
		_scorpion_arena_backdrop.queue_free()
	_scorpion_arena_backdrop = null
	street_art.visible = _scorpion_saved_street_art_visible
	$PizzaSign.visible = _scorpion_saved_pizza_sign_visible
	$TaxiPlatform.visible = _scorpion_saved_taxi_visible
	$DumpsterPlatform.visible = _scorpion_saved_dumpster_visible
	$TaxiPlatform/TaxiShape.set_deferred("disabled", _scorpion_saved_taxi_collision_disabled)
	$DumpsterPlatform/DumpsterShape.set_deferred("disabled", _scorpion_saved_dumpster_collision_disabled)
	_restore_scorpion_frozen_enemies()
	_restore_scorpion_frozen_props()
	if is_instance_valid(player):
		player.global_position = _scorpion_saved_player_position
		player.velocity = Vector2.ZERO
		player.heal(24)
		player.visible = true
		player.set_process(true)
		player.set_physics_process(true)
		player.set_process_input(true)
	_scorpion_boss = null
	var popup := ComicPopupScript.new()
	popup.setup(player.global_position + Vector2(0.0, -188.0), "SCORPION DEFEATED  •  +2500", Color(0.65, 1.0, 0.58), false, 1.4)
	add_child(popup)
	SoundFX.set_music_theme("shocker_story")
	GameProgress.add_experience(300)
	_start_act_seven_story("epilogue")


func _restore_scorpion_frozen_enemies() -> void:
	for enemy in _scorpion_frozen_enemies:
		if is_instance_valid(enemy) and not enemy.is_dead:
			enemy.target_player = player
			enemy.set_process(true)
			enemy.set_physics_process(true)
	_scorpion_frozen_enemies.clear()


func _restore_scorpion_frozen_props() -> void:
	for prop in _scorpion_frozen_props:
		if is_instance_valid(prop) and not prop.is_queued_for_deletion():
			prop.visible = true
			prop.set_process(true)
	_scorpion_frozen_props.clear()



func _act_seven_bystanders_rescue_credit() -> void:
	if not is_instance_valid(_act_seven_bystander):
		return
	_act_seven_civilians_rescued += 1
	city_reputation = mini(100, city_reputation + 2)
	if _act_seven_bystander.has_method("mark_rescued"):
		_act_seven_bystander.call("mark_rescued")
	var rescue_popup := ComicPopupScript.new()
	rescue_popup.setup(_act_seven_bystander.global_position + Vector2(0.0, -164.0), "CIVILIAN SAFE  •  TRUST +2", Color(0.46, 1.0, 0.72), false, 1.0)
	add_child(rescue_popup)




func _start_act_seven_security_encounter(zone_index: int) -> void:
	if not _act_seven_campaign_active or zone_index < 0 or zone_index >= _act_seven_zone_positions.size() or not is_instance_valid(player):
		return
	_act_seven_zone_triggered[zone_index] = true
	_active_gang_zone = zone_index
	_gang_encounter_active = true
	_set_street_combat_music()
	var roles: Array[String] = []
	if _act_seven_stage == 1:
		if zone_index == 0:
			roles.append("basic")
			roles.append("basic")
			roles.append("ranged")
		else:
			roles.append("basic")
			roles.append("armored")
			roles.append("ranged")
			roles.append("basic")
	else:
		if zone_index == 0:
			roles.append("armored")
			roles.append("heavy")
			roles.append("ranged")
		else:
			roles.append("heavy")
			roles.append("armored")
			roles.append("basic")
			roles.append("ranged")
	_alive_enemies = roles.size()
	var center_x: float = _act_seven_zone_positions[zone_index]
	var protected_civilian: Node2D = null
	if _act_seven_stage == 1:
		protected_civilian = StreetCivilianScene.instantiate() as Node2D
		protected_civilian.name = "FiskAttackBystander_%d" % zone_index
		protected_civilian.global_position = Vector2(center_x + (210.0 if zone_index % 2 == 0 else -210.0), 580.0)
		_act_seven_bystander = protected_civilian
		add_child(protected_civilian)
	wave_label.text = "АКТ VII  •  ЧАСТНАЯ ОХРАНА ФИСКА"
	if is_instance_valid(protected_civilian) and is_instance_valid(_world_event_label):
		_world_event_label.text = "ЗАЩИТИ ПРОХОЖЕГО  •  НЕ ДАЙ ОХРАНЕ ФИСКА ДО НЕГО ДОБРАТЬСЯ"
		_world_event_label.visible = true
		_world_event_timer = 8.0
	for index in range(roles.size()):
		var guard := FiskSecurityGuardScene.instantiate() as CharacterBody2D
		var civilian_target: Node2D = protected_civilian if index == 0 else null
		guard.configure(roles[index], player, civilian_target)
		guard.global_position = Vector2(clampf(center_x + (float(index) - float(roles.size() - 1) * 0.5) * 118.0, 120.0, 6900.0), 580.0)
		guard.defeated.connect(_on_enemy_defeated)
		add_child(guard)
	var alert := ComicPopupScript.new()
	alert.setup(player.global_position + Vector2(0.0, -160.0), "FISK PRIVATE SECURITY", Color(1.0, 0.72, 0.32), true, 1.05)
	add_child(alert)


func _update_act_seven_security_route_hint() -> void:
	if not is_instance_valid(player) or not is_instance_valid(_world_event_label):
		return
	var next_zone := -1
	var closest_distance := 999999.0
	for index in range(_act_seven_zone_positions.size()):
		if _act_seven_zone_triggered[index]:
			continue
		var distance := absf(player.global_position.x - _act_seven_zone_positions[index])
		if distance < closest_distance:
			closest_distance = distance
			next_zone = index
	if next_zone < 0:
		_world_event_label.text = "ЖАЛО  •  КОНТРАКТЫ ФИСКА: %d / 2  •  ИЩИ СЛЕДУЮЩИЙ РАЙОН" % _act_seven_encounters_cleared
	else:
		var direction := "ВПРАВО" if _act_seven_zone_positions[next_zone] > player.global_position.x else "ВЛЕВО"
		_world_event_label.text = "ЖАЛО  •  КОНТРАКТЫ ФИСКА: %d / 2  •  РАЙОН %d — %s" % [_act_seven_encounters_cleared, next_zone + 1, direction]
	_world_event_label.visible = true
	_world_event_timer = maxf(_world_event_timer, 0.6)


func _start_act_seven_story(part: String) -> void:
	if _act_seven_story_active or not is_instance_valid(player):
		return
	if part in ["opening", "boss_gate"]:
		# Act VII owns the narrative from its opening through the final boss.
		_pending_city_story_part = ""
		_pending_city_story_timer = 0.0
	if part == "opening":
		_act_seven_final_boss_pending = false
		_act_seven_final_boss_launched = false
		_act_seven_final_boss_watchdog = 0.0
	elif part == "boss_gate":
		_act_seven_stage = 4
		_act_seven_final_boss_pending = true
		_act_seven_final_boss_launched = false
		_act_seven_final_boss_watchdog = 0.0
	elif part == "epilogue":
		_act_seven_final_boss_pending = false
		_act_seven_final_boss_watchdog = 0.0
	if current_hero_id != "spider_man":
		var hp_ratio := float(player.hp) / float(maxi(1, player.max_hp))
		var carry_focus := int(player.get("focus"))
		var carry_focus_boost := float(player.get("focus_boost_timer"))
		_spawn_hero("spider_man", player.global_position, hp_ratio, int(player.hype), carry_focus, carry_focus_boost)
	_act_seven_intro_pending = false
	_act_seven_story_active = true
	_act_seven_active_story_part = part
	_act_seven_story_return_watchdog = 0.0
	if is_instance_valid(_city_events) and _city_events.has_method("set_enabled"):
		_city_events.set_enabled(false)
	_act_seven_story_frozen_enemies.clear()
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and not enemy.is_dead:
			_act_seven_story_frozen_enemies.append(enemy)
			enemy.set_process(false)
			enemy.set_physics_process(false)
	player.visible = false
	player.set_process(false)
	player.set_physics_process(false)
	player.set_process_input(false)
	$HUD/TopLeft.visible = false
	$HUD/TopRight.visible = false
	$HUD/TopCenter.visible = false
	$HUD/ControlsHint.visible = false
	if is_instance_valid(_world_event_label):
		_world_event_label.visible = false
	if is_instance_valid(_news_headline_label):
		_news_headline_label.visible = false
	if is_instance_valid(_street_story):
		_street_story.queue_free()
	_street_story = StorySequenceScene.instantiate() as Control
	_street_story.name = "ActSeven_%s" % part
	_street_story.act_seven_story_finished.connect(_on_act_seven_story_finished)
	_street_story.act_seven_boss_requested.connect(_on_act_seven_boss_requested)
	if part == "boss_gate":
		# Independent fallback: a completed final card hides its StorySequence
		# before emitting the dedicated signal. This survives a lost connection.
		_street_story.visibility_changed.connect(_on_act_seven_boss_gate_visibility_changed)
	hud_layer.add_child(_street_story)
	_street_story.start_act_seven_story(part)
	SoundFX.set_music_theme("kingpin")


func _restore_act_seven_story_enemies() -> void:
	for enemy in _act_seven_story_frozen_enemies:
		if is_instance_valid(enemy) and not enemy.is_queued_for_deletion() and not enemy.is_dead:
			enemy.target_player = player
			enemy.set_process(true)
			enemy.set_physics_process(true)
	_act_seven_story_frozen_enemies.clear()


func _on_act_seven_boss_gate_visibility_changed() -> void:
	if not _act_seven_final_boss_pending or _act_seven_final_boss_launched:
		return
	if not is_instance_valid(_street_story) or _street_story.visible:
		return
	# F10 may temporarily hide a live story; only a terminal card completion
	# can consume the pending boss gate.
	if not bool(_street_story.get("_act_seven_finished_emitted")):
		return
	_finish_act_seven_boss_gate_handoff("visibility_changed")


func _on_act_seven_story_finished() -> void:
	# Any completion delivered while the reserved Act VII boss gate is at
	# stage four must advance to Scorpion, even if a stale part label slipped.
	if _act_seven_stage == 4 and _act_seven_campaign_active and not _act_seven_final_boss_launched:
		_finish_act_seven_boss_gate_handoff("story_finished_signal")
		return
	if not _act_seven_story_active:
		return
	var completed_part := _act_seven_active_story_part
	if completed_part == "boss_gate":
		_finish_act_seven_boss_gate_handoff("story_finished_signal")
		return
	_act_seven_story_active = false
	_act_seven_active_story_part = ""
	_act_seven_story_return_watchdog = 0.0
	if is_instance_valid(_street_story):
		_street_story.queue_free()
		_street_story = null
	_restore_act_seven_story_enemies()
	if is_instance_valid(player):
		player.visible = true
		player.set_process(true)
		player.set_physics_process(true)
		player.set_process_input(true)
		player.velocity = Vector2.ZERO
		player.set_symbiote_mode(false)
	$HUD/TopLeft.visible = true
	$HUD/TopRight.visible = true
	$HUD/TopCenter.visible = true
	$HUD/ControlsHint.visible = true
	if is_instance_valid(_city_events):
		_city_events.player = player
		_city_events.set_enabled(false)
	match completed_part:
		"opening":
			_act_seven_campaign_active = true
			_act_seven_campaign_complete = false
			_act_seven_final_boss_pending = false
			_act_seven_final_boss_launched = false
			_act_seven_final_boss_watchdog = 0.0
			_act_seven_stage = 1
			_act_seven_encounters_cleared = 0
			_act_seven_civilians_rescued = 0
			_act_seven_civilians_lost = 0
			_act_seven_bystander = null
			_act_seven_zone_triggered = [false, false, false]
			wave_label.text = "АКТ VII  •  ГОРОД ПОД КОНТРОЛЕМ"
			controls_hint.text = "A/D — БЕГ  |  SPACE — ПРЫЖОК  |  J — УДАР  |  K / ПКМ — ПАУТИНА  |  SHIFT — РЫВОК"
		"investigation":
			_start_act_seven_infiltration()
			return
		"countermeasure":
			_act_seven_stage = 3
			_act_seven_encounters_cleared = 0
			_act_seven_zone_triggered = [false, false, false]
			wave_label.text = "АКТ VII  •  ЖАЛО"
			controls_hint.text = "A/D — БЕГ  |  SPACE — ПРЫЖОК  |  J — УДАР  |  K / ПКМ — ПАУТИНА  |  SHIFT — РЫВОК"
		"boss_gate":
			# Both the dedicated signal and the generic story fallback converge
			# on one guarded launch path below.
			_launch_act_seven_final_scorpion()
			return
		"epilogue":
			_act_seven_final_boss_pending = false
			_act_seven_campaign_active = false
			_act_seven_campaign_complete = true
			_act_seven_stage = 5
			_act_seven_intro_pending = false
			city_reputation = mini(100, city_reputation + 12)
			wave_label.text = "АКТ VII ЗАВЕРШЁН  •  ГОРОД ПОМНИТ"
			controls_hint.text = "A/D — БЕГ  |  SPACE — ПРЫЖОК  |  J — УДАР  |  K / ПКМ — ПАУТИНА  |  SHIFT — РЫВОК"
			if is_instance_valid(_world_event_label):
				_world_event_label.text = "АКТ VII ЗАВЕРШЁН  •  ДОКАЗАТЕЛЬСТВА ПЕРЕДАНЫ ПОЛИЦИИ"
				_world_event_label.visible = true
				_world_event_timer = 7.0
			if is_instance_valid(_city_events):
				_city_events.set_enabled(true)
		_:
			wave_label.text = "АКТ VII  •  ПАТРУЛЬ ПРОДОЛЖАЕТСЯ"
	if _act_seven_campaign_active or _act_seven_final_boss_pending:
		SoundFX.set_music_theme("kingpin")
	else:
		_set_free_roam_music()
	if completed_part == "epilogue":
		GameProgress.add_experience(260)
		_autosave_checkpoint()


func _on_act_seven_boss_requested() -> void:
	_finish_act_seven_boss_gate_handoff("boss_requested_signal")


func _finish_act_seven_boss_gate_handoff(reason: String) -> void:
	# This handoff is intentionally independent from the story-active flag.
	# The dedicated signal, generic completion signal and watchdog can race or
	# arrive after the StorySequence has already hidden itself.
	if _act_seven_final_boss_launched:
		return
	if _scorpion_boss_active and not _scorpion_hunt_active and is_instance_valid(_scorpion_boss) and is_instance_valid(_scorpion_arena_backdrop):
		_act_seven_final_boss_pending = false
		_act_seven_final_boss_launched = true
		return
	if not _act_seven_final_boss_pending and not (_act_seven_campaign_active and _act_seven_stage == 4):
		push_warning("ACT VII FINAL HUNT: ignored an out-of-order handoff (%s)." % reason)
		return

	_act_seven_final_boss_pending = true
	_act_seven_story_active = false
	_act_seven_active_story_part = ""
	_act_seven_story_return_watchdog = 0.0
	_act_seven_final_boss_watchdog = 0.0
	if is_instance_valid(_street_story):
		_street_story.visible = false
		_street_story.set_process(false)
		_street_story.set_process_input(false)
		_street_story.queue_free()
		_street_story = null

	_ensure_city_player()
	_restore_act_seven_story_enemies()
	if not is_instance_valid(player):
		push_error("ACT VII FINAL HUNT: player recovery failed; keeping the boss handoff pending for retry.")
		_act_seven_final_boss_watchdog = 0.45
		return
	player.visible = true
	player.set_process(true)
	player.set_physics_process(true)
	player.set_process_input(true)
	player.velocity = Vector2.ZERO
	if player.has_method("set_symbiote_mode"):
		player.set_symbiote_mode(false)
	$HUD/TopLeft.visible = true
	$HUD/TopRight.visible = true
	$HUD/TopCenter.visible = true
	$HUD/ControlsHint.visible = true
	hud_layer.visible = true
	if is_instance_valid(_city_events):
		_city_events.player = player
		_city_events.set_enabled(false)
	_launch_act_seven_final_scorpion(reason)


func _launch_act_seven_final_scorpion(reason: String = "campaign") -> void:
	# Never tear down a live final boss because a duplicate signal/watchdog fired.
	if _act_seven_final_boss_launched:
		return
	if _scorpion_boss_active and not _scorpion_hunt_active and is_instance_valid(_scorpion_boss) and is_instance_valid(_scorpion_arena_backdrop):
		_act_seven_final_boss_pending = false
		_act_seven_final_boss_launched = true
		return

	_act_seven_stage = 4
	_act_seven_final_boss_pending = true
	_pending_city_story_part = ""
	_pending_city_story_timer = 0.0
	_scorpion_hunt_active = false
	if is_instance_valid(_scorpion_boss):
		_scorpion_boss.queue_free()
	_scorpion_boss = null
	if is_instance_valid(_scorpion_arena_backdrop):
		_scorpion_arena_backdrop.queue_free()
	_scorpion_arena_backdrop = null
	if is_instance_valid(_scorpion_boss_hud):
		_scorpion_boss_hud.queue_free()
	_scorpion_boss_hud = null
	_scorpion_boss_bar_fill = null
	_scorpion_boss_title_label = null

	# Undo any half-finished/preview Scorpion arena state before saving the
	# clean city state for this final encounter.
	_restore_scorpion_frozen_enemies()
	_restore_scorpion_frozen_props()
	street_art.visible = _scorpion_saved_street_art_visible
	$PizzaSign.visible = _scorpion_saved_pizza_sign_visible
	$TaxiPlatform.visible = _scorpion_saved_taxi_visible
	$DumpsterPlatform.visible = _scorpion_saved_dumpster_visible
	$TaxiPlatform/TaxiShape.set_deferred("disabled", _scorpion_saved_taxi_collision_disabled)
	$DumpsterPlatform/DumpsterShape.set_deferred("disabled", _scorpion_saved_dumpster_collision_disabled)
	_scorpion_boss_active = false

	_ensure_city_player()
	if not is_instance_valid(player):
		push_error("ACT VII FINAL HUNT: player recovery failed; Scorpion arena was not launched.")
		_act_seven_final_boss_watchdog = 0.45
		return
	if is_instance_valid(_city_events):
		_city_events.player = player
		_city_events.set_enabled(false)
	_start_scorpion_boss_encounter(false)
	if _scorpion_boss_active and is_instance_valid(_scorpion_boss) and is_instance_valid(_scorpion_arena_backdrop):
		_act_seven_final_boss_pending = false
		_act_seven_final_boss_launched = true
		_act_seven_final_boss_watchdog = 0.0
		print("ACT VII FINAL HUNT: world-space Scorpion boss launched via %s." % reason)
	else:
		push_error("ACT VII FINAL HUNT: boss or world arena failed to spawn; the handoff will retry.")
		_act_seven_final_boss_watchdog = 0.45


func _start_act_seven_infiltration() -> void:
	if _act_seven_infiltration_active or not is_instance_valid(player):
		return
	_act_seven_infiltration_active = true
	_act_seven_evidence_collected = 0
	_act_seven_alarm = 0.0
	_act_seven_alarm_triggered = false
	_act_seven_saved_player_position = player.global_position
	_act_seven_infiltration_origin_x = clampf(player.global_position.x - 100.0, 0.0, 4200.0)
	_act_seven_saved_street_art_visible = street_art.visible
	_act_seven_saved_pizza_sign_visible = $PizzaSign.visible
	_act_seven_saved_taxi_visible = $TaxiPlatform.visible
	_act_seven_saved_dumpster_visible = $DumpsterPlatform.visible
	_act_seven_saved_taxi_collision_disabled = $TaxiPlatform/TaxiShape.disabled
	_act_seven_saved_dumpster_collision_disabled = $DumpsterPlatform/DumpsterShape.disabled
	street_art.visible = false
	$PizzaSign.visible = false
	$TaxiPlatform.visible = false
	$DumpsterPlatform.visible = false
	$TaxiPlatform/TaxiShape.set_deferred("disabled", true)
	$DumpsterPlatform/DumpsterShape.set_deferred("disabled", true)
	_act_seven_frozen_props.clear()
	for prop in get_tree().get_nodes_in_group("props"):
		if is_instance_valid(prop) and prop is Node2D:
			var city_prop := prop as Node2D
			_act_seven_frozen_props.append(city_prop)
			city_prop.visible = false
			city_prop.set_process(false)
	_act_seven_frozen_enemies.clear()
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and not enemy.is_dead:
			_act_seven_frozen_enemies.append(enemy)
			enemy.set_process(false)
			enemy.set_physics_process(false)
	if is_instance_valid(_city_events) and _city_events.has_method("set_enabled"):
		_city_events.set_enabled(false)
	player.visible = true
	player.set_process(true)
	player.set_physics_process(true)
	player.set_process_input(true)
	player.velocity = Vector2.ZERO
	player.global_position = Vector2(_act_seven_infiltration_origin_x + 120.0, 580.0)
	_act_seven_facility = FiskFacilityScene.instantiate() as Node2D
	_act_seven_facility.name = "FiskSecurityArchive"
	_act_seven_facility.global_position = Vector2(_act_seven_infiltration_origin_x, 0.0)
	add_child(_act_seven_facility)
	$HUD/TopLeft.visible = true
	$HUD/TopRight.visible = true
	$HUD/TopCenter.visible = true
	$HUD/ControlsHint.visible = true
	controls_hint.text = "A/D — БЕГ  |  SPACE — ПРЫЖОК  |  K / ПКМ — ПАУТИНА ПО КАМЕРАМ  |  G — ЗАБРАТЬ ДОКУМЕНТЫ"
	wave_label.text = "АКТ VII  •  ОБЪЕКТ ФИСКА  •  ДОКАЗАТЕЛЬСТВА 0/3"
	camera.global_position = Vector2(_act_seven_infiltration_origin_x + 640.0, 360.0)
	camera.reset_smoothing()
	if is_instance_valid(_world_event_label):
		_world_event_label.text = "ОБЫСКАЙ АРХИВ. ПАУТИНА ВРЕМЕННО ОТКЛЮЧАЕТ КАМЕРЫ."
		_world_event_label.visible = true
		_world_event_timer = 8.0


func _process_act_seven_infiltration(delta: float) -> void:
	if not is_instance_valid(player) or not is_instance_valid(_act_seven_facility):
		return
	var cameras := get_tree().get_nodes_in_group("fisk_cameras")
	var detected := false
	for camera_node in cameras:
		if is_instance_valid(camera_node) and camera_node.has_method("is_player_detected") and camera_node.call("is_player_detected", player):
			detected = true
			break
	if detected:
		_act_seven_alarm = minf(2.4, _act_seven_alarm + delta)
	else:
		_act_seven_alarm = maxf(0.0, _act_seven_alarm - delta * 0.65)
	if is_instance_valid(_world_event_label):
		if _act_seven_alarm > 0.15:
			_world_event_label.text = "ВНИМАНИЕ: КАМЕРА ВЕДЁТ ПОИСК  •  %d%s" % [int(_act_seven_alarm / 2.4 * 100.0), "%"]
			_world_event_label.visible = true
			_world_event_timer = 0.35
		elif _act_seven_evidence_collected < 3:
			_world_event_label.text = "АРХИВ ФИСКА  •  НАЙДЕНО ДОКАЗАТЕЛЬСТВ: %d / 3  •  G — ВЗЯТЬ" % _act_seven_evidence_collected
			_world_event_label.visible = true
			_world_event_timer = 0.35

	if _act_seven_alarm >= 2.25 and not _act_seven_alarm_triggered:
		_act_seven_alarm_triggered = true
		for index in range(2):
			var guard := FiskSecurityGuardScene.instantiate() as CharacterBody2D
			guard.configure("basic" if index == 0 else "ranged", player)
			guard.global_position = Vector2(_act_seven_infiltration_origin_x + 2040.0 + float(index) * 120.0, 580.0)
			add_child(guard)
			_act_seven_infiltration_guards.append(guard)
		if is_instance_valid(_world_event_label):
			_world_event_label.text = "ТРЕВОГА! ОХРАНА ПРИБЫЛА — ПРОДОЛЖАЙ ПОИСК."
			_world_event_label.visible = true
			_world_event_timer = 3.0

	if Input.is_action_just_pressed("investigate"):
		for marker in get_tree().get_nodes_in_group("fisk_evidence"):
			if is_instance_valid(marker) and marker.has_method("is_near") and marker.call("is_near", player):
				if bool(marker.call("collect")):
					_act_seven_evidence_collected += 1
					var pickup := ComicPopupScript.new()
					pickup.setup(marker.global_position + Vector2(0.0, -52.0), "EVIDENCE %d / 3" % _act_seven_evidence_collected, Color(0.61, 1.0, 0.81), false, 0.9)
					add_child(pickup)
					break
	if _act_seven_evidence_collected >= 3:
		_end_act_seven_infiltration()


func _end_act_seven_infiltration() -> void:
	if not _act_seven_infiltration_active:
		return
	_act_seven_infiltration_active = false
	if is_instance_valid(_act_seven_facility):
		_act_seven_facility.queue_free()
	_act_seven_facility = null
	for guard in _act_seven_infiltration_guards:
		if is_instance_valid(guard):
			guard.queue_free()
	_act_seven_infiltration_guards.clear()
	for enemy in _act_seven_frozen_enemies:
		if is_instance_valid(enemy) and not enemy.is_dead:
			enemy.target_player = player
			enemy.set_process(true)
			enemy.set_physics_process(true)
	_act_seven_frozen_enemies.clear()
	for prop in _act_seven_frozen_props:
		if is_instance_valid(prop) and not prop.is_queued_for_deletion():
			prop.visible = true
			prop.set_process(true)
	_act_seven_frozen_props.clear()
	street_art.visible = _act_seven_saved_street_art_visible
	$PizzaSign.visible = _act_seven_saved_pizza_sign_visible
	$TaxiPlatform.visible = _act_seven_saved_taxi_visible
	$DumpsterPlatform.visible = _act_seven_saved_dumpster_visible
	$TaxiPlatform/TaxiShape.set_deferred("disabled", _act_seven_saved_taxi_collision_disabled)
	$DumpsterPlatform/DumpsterShape.set_deferred("disabled", _act_seven_saved_dumpster_collision_disabled)
	if is_instance_valid(player):
		player.global_position = _act_seven_saved_player_position
		player.velocity = Vector2.ZERO
		player.heal(12)
	$HUD/TopLeft.visible = true
	$HUD/TopRight.visible = true
	$HUD/TopCenter.visible = true
	$HUD/ControlsHint.visible = true
	wave_label.text = "АКТ VII  •  ДОКАЗАТЕЛЬСТВА ПОЛУЧЕНЫ"
	if is_instance_valid(_world_event_label):
		_world_event_label.visible = false
	camera.global_position = player.global_position + Vector2(0.0, -110.0)
	camera.reset_smoothing()
	_act_seven_alarm = 0.0
	_act_seven_stage = 2
	_start_scorpion_hunt_encounter()



func _restore_shocker_frozen_enemies() -> void:
	for enemy in _shocker_frozen_enemies:
		if is_instance_valid(enemy) and not enemy.is_dead:
			enemy.target_player = player
			enemy.set_process(true)
			enemy.set_physics_process(true)
	_shocker_frozen_enemies.clear()


func _restore_shocker_frozen_props() -> void:
	for prop in _shocker_frozen_props:
		if is_instance_valid(prop) and not prop.is_queued_for_deletion():
			prop.visible = true
			prop.set_process(true)
	_shocker_frozen_props.clear()


func _return_debug_shocker_to_city() -> bool:
	# Abort the F10 Shocker sandbox without touching Act V campaign flags.
	if not _shocker_boss_active and not is_instance_valid(_shocker_boss) and not is_instance_valid(_shocker_arena_backdrop):
		return false
	_shocker_boss_active = false
	if is_instance_valid(_shocker_boss):
		_shocker_boss.set_process(false)
		_shocker_boss.set_physics_process(false)
		var boss_parent := _shocker_boss.get_parent()
		if boss_parent != null:
			boss_parent.remove_child(_shocker_boss)
		_shocker_boss.queue_free()
	_shocker_boss = null
	if is_instance_valid(_shocker_boss_hud):
		_shocker_boss_hud.visible = false
		_shocker_boss_hud.queue_free()
	_shocker_boss_hud = null
	_shocker_boss_bar_fill = null
	_shocker_boss_title_label = null
	if is_instance_valid(_shocker_arena_backdrop):
		_shocker_arena_backdrop.visible = false
		var backdrop_parent := _shocker_arena_backdrop.get_parent()
		if backdrop_parent != null:
			backdrop_parent.remove_child(_shocker_arena_backdrop)
		_shocker_arena_backdrop.queue_free()
	_shocker_arena_backdrop = null
	_restore_shocker_frozen_enemies()
	_restore_shocker_frozen_props()
	if _debug_boss_arena_started:
		street_art.visible = _shocker_saved_street_art_visible
		$PizzaSign.visible = _shocker_saved_pizza_sign_visible
		$TaxiPlatform.visible = _shocker_saved_taxi_visible
		$DumpsterPlatform.visible = _shocker_saved_dumpster_visible
		$TaxiPlatform/TaxiShape.set_deferred("disabled", _shocker_saved_taxi_collision_disabled)
		$DumpsterPlatform/DumpsterShape.set_deferred("disabled", _shocker_saved_dumpster_collision_disabled)
		if is_instance_valid(player):
			player.global_position = _shocker_saved_player_position
			player.velocity = Vector2.ZERO
			if current_hero_id == "spider_man" and player.has_method("set_symbiote_mode"):
				player.set_symbiote_mode(_debug_boss_saved_symbiote_mode)
	return true


func _start_act_two_segment(part: String) -> void:
	if _act_two_segment_active or not is_instance_valid(player):
		return
	_act_two_segment_active = true
	_act_two_part = part
	_act_two_return_watchdog = 0.0
	if is_instance_valid(_city_events) and _city_events.has_method("set_enabled"):
		_city_events.set_enabled(false)
	_act_two_frozen_enemies.clear()
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and not enemy.is_dead:
			_act_two_frozen_enemies.append(enemy)
			enemy.set_process(false)
			enemy.set_physics_process(false)
	player.visible = false
	player.set_process(false)
	player.set_physics_process(false)
	player.set_process_input(false)
	$HUD/TopLeft.visible = false
	$HUD/TopRight.visible = false
	$HUD/TopCenter.visible = false
	$HUD/ControlsHint.visible = false
	if is_instance_valid(_world_event_label):
		_world_event_label.visible = false
	if is_instance_valid(_news_headline_label):
		_news_headline_label.visible = false
	_street_story = StorySequenceScene.instantiate() as Control
	_street_story.name = "ActTwoStory_%s" % part
	_street_story.act_two_story_finished.connect(_on_act_two_segment_finished)
	hud_layer.add_child(_street_story)
	_street_story.start_act_two_story(part)


func _on_act_two_segment_finished() -> void:
	if not _act_two_segment_active:
		return
	var completed_part := _act_two_part
	_act_two_return_watchdog = 0.0
	if is_instance_valid(_street_story):
		_street_story.visible = false
		_street_story.set_process(false)
		_street_story.set_process_input(false)
		_street_story.queue_free()
	_street_story = null
	for enemy in _act_two_frozen_enemies:
		if is_instance_valid(enemy) and not enemy.is_dead:
			enemy.target_player = player
			enemy.set_process(true)
			enemy.set_physics_process(true)
	_act_two_frozen_enemies.clear()
	if is_instance_valid(player) and player.has_method("set_symbiote_mode"):
		player.set_symbiote_mode(_act_two_part != "church")
	_act_two_segment_active = false
	match _act_two_part:
		"home":
			_act_two_progress = 1
		"eddie":
			_act_two_progress = 2
		"harry":
			_act_two_progress = 3
		"church":
			_act_two_progress = 4
	_act_two_part = ""
	wave_label.text = "NEW YORK  •  СВОБОДНЫЙ ГОРОД"
	_restore_interactive_city_state()
	_show_act_two_city_followup(completed_part)


func _finish_gang_encounter() -> void:
	var cleared_bandit_zone := _active_gang_zone
	if not _act_seven_campaign_active and cleared_bandit_zone >= 0:
		if _bandit_rewarded_zones.size() <= cleared_bandit_zone:
			_bandit_rewarded_zones.resize(cleared_bandit_zone + 1)
		if not _bandit_rewarded_zones[cleared_bandit_zone]:
			_bandit_rewarded_zones[cleared_bandit_zone] = true
			GameProgress.add_bandit_tokens(1)
			var token_popup := ComicPopupScript.new()
			token_popup.setup(player.global_position + Vector2(0.0, -172.0), "BANDIT TOKEN  +1", Color(1.0, 0.78, 0.26), false, 1.0)
			add_child(token_popup)
	_gang_encounter_active = false
	_active_gang_zone = -1
	if _act_seven_campaign_active:
		if is_instance_valid(_act_seven_bystander):
			if _act_seven_bystander.has_method("is_safe") and bool(_act_seven_bystander.call("is_safe")):
				_act_seven_bystanders_rescue_credit()
			else:
				_act_seven_civilians_lost += 1
				city_reputation = maxi(0, city_reputation - 3)
				var loss_popup := ComicPopupScript.new()
				loss_popup.setup(_act_seven_bystander.global_position + Vector2(0.0, -164.0), "CIVILIAN LOST  •  TRUST -3", Color(1.0, 0.36, 0.28), false, 1.1)
				add_child(loss_popup)
			_act_seven_bystander = null
		_act_seven_encounters_cleared += 1
		var popup := ComicPopupScript.new()
		popup.setup(player.global_position + Vector2(0.0, -128.0), "FISK CONTRACTORS DOWN", Color(0.54, 1.0, 0.76), false, 1.0)
		add_child(popup)
		if _act_seven_stage == 1 and _act_seven_encounters_cleared >= 2:
			_act_seven_stage = 2
			_autosave_checkpoint()
			_start_act_seven_story("investigation")
			return
		if _act_seven_stage == 3 and _act_seven_encounters_cleared >= 2:
			_act_seven_stage = 4
			_autosave_checkpoint()
			_start_act_seven_story("boss_gate")
			return
		wave_label.text = "АКТ VII  •  ОХРАНА ФИСКА: РАЙОН ОЧИЩЕН"
		if is_instance_valid(_world_event_label):
			_world_event_label.text = "ЕЩЁ ОДИН КОНТРАКТ ФИСКА ПРЕРВАН"
			_world_event_label.visible = true
			_world_event_timer = 3.2
		_autosave_checkpoint()
		SoundFX.set_music_theme("kingpin")
		return
	_set_free_roam_music()
	wave_label.text = "РАЙОН ОЧИЩЕН  •  ИССЛЕДУЙ ГОРОД"
	var popup := ComicPopupScript.new()
	popup.setup(player.global_position + Vector2(0.0, -128.0), "AREA CLEAR!", Color(0.35, 1.0, 0.5), false, 0.9)
	add_child(popup)
	# Persist the reward marker with the newly earned token so this fixed raid cannot pay twice after reload.
	_autosave_checkpoint()


func _start_first_venom_scene() -> void:
	if _first_venom_scene_started or not is_instance_valid(player):
		return
	_first_venom_scene_started = true
	_bugle_exit_watchdog = 0.0
	_first_venom_frozen_enemies.clear()
	_last_gang_enemy = null
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and not enemy.is_dead:
			_last_gang_enemy = enemy
			_first_venom_frozen_enemies.append(enemy)
			enemy.set_physics_process(false)
			enemy.set_process(false)
	if not is_instance_valid(_last_gang_enemy):
		_first_venom_scene_started = false
		return
	player.visible = false
	player.set_process(false)
	player.set_physics_process(false)
	player.set_process_input(false)
	$HUD/TopLeft.visible = false
	$HUD/TopRight.visible = false
	$HUD/TopCenter.visible = false
	$HUD/ControlsHint.visible = false
	_street_story = StorySequenceScene.instantiate() as Control
	_street_story.name = "VenomBugleStory"
	_street_story.venom_bugle_story_finished.connect(_on_venom_bugle_story_finished)
	hud_layer.add_child(_street_story)
	_street_story.start_venom_bugle_story()


func _on_venom_bugle_story_finished() -> void:
	if _first_venom_scene_done or not _first_venom_scene_started:
		return
	if is_instance_valid(_street_story):
		_street_story.visible = false
		_street_story.set_process(false)
		_street_story.set_process_input(false)
		_street_story.queue_free()
	_street_story = null
	if is_instance_valid(_last_gang_enemy):
		_last_gang_enemy.queue_free()
	_last_gang_enemy = null
	for enemy in _first_venom_frozen_enemies:
		if is_instance_valid(enemy) and not enemy.is_queued_for_deletion() and not enemy.is_dead:
			enemy.target_player = player
			enemy.set_process(true)
			enemy.set_physics_process(true)
	_first_venom_frozen_enemies.clear()
	_bugle_exit_watchdog = 0.0
	_first_venom_scene_started = false
	_first_venom_scene_done = true
	_open_world_active = true
	_gang_encounter_active = false
	_alive_enemies = 0
	_act_two_intro_pending = true
	# Leave enough uninterrupted free-roam time to verify that city control has returned.
	_act_two_intro_timer = 24.0
	_act_two_progress = 0
	_act_two_events_completed = 0
	if is_instance_valid(player) and player.has_method("set_symbiote_mode"):
		player.set_symbiote_mode(true)
	wave_label.text = "NEW YORK  •  СВОБОДНЫЙ ГОРОД"
	controls_hint.text = "A/D: Бег | Space: Прыжок | K/ПКМ (удерж.): КАЧАТЬСЯ НА ПАУТИНЕ | Отпустить: ОТЦЕПИТЬСЯ | C: РЫВОК | J: УДАР | V: ЩУПАЛЬЦЕ | B: ЩИТ"
	_restore_interactive_city_state()
	if is_instance_valid(player):
		var return_popup := ComicPopupScript.new()
		return_popup.setup(player.global_position + Vector2(0.0, -145.0), "ГОРОД СНОВА ОТКРЫТ", Color(0.36, 0.94, 1.0), false, 1.2)
		add_child(return_popup)


func _on_symbiote_patrol_started() -> void:
	if not is_instance_valid(player):
		return
	var story := hud_layer.get_node_or_null("StorySequence")
	if is_instance_valid(story):
		story.queue_free()

	street_art.visible = true
	street_art.time_of_day = 0.78
	$PizzaSign.visible = true
	$TaxiPlatform.visible = true
	$DumpsterPlatform.visible = true
	$TaxiPlatform/TaxiShape.set_deferred("disabled", false)
	$DumpsterPlatform/DumpsterShape.set_deferred("disabled", false)

	player.global_position = Vector2(720.0, 580.0)
	player.velocity = Vector2.ZERO
	player.facing = 1
	player.visible = true
	player.set_process(true)
	player.set_physics_process(true)
	player.set_process_input(true)
	if player.has_method("set_symbiote_mode"):
		player.set_symbiote_mode(true)

	$HUD/TopLeft.visible = true
	$HUD/TopRight.visible = true
	$HUD/TopCenter.visible = true
	$HUD/ControlsHint.visible = true
	$HUD/ControlsHint.text = "A/D: Бег | Space: Прыжок x2 | J/ЛКМ: Комбо | K/ПКМ: ЧЁРНАЯ ПАУТИНА | V: ЩУПАЛЬЦЕ | B (удерж.): СИМБИОТИЧЕСКИЙ ЩИТ | L: РЫВОК | F: УЛЬТА"
	game_over_panel.visible = false
	_update_hero_ui()
	_spawn_street_props()
	# The open city now begins right after the Oscorp boss and the Act I scene
	# with the black suit: three waves -> Doctor Octopus -> free roam. The extra
	# waves 4-6 are no longer required before the city opens; the symbiote still
	# comes from the story, not from the city itself.
	_activate_open_world()
	_update_hero_ui()
	camera.global_position = player.global_position + Vector2(0.0, -110.0)
	_autosave_checkpoint()


func _on_player_focus_changed(focus_value: int, max_focus_value: int, boost_time: float) -> void:
	if not is_instance_valid(_focus_label) or not is_instance_valid(_focus_fill):
		return
	var ratio := clampf(float(focus_value) / float(maxi(1, max_focus_value)), 0.0, 1.0)
	_focus_fill.size.x = 236.0 * ratio
	if boost_time > 0.0:
		_focus_fill.color = Color(1.0, 0.70, 0.20)
		_focus_label.text = "ИМПУЛЬС: +20%s УРОНА  •  %.1f С" % ["%", boost_time]
	elif focus_value >= max_focus_value:
		_focus_fill.color = Color(0.36, 1.0, 0.68)
		_focus_label.text = "ФОКУС ГОТОВ  •  H — ЛЕЧЕНИЕ  /  T — УСИЛЕНИЕ"
	else:
		_focus_fill.color = Color(0.24, 0.82, 1.0)
		_focus_label.text = "ФОКУС: %d%s  •  H — ЛЕЧЕНИЕ  /  T — УСИЛЕНИЕ" % [focus_value, "%"]


func _on_player_stats_changed(hp: int, max_hp_val: int, combo: int, hype_val: int, max_hype_val: int) -> void:
	hp_fill.scale.x = clampf(float(hp) / float(max_hp_val), 0.0, 1.0)
	hp_label.text = "HP: %d / %d" % [hp, max_hp_val]

	var hype_ratio := clampf(float(hype_val) / float(max_hype_val), 0.0, 1.0)
	hype_fill.scale.x = hype_ratio
	if hype_val >= max_hype_val:
		hype_fill.color = Color(0.35, 0.98, 1.0, 1.0)
		hype_label.text = "УЛЬТА ГОТОВА! [F / U]"
	else:
		hype_fill.color = Color(1.0, 0.82, 0.14, 1.0)
		hype_label.text = "ХАЙП: %d%s" % [hype_val, "%"]

	_display_combo_count = combo
	_refresh_combo_display()


func _on_player_combat_action_performed(action_id: String, step: int, confirmed: bool) -> void:
	if not _combat_style_system.register_action(action_id, step, confirmed):
		return
	_refresh_combo_display()


func _refresh_combo_display() -> void:
	if not is_instance_valid(combo_label):
		return
	var style_score: int = _combat_style_system.get_score()
	var style_rank: String = _combat_style_system.get_rank()
	if not style_rank.is_empty():
		combo_label.text = "%s  •  STYLE %d  •  %d MOVES" % [
			style_rank,
			style_score,
			_combat_style_system.get_variety_count()
		]
		combo_label.add_theme_color_override("font_color", _combat_style_system.get_rank_color())
		combo_label.visible = true
	elif _display_combo_count >= 2:
		combo_label.text = "COMBO x%d!" % _display_combo_count
		combo_label.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))
		combo_label.visible = true
	else:
		combo_label.visible = false


func _on_player_died() -> void:
	if _act_eight_active and is_instance_valid(_act_eight_campaign_manager) and _act_eight_campaign_manager.has_method("recover_player"):
		_act_eight_campaign_manager.call_deferred("recover_player")
		return
	game_over_panel.visible = true
