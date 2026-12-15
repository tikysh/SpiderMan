extends Node

const ScorpionScene := preload("res://scenes/scorpion_boss.tscn")

func _ready() -> void:
	var boss := ScorpionScene.instantiate() as CharacterBody2D
	add_child(boss)
	if not boss.is_in_group("enemies"):
		_fail("Scorpion must be registered as a real world enemy.")
		return
	if boss.hp != 900 or boss.max_hp != 900:
		_fail("Scorpion should start with the expected three-phase health pool.")
		return
	if boss.get_tail_segment_count() != 9:
		_fail("Scorpion's tail must be a segmented articulated appendage.")
		return
	for method_name in ["take_hit", "apply_web", "is_webbed", "is_winding_up"]:
		if not boss.has_method(method_name):
			_fail("Scorpion is missing the player combat interface: %s." % method_name)
			return

	var phase_events: Array[int] = []
	boss.phase_changed.connect(func(value: int): phase_events.append(value))
	var health_events: Array[int] = []
	boss.health_changed.connect(func(value: int, _maximum: int): health_events.append(value))

	boss.take_hit(400, Vector2.ZERO, true)
	if boss.get_phase() != 2 or phase_events != [2]:
		_fail("Scorpion must enter phase two after crossing the first health threshold.")
		return
	boss.apply_web(1.45)
	if not boss.is_webbed() or boss._tail_disabled_timer <= 0.0:
		_fail("A sustained web hit must disable the articulated tail and expose the boss.")
		return
	boss.take_hit(245, Vector2.ZERO, true)
	if boss.get_phase() != 3 or phase_events != [2, 3]:
		_fail("Scorpion must enter its aggressive third phase.")
		return
	if health_events.size() < 2:
		_fail("Boss health changes must be reported to the HUD.")
		return
	if boss.hp <= 0:
		_fail("Scorpion should remain alive until the final phase is completed.")
		return

	var defeated_count := [0]
	boss.defeated.connect(func(_node: CharacterBody2D): defeated_count[0] += 1)
	boss.take_hit(1000, Vector2.ZERO, true)
	if not boss.is_dead or defeated_count[0] != 1:
		_fail("Scorpion must emit one defeat signal when its final health is depleted.")
		return
	print("SCORPION BOSS TEST PASSED: real CharacterBody2D, segmented tail, web counter, three phases, HUD signals and non-lethal defeat.")
	get_tree().quit(0)

func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
