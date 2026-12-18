extends Node

const MainScene := preload("res://scenes/main.tscn")
const PedestrianScene := preload("res://scenes/pedestrian.tscn")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var main = MainScene.instantiate()
	add_child(main)
	await get_tree().process_frame
	main._start_with_hero("spider_man")
	await get_tree().process_frame
	main._activate_open_world()

	var manager = main._pedestrian_manager
	if manager == null:
		_fail("Main must keep the existing PedestrianManager for the Daily Bugle audience.")
		return
	manager._player = main.player
	manager._pedestrians.clear()

	for index in range(4):
		var passerby = PedestrianScene.instantiate()
		manager.add_child(passerby)
		passerby.configure(900 + index, Vector2(760.0 + float(index) * 80.0, 574.0), Vector2(700.0, 1080.0))
		manager._pedestrians.append(passerby)

	main.player.global_position = Vector2(880.0, 580.0)
	manager._update_billboard_audience()
	if manager.get_billboard_audience_count() != 4:
		_fail("Four existing passersby should stop in front of the Daily Bugle facade.")
		return
	for passerby in manager.get_active_pedestrians():
		if not passerby.is_watching_daily_bugle() or passerby.get_behaviour_name() != "WATCH_BUGLE":
			_fail("Daily Bugle viewers must use the dedicated watch state instead of a generic idle pose.")
			return
		var expected_direction := signf(880.0 - passerby.global_position.x)
		if passerby._direction != expected_direction:
			_fail("Passersby must visibly turn toward the broadcast from either side of the screen.")
			return
		if passerby is CollisionObject2D:
			_fail("The audience must remain non-blocking and use canonical Node2D pedestrian models.")
			return

	main.player.global_position = Vector2(2800.0, 580.0)
	manager._update_billboard_audience()
	if manager.get_billboard_audience_count() != 0:
		_fail("Passersby must resume their walk after the player leaves the broadcast area.")
		return

	main.queue_free()
	await get_tree().process_frame
	print("DAILY BUGLE AUDIENCE TEST PASSED: four canonical pedestrians stop, face the screen, do not block movement, then resume walking.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
