extends Node

const SpiderManScene := preload("res://scenes/spider_man.tscn")
const IronManScene := preload("res://scenes/iron_man.tscn")
const SkillTreeScene := preload("res://scenes/skill_tree.tscn")
const AcademyScene := preload("res://scenes/combat_academy.tscn")
const DummyScene := preload("res://scenes/training_dummy.tscn")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var previous_profile := GameProgress.profile.duplicate(true)
	var previous_slot := GameProgress.active_slot
	var previous_snapshot := GameProgress.active_snapshot.duplicate(true)
	var previous_action := GameProgress.session_action
	GameProgress.profile = GameProgress._default_profile()
	GameProgress.active_slot = 0
	GameProgress.active_snapshot = {}
	GameProgress.session_action = "legacy"

	if GameProgress.SKILL_DEFS.size() != 20:
		_fail("The expanded skill tree must contain twenty nodes.")
		return
	var branches: Dictionary = {}
	var skill_ids: Dictionary = {}
	for skill in GameProgress.SKILL_DEFS:
		var skill_id := str(skill.get("id",""))
		var branch := str(skill.get("branch",""))
		if skill_id.is_empty() or skill_ids.has(skill_id):
			_fail("Every skill must have a unique, non-empty id.")
			return
		skill_ids[skill_id] = true
		branches[branch] = true
	if branches.size() != 4 or not branches.has("stark"):
		_fail("The skill tree must expose Acrobat, Fighter, Inventor and Stark branches.")
		return
	for skill in GameProgress.SKILL_DEFS:
		for requirement in skill.get("requires",[]):
			if not skill_ids.has(str(requirement)):
				_fail("Skill prerequisite %s must point to a real skill." % str(requirement))
				return
	GameProgress.profile["skill_points"] = 1
	if not GameProgress.can_unlock_skill("stark_repulsor_focus") or not GameProgress.unlock_skill("stark_repulsor_focus"):
		_fail("The first Stark engineering upgrade must be purchasable.")
		return

	var dummy := DummyScene.instantiate() as Node2D
	add_child(dummy)
	if dummy is CollisionObject2D:
		_fail("Training targets must not introduce extra collision bodies.")
		return
	if not dummy.is_in_group("enemies"):
		_fail("The practice dummy must be targetable by the real combat systems.")
		return
	dummy.call("take_hit",10,Vector2(120.0,-80.0),false)
	if int(dummy.call("get_hit_count")) != 1:
		_fail("The training dummy must register a real hit.")
		return
	dummy.call("apply_web",1.0)
	if not bool(dummy.call("is_webbed")):
		_fail("The training dummy must support web status.")
		return
	dummy.call("set_winding_up",true)
	if not bool(dummy.call("is_winding_up")):
		_fail("The training dummy must expose a readable attack telegraph for Spider-Sense practice.")
		return

	var spider := SpiderManScene.instantiate() as CharacterBody2D
	add_child(spider)
	var academy := AcademyScene.instantiate() as Control
	academy.set("player",spider)
	academy.set("dummy",dummy)
	add_child(academy)
	await get_tree().process_frame
	if academy.get("_courses").size() != 5:
		_fail("Spider-Man must have five standard practice drills.")
		return
	academy.call("_select_course","spider_air")
	academy.call("_start_drill")
	for step in range(1,4):
		spider.emit_signal("combat_action_performed","air_attack",step,true)
	if bool(academy.get("_running")):
		_fail("The three confirmed aerial hits must complete the air-combo drill.")
		return
	if not GameProgress.has_completed_training_drill("spider_air"):
		_fail("The aerial drill completion must persist in the player profile.")
		return
	if int(GameProgress.profile.get("xp",0)) != 50:
		_fail("First-time drill completion must award exactly fifty XP.")
		return

	academy.call("_start_drill")
	for step in range(1,4):
		spider.combat_action_performed.emit("air_attack",step,true)
	if int(GameProgress.profile.get("xp",0)) != 50:
		_fail("Repeating a completed drill must not duplicate its XP reward.")
		return

	var skill_tree := SkillTreeScene.instantiate() as Control
	skill_tree.set("return_to_pause",true)
	add_child(skill_tree)
	await get_tree().process_frame
	if skill_tree.get("_node_buttons").size() != 20 or int(skill_tree.call("_branch_index","stark")) != 3:
		_fail("The live skill-tree UI must display all twenty nodes, including Stark engineering.")
		return

	academy.queue_free()
	spider.queue_free()
	dummy.queue_free()
	skill_tree.queue_free()
	await get_tree().process_frame

	var iron := IronManScene.instantiate() as CharacterBody2D
	add_child(iron)
	var iron_dummy := DummyScene.instantiate() as Node2D
	add_child(iron_dummy)
	var iron_academy := AcademyScene.instantiate() as Control
	iron_academy.set("player",iron)
	iron_academy.set("dummy",iron_dummy)
	add_child(iron_academy)
	await get_tree().process_frame
	if iron_academy.get("_courses").size() != 5:
		_fail("Iron Man must have five dedicated combat drills.")
		return

	iron_academy.queue_free()
	iron.queue_free()
	iron_dummy.queue_free()
	GameProgress.profile = previous_profile
	GameProgress.active_slot = previous_slot
	GameProgress.active_snapshot = previous_snapshot
	GameProgress.session_action = previous_action
	print("COMBAT ACADEMY TEST PASSED: four skill branches, twenty prerequisites-linked upgrades, real drill signal progression, one-time XP rewards, safe practice target and hero-specific courses.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
