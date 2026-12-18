extends Node

const PedestrianScene := preload("res://scenes/pedestrian.tscn")
const PedestrianManagerScene := preload("res://scenes/pedestrian_manager.tscn")


class PlayerStub:
	extends CharacterBody2D
	var is_dead := false


class ThreatStub:
	extends Node2D
	var is_dead := false


class HostStub:
	extends Node2D
	var player: Node2D
	var _game_started := true
	var _open_world_active := true
	var city_reputation := 12
	var _debug_story_preview := false
	var _debug_boss_preview := false
	var _boss_active := false
	var _venom_boss_active := false
	var _shocker_boss_active := false
	var _scorpion_boss_active := false
	var _scorpion_hunt_active := false
	var _act_two_segment_active := false
	var _act_three_segment_active := false
	var _act_four_segment_active := false
	var _act_five_segment_active := false
	var _act_six_segment_active := false
	var _act_six_world_scene_active := false
	var _act_seven_story_active := false
	var _act_seven_infiltration_active := false
	var _academy_active := false
	var _street_story: CanvasItem = null


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var host := HostStub.new()
	host.player = PlayerStub.new()
	host.player.global_position = Vector2(1200.0, 580.0)
	add_child(host)
	host.add_child(host.player)

	var manager := PedestrianManagerScene.instantiate() as Node2D
	add_child(manager)
	manager.setup(host)
	await get_tree().create_timer(1.65).timeout

	if not manager.get_population_visible():
		_fail("Population manager must enable the street crowd in an active city session.")
		return
	var count := int(manager.get_population_count())
	if count < 10 or count > int(manager.get_max_population()):
		_fail("Population must stay within its configured, bounded crowd size. Count: %d" % count)
		return

	var pedestrians: Array = manager.get_active_pedestrians()
	var signatures: Dictionary = {}
	var male_seen := false
	var female_seen := false
	var elder_hair_valid := true
	for pedestrian in pedestrians:
		if pedestrian is CollisionObject2D:
			_fail("Ambient pedestrians must never block the player or combat physics.")
			return
		var signature := str(pedestrian.get_appearance_signature())
		signatures[signature] = true
		var appearance: Dictionary = pedestrian.get_appearance_data()
		male_seen = male_seen or str(appearance.get("gender", "")) == "male"
		female_seen = female_seen or str(appearance.get("gender", "")) == "female"
		if str(appearance.get("age", "")) == "elder":
			var hair: Color = appearance.get("hair_color", Color.BLACK)
			elder_hair_valid = elder_hair_valid and absf(hair.r - hair.b) < 0.30 and hair.r > 0.36
	if signatures.size() < 9:
		_fail("The active crowd must contain visibly different appearances, not repeated clones.")
		return
	if not male_seen or not female_seen:
		_fail("The generated city population must include women and men.")
		return
	if not elder_hair_valid:
		_fail("Elderly citizens must use the dedicated gray/silver hair palette.")
		return

	var sample := PedestrianScene.instantiate() as Pedestrian
	add_child(sample)
	var age_seen := false
	var both_genders_seen := false
	var gray_palette_valid := true
	var seeded_signatures: Dictionary = {}
	var seeded_male := false
	var seeded_female := false
	for seed in range(1, 65):
		sample.configure(seed, Vector2(900.0, 576.0), Vector2(820.0, 1030.0))
		var data := sample.get_appearance_data()
		seeded_signatures[sample.get_appearance_signature()] = true
		seeded_male = seeded_male or str(data["gender"]) == "male"
		seeded_female = seeded_female or str(data["gender"]) == "female"
		if str(data["age"]) == "elder":
			age_seen = true
			var hair: Color = data["hair_color"]
			gray_palette_valid = gray_palette_valid and absf(hair.r - hair.b) < 0.30 and hair.r > 0.36
	if not age_seen or not (seeded_male and seeded_female) or seeded_signatures.size() < 40 or not gray_palette_valid:
		_fail("Seeded appearance variations must cover age, gender, distinctive hair and outfits.")
		return

	var witness := pedestrians[0] as Pedestrian
	var threat := ThreatStub.new()
	threat.global_position = witness.global_position + Vector2(36.0, 0.0)
	threat.add_to_group("enemies")
	add_child(threat)
	witness.react_to_danger(threat)
	if witness.get_behaviour_name() != "PANIC":
		_fail("A passerby must enter a panic reaction when a nearby enemy threatens them.")
		return
	witness.clear_danger(witness.global_position)
	if witness.get_behaviour_name() != "THANKS":
		_fail("A passerby must be able to recover and thank the nearby hero after danger.")
		return
	threat.queue_free()

	witness.behaviour = Pedestrian.Behaviour.WALK
	witness._reaction_cooldown = 0.0
	if not witness.react_to_hero_stunt(witness.global_position + Vector2(80.0, -240.0), 980.0):
		_fail("A passerby should react to a high-speed aerial stunt by recording it.")
		return
	if witness.get_behaviour_name() != "PHOTO":
		_fail("High-speed aerial flybys should trigger a phone-camera reaction.")
		return
	witness.behaviour = Pedestrian.Behaviour.WALK
	witness._reaction_cooldown = 0.0
	witness.react_to_hero(witness.global_position + Vector2(0.0, -180.0), true)
	if witness.get_behaviour_name() != "LOOK_UP":
		_fail("Pedestrians must notice normal Spider-Man passes overhead.")
		return

	host._boss_active = true
	manager._process(0.016)
	if manager.get_population_visible():
		_fail("Street pedestrians must be hidden in boss arenas.")
		return
	host._boss_active = false
	manager._process(0.016)
	if not manager.get_population_visible():
		_fail("Street population must return after leaving a boss arena.")
		return

	print("PEDESTRIAN SYSTEM TEST PASSED: bounded pool, unique comic character appearances, men/women, elderly gray hair, non-blocking movement, panic, thanks, look-up, high-speed phone recording and boss-arena suppression.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
