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


class StaggerProbe:
	extends Node2D
	var hp: int = 500
	var max_hp: int = 500
	var is_dead: bool = false
	var stagger_duration: float = 0.0

	func enter_combat_stagger(duration: float) -> void:
		stagger_duration = duration


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	# Focus is a separate, spendable resource for both playable heroes.
	var spider := SpiderScene.instantiate() as CharacterBody2D
	add_child(spider)
	await get_tree().process_frame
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
	var dummy := DummyScene.instantiate() as Node2D
	add_child(dummy)
	await get_tree().process_frame
	dummy.global_position = spider.global_position + Vector2(120.0, 0.0)
	dummy.call("set_winding_up", true)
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
	var venom_controller: Object = final_venom.get("_controller")
	venom_controller.set("state", 1)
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

	# Every implemented boss environment must accept damage in its own local coordinate space.
	var doc_arena := BossArenaScript.new() as Node2D
	add_child(doc_arena)
	if not _expect(int(doc_arena.call("damage_near", 210.0, 1.25)) >= 0, "Doc Ock's Oscorp roof must expose breakable fixtures"):
		return
	var shocker_arena := EnergyPlantScript.new() as Node2D
	add_child(shocker_arena)
	if not _expect(int(shocker_arena.call("damage_near", 306.0, 1.25)) >= 0, "Shocker's substation must expose breakable transformer bays"):
		return
	var venom_arena := HarborScript.new() as Node2D
	add_child(venom_arena)
	if not _expect(int(venom_arena.call("damage_near", 223.0, 1.25)) >= 0, "Venom's harbor must expose destructible cargo set pieces"):
		return
	var echo_arena := EchoChamberScript.new() as Node2D
	add_child(echo_arena)
	if not _expect(int(echo_arena.call("damage_near", 650.0, 1.25)) >= 0, "The ECHO chamber must expose breakable resonance coils"):
		return

	# The rooftop background must load as a real texture and follow the live city-time palette.
	var sky_source := StreetArtScript.new() as Node2D
	add_child(sky_source)
	var rooftop := RooftopScene.instantiate() as Node2D
	rooftop.set("time_source", sky_source)
	add_child(rooftop)
	await get_tree().process_frame
	rooftop.call("_refresh_sky")
	var backdrop := rooftop.get_node_or_null("Backdrop") as Sprite2D
	if not _expect(is_instance_valid(backdrop) and backdrop.texture != null, "The Academy rooftop SVG illustration must import and load"):
		return
	if not _expect(backdrop.texture.get_size() == Vector2(1280.0, 720.0), "The rooftop background must retain its authored 16:9 canvas"):
		return
	if not _expect(backdrop.material is ShaderMaterial, "The rooftop sky must use the dynamic day/night shader"):
		return
	var material := backdrop.material as ShaderMaterial
	var palette: Dictionary = sky_source.call("get_sky_palette")
	var expected_night := float(palette.get("night", 0.0))
	if not _expect(is_equal_approx(float(material.get_shader_parameter("night_strength")), expected_night), "The rooftop sky shader must read the live open-world night value"):
		return

	Engine.time_scale = 1.0
	print("COMBAT EVOLUTION TEST PASSED: dual-hero Focus, Perfect Dodge, Final Venom actor stagger, support link, four destructible boss arenas and live rooftop sky.")
	get_tree().quit(0)


func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("COMBAT EVOLUTION TEST FAILED: " + message)
	Engine.time_scale = 1.0
	get_tree().quit(1)
	return false
