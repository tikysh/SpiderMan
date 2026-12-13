extends Node

const SpiderManScene := preload("res://scenes/spider_man.tscn")
const VenomBossScene := preload("res://scenes/venom_boss.tscn")

var _escape_count := 0


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var player := SpiderManScene.instantiate() as CharacterBody2D
	add_child(player)
	await get_tree().process_frame
	var boss := VenomBossScene.instantiate() as CharacterBody2D
	boss.global_position = Vector2(460.0, 580.0)
	boss.target_player = player
	boss.escaped.connect(_on_boss_escaped)
	add_child(boss)
	await get_tree().process_frame

	if not boss.is_in_group("enemies") or boss.hp != boss.max_hp or boss.max_hp != 440:
		_fail("Venom should load as a normal, full-health enemy with a dedicated boss health value.")
		return
	if boss.is_winding_up():
		_fail("Venom should not start with a fake attack telegraph before approaching.")
		return

	var initial_hp: int = boss.hp
	boss.take_hit(100, Vector2.ZERO, false)
	if boss.hp != initial_hp - 58:
		_fail("Unprepared hits should be visibly resisted by Venom's symbiote armor.")
		return
	boss.state = boss.State.TELEGRAPH_TENDRIL
	if not boss.is_winding_up():
		_fail("Venom should expose a readable pre-attack tell before a tendril strike.")
		return
	boss.apply_web(1.6)
	var webbed_hp: int = boss.hp
	if not boss.is_webbed() or boss._exposed_timer <= 0.0:
		_fail("Web impact should apply a readable control/exposure state.")
		return
	boss.take_hit(100, Vector2.ZERO, false)
	if boss.hp != webbed_hp - 138:
		_fail("A webbed Venom should take bonus damage during the opening.")
		return
	boss.apply_web(1.6)
	boss.take_hit(15, Vector2.ZERO, true)
	if not boss._phase_two:
		_fail("The boss should enter its faster, angrier second phase at half health.")
		return
	boss.take_hit(10000, Vector2.ZERO, true)
	if not boss.is_dead or boss.state != boss.State.RETREAT:
		_fail("Zero health should trigger a dramatic escape rather than a kill flag.")
		return
	boss._process(1.30)
	if _escape_count != 1:
		_fail("The retreat should emit its escape handoff once.")
		return
	print("VENOM BOSS TEST PASSED: resistance, web vulnerability, rage phase and non-lethal escape.")
	get_tree().quit(0)


func _on_boss_escaped(_boss: CharacterBody2D) -> void:
	_escape_count += 1


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
