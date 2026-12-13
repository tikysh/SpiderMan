extends Node

const SpiderManScene := preload("res://scenes/spider_man.tscn")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var player := SpiderManScene.instantiate()
	add_child(player)
	await get_tree().process_frame
	player.set_symbiote_mode(true)

	for _i in range(7):
		player._register_combo_hit(1)
	if player.symbiote_rage < 70.0:
		_fail("Symbiote combat hits should build the rage meter.")
		return
	if player.get_symbiote_attack_multiplier() < 1.2:
		_fail("High symbiote rage should increase outgoing damage.")
		return
	if player.get_symbiote_incoming_multiplier() < 1.15:
		_fail("High symbiote rage should also increase incoming damage.")
		return

	player._invuln_timer = 0.0
	var hp_before: int = player.hp
	player.take_damage(10, Vector2.ZERO)
	if player.hp != hp_before - 12:
		_fail("High rage should make Spider-Man more vulnerable when his shield is not active.")
		return

	player.symbiote_rage = 90.0
	player._add_symbiote_rage(15.0)
	if player.symbiote_overdrive_timer <= 0.0 or player.get_symbiote_attack_multiplier() < 1.4:
		_fail("Filling the rage meter should trigger a short overdrive burst.")
		return

	player._hit_combo_expire = 0.0
	var rage_before: float = player.symbiote_rage
	player._update_symbiote_rage(4.0)
	if player.symbiote_rage >= rage_before:
		_fail("Symbiote rage should cool down after combat.")
		return

	print("SYMBIOTE RAGE TEST PASSED: hit buildup, damage trade-off, overdrive and cooldown.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
