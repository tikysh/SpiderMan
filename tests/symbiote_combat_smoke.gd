extends Node

const SpiderManScene := preload("res://scenes/spider_man.tscn")
const ThugScene := preload("res://scenes/thug.tscn")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var player := SpiderManScene.instantiate()
	add_child(player)
	await get_tree().process_frame
	player.global_position = Vector2(400.0,580.0)
	player.facing = 1
	player.set_symbiote_mode(true)
	if not player.symbiote_suit:
		_fail("Black suit mode should activate on the playable Spider-Man.")
		return

	var hp_before: int = player.hp
	player._symbiote_shield_extend = 1.0
	player.take_damage(20,Vector2.ZERO)
	if hp_before-player.hp != 8:
		_fail("Held symbiote shield should reduce 20 incoming damage to 8.")
		return

	player._invuln_timer = 0.0
	player._symbiote_shield_extend = 0.0
	var thug := ThugScene.instantiate()
	thug.global_position = Vector2(580.0,580.0)
	add_child(thug)
	await get_tree().process_frame
	thug.set_physics_process(false)
	var enemy_hp: int = thug.hp
	thug.apply_web(2.8,true)
	if not thug._symbiote_webbed or not thug.is_webbed():
		_fail("Black suit webbing should mark the target with the symbiote web visual state.")
		return
	thug.apply_web(2.8,false)
	if thug._symbiote_webbed:
		_fail("Regular webbing must restore the normal white web visual state.")
		return
	thug.apply_web(2.8,true)
	player._perform_symbiote_tendril()
	if player._tendril_target != thug or player._tendril_timer <= 0.0:
		_fail("Symbiote tendril should acquire an enemy in front of Spider-Man.")
	var tendril_root: Vector2 = player._symbiote_tendril_root_local()
	if absf(tendril_root.x) > 10.0 or tendril_root.y > -60.0:
		_fail("Symbiote tendril must originate from inside Spider-Man's shoulder/chest.")
		return
	player._update_timers(0.31)
	if thug.hp != enemy_hp-38:
		_fail("Symbiote tendril should hit for 38 damage during its extension animation.")
		return

	print("SYMBIOTE COMBAT TEST PASSED: black suit activation, shield mitigation and animated 38-damage tendril hit.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
