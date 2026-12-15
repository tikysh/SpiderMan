extends Node

const GuardScene := preload("res://scenes/fisk_security_guard.tscn")
const FacilityScene := preload("res://scenes/fisk_facility.tscn")

func _ready() -> void:
	call_deferred("_run_test")

func _run_test() -> void:
	for role in ["basic", "armored", "heavy", "ranged"]:
		var guard := GuardScene.instantiate() as CharacterBody2D
		add_child(guard)
		guard.configure(role, null)
		if guard.hp != guard.max_hp or guard.max_hp <= 0:
			_fail("Each Fisk security role must initialize its own health pool: %s." % role)
			return
		if not guard.has_method("take_hit") or not guard.has_method("apply_web") or not guard.has_method("is_winding_up"):
			_fail("Fisk security must expose the same combat interface as existing enemies.")
			return
		if not guard.is_in_group("enemies"):
			_fail("Fisk guards must participate in the existing player combat targeting.")
			return
	var basic := GuardScene.instantiate() as CharacterBody2D
	add_child(basic)
	basic.configure("basic", null)
	if basic.max_hp != 84:
		_fail("The basic security guard should have the lightest armor profile.")
		return
	var armored := GuardScene.instantiate() as CharacterBody2D
	add_child(armored)
	armored.configure("armored", null)
	if armored.max_hp <= basic.max_hp:
		_fail("The armored guard needs a visibly stronger health profile.")
		return
	var heavy := GuardScene.instantiate() as CharacterBody2D
	add_child(heavy)
	heavy.configure("heavy", null)
	if heavy.max_hp <= armored.max_hp:
		_fail("The heavy guard needs the strongest melee health profile.")
		return

	var facility := FacilityScene.instantiate() as Node2D
	add_child(facility)
	await get_tree().process_frame
	if get_tree().get_nodes_in_group("fisk_cameras").size() != 3:
		_fail("The Fisk archive should contain three independently scanning cameras.")
		return
	if get_tree().get_nodes_in_group("fisk_evidence").size() != 3:
		_fail("The archive must contain three evidence objects.")
		return
	var camera = get_tree().get_nodes_in_group("fisk_cameras")[0]
	camera.apply_web(2.0)
	if not camera.is_webbed():
		_fail("A web hit must temporarily disable security cameras.")
		return
	var evidence = get_tree().get_nodes_in_group("fisk_evidence")[0]
	if not evidence.collect() or not evidence.is_collected() or evidence.collect():
		_fail("Evidence must be collectible exactly once.")
		return
	print("FISK SECURITY TEST PASSED: four enemy roles, distinct armor, shared combat API, three scanning cameras, three evidence objects and web disable.")
	get_tree().quit(0)

func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
