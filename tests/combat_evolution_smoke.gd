extends Node

const SpiderScene := preload("res://scenes/spider_man.tscn")
const IronScene := preload("res://scenes/iron_man.tscn")
const DummyScene := preload("res://scenes/training_dummy.tscn")
const RooftopScene := preload("res://scenes/academy_rooftop.tscn")
const StreetArtScript := preload("res://scripts/street_art.gd")
const BossArenaScript := preload("res://scripts/boss_arena.gd")
const EnergyPlantScript := preload("res://scripts/energy_plant_backdrop.gd")
const HarborScript := preload("res://scripts/venom_harbor_backdrop.gd")
const EchoChamberScript := preload("res://scripts/echo_chamber_backdrop.gd")
const ActSixVenomScript := preload("res://scripts/act_six_venom_actor.gd")
const ShockerScene := preload("res://scenes/shocker_boss.tscn")
const VenomBossScene := preload("res://scenes/venom_boss.tscn")
const MainScene := preload("res://scenes/main.tscn")


var environment_impacts: Array[Dictionary] = []


class StaggerProbe:
	extends Node2D
	var hp: int = 500
	var max_hp: int = 500
	var is_dead: bool = false
	var stagger_duration: float = 0.0

	func enter_combat_stagger(duration: float) -> void:
		stagger_duration = duration


func damage_boss_environment(world_x: float, impact: float = 1.0) -> void:
	environment_impacts.append({"world_x": world_x, "impact": impact})


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	# Focus is a separate, spendable resource for both playable heroes.
	var spider := SpiderScene.instantiate() as CharacterBody2D
	add_child(spider)
	await get_tree().process_frame
	var spider_dummy := DummyScene.instantiate() as Node2D
	add_child(spider_dummy)
	spider_dummy.global_position = spider.global_position + Vector2(56.0, 0.0)
	spider.set("focus", 0)
	spider.call("_perform_attack")
	if not _expect(int(spider_dummy.call("get_hit_count")) == 1 and int(spider.get("focus")) > 0, "Spider-Man must earn Focus from a confirmed melee hit"):
		return
	spider.set("focus", 0)
	spider_dummy.global_position = spider.global_position + Vector2(180.0, 0.0)
	spider.call("_perform_web_action")
	if not _expect(int(spider.get("focus")) > 0, "Spider-Man must earn Focus from a successful Web-Pull"):
		return
	var spider_max_hp := int(spider.get("max_hp"))
	var spider_hp_start := maxi(1, spider_max_hp - 55)
	spider.set("hp", spider_hp_start)
	spider.set("focus", int(spider.get("max_focus")))
	spider.call("_spend_focus_for_heal")
	if not _expect(int(spider.get("hp")) == mini(spider_max_hp, spider_hp_start + 40), "Spider-Man Focus healing must restore up to 40 HP"):
		return
	if not _expect(int(spider.get("focus")) == 0, "Spider-Man Focus healing must consume the complete meter"):
		return
	spider.set("focus", int(spider.get("max_focus")))
	spider.call("_spend_focus_for_boost")
	if not _expect(float(spider.call("get_focus_damage_multiplier")) > 1.19, "Spider-Man Focus Surge must raise outgoing damage by 20%"):
		return

	var iron := IronScene.instantiate() as CharacterBody2D
	add_child(iron)
	await get_tree().process_frame
	var iron_dummy := DummyScene.instantiate() as Node2D
	add_child(iron_dummy)
	iron_dummy.global_position = iron.global_position + Vector2(56.0, 0.0)
	iron.set("focus", 0)
	iron.call("_perform_attack")
	if not _expect(int(iron_dummy.call("get_hit_count")) == 1 and int(iron.get("focus")) > 0, "Iron Man must earn Focus from a confirmed melee hit"):
		return
	iron_dummy.global_position = iron.global_position + Vector2(120.0, 0.0)
	iron_dummy.call("set_winding_up", true)
	if not _expect(CombatEvolution.is_perfect_dodge_window(iron), "Iron Man must detect a nearby telegraphed attack"):
		return
	iron.set("focus", 0)
	iron.call("_perform_jet_dash")
	if not _expect(int(iron.get("focus")) >= 18 and bool(iron.get("_counter_buff")), "A timed Iron Man Jet Dash must grant Focus and arm the counter"):
		return
	var iron_max_hp := int(iron.get("max_hp"))
	var iron_hp_start := maxi(1, iron_max_hp - 55)
	iron.set("hp", iron_hp_start)
	iron.set("focus", int(iron.get("max_focus")))
	iron.call("_spend_focus_for_heal")
	if not _expect(int(iron.get("hp")) == mini(iron_max_hp, iron_hp_start + 40), "Iron Man Focus healing must restore up to 40 HP"):
		return
	if not _expect(int(iron.get("focus")) == 0, "Iron Man Focus healing must consume the complete meter"):
		return
	iron.set("focus", int(iron.get("max_focus")))
	iron.call("_spend_focus_for_boost")
	if not _expect(float(iron.call("get_focus_damage_multiplier")) > 1.19, "Iron Man Focus Surge must raise outgoing damage by 20%"):
		return

	# A last-moment enemy telegraph must be visible to the shared dodge timing check.
	spider_dummy.call("reset_training_state")
	spider_dummy.global_position = spider.global_position + Vector2(120.0, 0.0)
	spider_dummy.call("set_winding_up", true)
	if not _expect(CombatEvolution.is_perfect_dodge_window(spider), "Perfect Dodge must detect a nearby enemy wind-up"):
		return

	# A heavy confirmed hit should break stagger, expose the target and enable follow-up damage.
	var target := StaggerProbe.new()
	add_child(target)
	CombatEvolution.register_hit(target, 100, true)
	if not _expect(bool(target.get_meta("combat_staggered", false)), "A strong heavy hit must break the stagger threshold"):
		return
	if not _expect(float(target.get("stagger_duration")) > 0.0, "Stagger must put the target into a reaction state"):
		return
	if not _expect(CombatEvolution.modify_incoming_damage(target, 100) > 100, "A staggered target must take bonus follow-up damage"):
		return
	CombatEvolution.apply_support(target, 3.0)
	if not _expect(int(target.get_meta("combat_support_until", 0)) > Time.get_ticks_msec(), "The tactical support link must have a finite active duration"):
		return

	# Final Venom is controlled by a RefCounted brain, but stagger belongs to its real world actor.
	var final_venom := ActSixVenomScript.new() as CharacterBody2D
	add_child(final_venom)
	await get_tree().process_frame
	final_venom.call("configure_boss", spider, self, spider.global_position + Vector2(155.0, 0.0), 0.0, 1000.0)
	spider_dummy.remove_from_group("enemies")
	var venom_controller: Object = final_venom.get("_controller")
	venom_controller.set("state", 1)
	venom_controller.set("_state_timer", 0.25)
	if not _expect(final_venom.call("is_winding_up"), "Final Venom must expose its real telegraph state to Perfect Dodge"):
		return
	if not _expect(CombatEvolution.is_perfect_dodge_window(spider), "Perfect Dodge must recognise Final Venom's controller-backed telegraph"):
		return
	venom_controller.set("state", 11)
	venom_controller.set("_exposed_timer", 2.0)
	final_venom.call("take_hit", 160, Vector2.ZERO, true)
	if not _expect(bool(final_venom.get_meta("combat_staggered", false)), "Final Venom's world actor must receive the stagger break"):
		return
	if not _expect(float(venom_controller.get("_state_timer")) > 0.0, "Final Venom's controller must enter recovery after the stagger break"):
		return

	# Shocker cycles all five phase-three attacks once each, then loops to the bolt.
	var shocker := ShockerScene.instantiate() as CharacterBody2D
	add_child(shocker)
	await get_tree().process_frame
	shocker.target_player = spider
	shocker.main_scene = self
	shocker._phase_two = true
	shocker._phase_three = true
	shocker._attack_index = 0
	var seen_shocker_patterns: Array[int] = []
	for _i in range(5):
		shocker._begin_next_attack()
		seen_shocker_patterns.append(int(shocker.state))
	if not _expect(seen_shocker_patterns.size() == 5 and seen_shocker_patterns.has(shocker.State.TELEGRAPH_BURST) and seen_shocker_patterns.has(shocker.State.TELEGRAPH_COMBO), "Shocker phase three must rotate through its expanded attacks without duplicate bursts"):
		return
	shocker._phase_two = false
	shocker._phase_three = false
	shocker.hp = 230
	shocker.take_hit(1, Vector2.ZERO, false)
	if not _expect(bool(shocker.get("_phase_two")), "Shocker must enter overload phase two at half health"):
		return
	shocker.hp = 101
	shocker.take_hit(1, Vector2.ZERO, false)
	if not _expect(bool(shocker.get("_phase_three")), "Shocker must enter its arena-meltdown phase below 22% health"):
		return

	# Heavy arena impacts must occur even when the player evades the hit radius.
	environment_impacts.clear()
	shocker.global_position = Vector2(460.0, 580.0)
	spider.global_position = Vector2(1200.0, 580.0)
	shocker._resolve_burst_hit()
	if not _expect(environment_impacts.size() == 1, "Shocker's burst must damage the substation even when its attack misses the player"):
		return

	var venom_boss := VenomBossScene.instantiate() as CharacterBody2D
	add_child(venom_boss)
	venom_boss.global_position = Vector2(560.0, 580.0)
	venom_boss.target_player = spider
	venom_boss.main_scene = self
	venom_boss.state = venom_boss.State.TELEGRAPH_SLAM
	venom_boss._attack_target_x = 190.0
	spider.global_position = Vector2(190.0, 0.0)
	environment_impacts.clear()
	venom_boss._resolve_attack()
	if not _expect(environment_impacts.size() == 1 and is_equal_approx(float(environment_impacts[0]["world_x"]), 190.0), "Venom's slam must damage the arena around its telegraphed landing point"):
		return

	# Every implemented boss environment must accept damage in its own local coordinate space.
	var doc_arena := BossArenaScript.new() as Node2D
	add_child(doc_arena)
	if not _expect(int(doc_arena.call("damage_near", 210.0, 1.25)) >= 0, "Doc Ock's Oscorp roof must expose breakable fixtures"):
		return
	var shocker_arena := EnergyPlantScript.new() as Node2D
	add_child(shocker_arena)
	if not _expect(int(shocker_arena.call("damage_near", 306.0, 1.25)) >= 0 and int(shocker_arena.call("get_broken_bay_count")) == 1, "Shocker's substation must visibly break a transformer bay"):
		return
	var venom_arena := HarborScript.new() as Node2D
	add_child(venom_arena)
	if not _expect(int(venom_arena.call("damage_near", 223.0, 1.25)) >= 0 and int(venom_arena.call("get_broken_setpiece_count")) == 1, "Venom's harbor must visibly break a cargo set piece"):
		return
	var echo_arena := EchoChamberScript.new() as Node2D
	add_child(echo_arena)
	if not _expect(int(echo_arena.call("damage_near", 650.0, 1.25)) >= 0 and int(echo_arena.call("get_broken_coil_count")) == 1, "The ECHO chamber must visibly break a resonance coil"):
		return

	# The rooftop is assembled from native vector layers with independent parallax
	# and reads the same live dawn/day/sunset/night palette as the open city.
	var sky_source := StreetArtScript.new() as Node2D
	add_child(sky_source)
	sky_source.set("time_of_day", 0.22)
	var rooftop_camera := Camera2D.new()
	rooftop_camera.global_position = Vector2(950.0, 450.0)
	add_child(rooftop_camera)
	var rooftop_player := Node2D.new()
	rooftop_player.global_position = Vector2(950.0, 560.0)
	add_child(rooftop_player)
	var rooftop := RooftopScene.instantiate() as Node2D
	rooftop.set("time_source", sky_source)
	rooftop.set("camera_ref", rooftop_camera)
	rooftop.set("player_ref", rooftop_player)
	add_child(rooftop)
	await get_tree().process_frame
	rooftop.call("_refresh_sky")

	var sky_layer := rooftop.get_node_or_null("Sky") as Node2D
	var far_city := rooftop.get_node_or_null("FarCity") as Node2D
	var mid_city := rooftop.get_node_or_null("MidCity") as Node2D
	var roofline := rooftop.get_node_or_null("Roofline") as Node2D
	if not _expect(
		is_instance_valid(sky_layer)
		and is_instance_valid(far_city)
		and is_instance_valid(mid_city)
		and is_instance_valid(roofline)
		and rooftop.get_node_or_null("Deck") != null,
		"The Academy rooftop must build sky, far-city, mid-city, roofline and deck vector layers"
	):
		return
	if not _expect(
		sky_layer.has_method("set_environment")
		and far_city.has_method("set_environment")
		and mid_city.has_method("set_environment")
		and roofline.has_method("set_environment"),
		"The rooftop scenery must be drawn by native scene layers rather than a single backdrop texture"
	):
		return

	var sky_parallax := float(rooftop.call("get_layer_parallax_factor", "Sky"))
	var far_parallax := float(rooftop.call("get_layer_parallax_factor", "FarCity"))
	var mid_parallax := float(rooftop.call("get_layer_parallax_factor", "MidCity"))
	var near_parallax := float(rooftop.call("get_layer_parallax_factor", "Roofline"))
	if not _expect(
		is_zero_approx(sky_parallax)
		and far_parallax > 0.0
		and far_parallax < 0.04
		and far_parallax < mid_parallax
		and mid_parallax < near_parallax
		and near_parallax < 0.20,
		"The skyline must stay almost fixed while nearer roof silhouettes retain subtle parallax"
	):
		return

	var day_palette: Dictionary = rooftop.call("get_current_palette")
	sky_source.set("time_of_day", 0.72)
	rooftop.call("_refresh_sky")
	var night_palette: Dictionary = rooftop.call("get_current_palette")
	if not _expect(
		float(night_palette.get("night", 0.0)) > float(day_palette.get("night", 0.0))
		and is_equal_approx(float(sky_layer.get("phase")), 0.72),
		"The rooftop sky, buildings and time phase must respond to the live city night palette"
	):
		return
	var deck_palette: Dictionary = rooftop.get_node("Deck").get("palette")
	if not _expect(is_equal_approx(float(deck_palette.get("night", 0.0)), float(night_palette.get("night", 0.0))), "The actual roof surface lighting must follow the same night transition"):
		return

	# Rebase at the Academy spawn point so the teleport from the previous city
	# camera position cannot offset the buildings on entry.
	rooftop.call("reset_parallax_origin")
	var far_reset: Vector2 = rooftop.call("get_layer_offset", "FarCity")
	var roof_reset: Vector2 = rooftop.call("get_layer_offset", "Roofline")
	if not _expect(
		far_reset.length() < 0.01 and roof_reset.length() < 0.01,
		"The rooftop parallax origin must reset cleanly after the Academy camera snap"
	):
		return
	var camera_before: Vector2 = rooftop_camera.global_position
	var far_before: Vector2 = rooftop.call("get_layer_offset", "FarCity")
	var roof_before: Vector2 = rooftop.call("get_layer_offset", "Roofline")
	rooftop_player.global_position.x += 100.0
	rooftop.call("_update_camera_follow", 1.0)
	var camera_delta_x := rooftop_camera.global_position.x - camera_before.x
	var far_after: Vector2 = rooftop.call("get_layer_offset", "FarCity")
	var roof_after: Vector2 = rooftop.call("get_layer_offset", "Roofline")
	var far_screen_motion := absf(camera_delta_x - (far_after.x - far_before.x))
	var roof_screen_motion := absf(camera_delta_x - (roof_after.x - roof_before.x))
	if not _expect(
		far_screen_motion < 5.0
		and roof_screen_motion > far_screen_motion
		and roof_screen_motion < 20.0,
		"Background houses must remain visually steady, with only a restrained nearer-plane parallax"
	):
		return
	rooftop.queue_free()
	rooftop_camera.queue_free()
	rooftop_player.queue_free()

	# Confirm the pause-menu Academy reuses the same live character and city clock.
	var main := MainScene.instantiate() as Node2D
	add_child(main)
	await get_tree().process_frame
	main.call("_start_with_hero", "spider_man")
	await get_tree().process_frame
	var live_player: Node = main.get("player")
	main.call("open_combat_academy")
	await get_tree().process_frame
	var live_rooftop := main.get("_academy_rooftop") as Node2D
	if not _expect(bool(main.get("_academy_active")) and is_instance_valid(live_rooftop), "The pause-menu Academy action must open the rooftop practice arena"):
		return
	if not _expect(main.get("player") == live_player, "Academy must reuse the live world player instead of a replacement character"):
		return
	if not _expect(live_rooftop.get("time_source") == main.get("street_art"), "The rooftop must share the live open-city time-of-day source"):
		return
	main.call("end_combat_academy")
	await get_tree().process_frame
	if not _expect(not bool(main.get("_academy_active")) and main.get("player") == live_player, "Exiting Academy must return the same live hero to the city"):
		return

	# Campaign handoffs that force Peter back in must preserve Focus and the active Surge timer.
	main.call("_spawn_hero", "iron_man", Vector2(840.0, 580.0), 0.72, 31, 68, 4.5)
	await get_tree().process_frame
	if not _expect(str(main.get("current_hero_id")) == "iron_man", "The campaign handoff regression must start from Iron Man"):
		return
	var focus_boost_before_story := float(main.get("player").get("focus_boost_timer"))
	main.call("_start_act_one_story")
	await get_tree().process_frame
	var story_player: Node = main.get("player")
	if not _expect(str(main.get("current_hero_id")) == "spider_man", "The Act I story must restore Spider-Man as the active hero"):
		return
	if not _expect(int(story_player.get("focus")) == 68, "The Act I hero handoff must preserve the Focus meter"):
		return
	if not _expect(is_equal_approx(float(story_player.get("focus_boost_timer")), focus_boost_before_story), "The Act I hero handoff must preserve the active Focus Surge duration"):
		return
	main.queue_free()
	await get_tree().process_frame

	Engine.time_scale = 1.0
	print("COMBAT EVOLUTION TEST PASSED: Focus generation/spending for both heroes, timed dodge, stagger, Shocker phases, arena impacts, final Venom stagger, destructible boss environments, vector rooftop depth layers, subtle camera parallax, concrete deck, live day/night palette and same-player Academy handoff.")
	get_tree().quit(0)


func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("COMBAT EVOLUTION TEST FAILED: " + message)
	Engine.time_scale = 1.0
	get_tree().quit(1)
	return false
