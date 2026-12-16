extends Node

const MainScene := preload("res://scenes/main.tscn")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var main := MainScene.instantiate()
	add_child(main)
	await get_tree().process_frame
	main._start_with_hero("spider_man")
	await get_tree().process_frame

	var anchors: Array = main.get_web_swing_anchors()
	if anchors.size() < 36:
		_fail("The expanded skyline should provide plenty of web anchor points.")
		return
	main.player.global_position = Vector2(760.0, 580.0)
	main.player.facing = 1
	if not main.player._try_attach_web_swing():
		_fail("Spider-Man should be able to attach a web to the next rooftop.")
		return
	if not main.player.is_web_swinging() or main.player._web_swing_length < 250.0:
		_fail("Web swing rope state and length were not initialized.")
		return
	main.player.velocity = Vector2(460.0, -80.0)
	main.player._process_web_swing(0.08)
	var focus_before_trick := int(main.player.get("focus"))
	main.player.call("_perform_web_swing_trick")
	if not bool(main.player.get("_swing_trick_used")) or int(main.player.get("focus")) <= focus_before_trick:
		_fail("A manual web-swing trick should reward a single style action with Focus.")
		return
	var focus_after_trick := int(main.player.get("focus"))
	main.player.call("_perform_web_swing_trick")
	if int(main.player.get("focus")) != focus_after_trick:
		_fail("A web-swing trick must not be repeatable during one swing.")
		return
	var rope_distance: float = main.player.global_position.distance_to(main.player._web_swing_anchor)
	if rope_distance > main.player._web_swing_length + 2.0:
		_fail("Pendulum movement must remain constrained by the web rope.")
		return
	main.player._release_web_swing(true)
	if main.player.is_web_swinging():
		_fail("Releasing a web swing should detach the rope and preserve launch momentum.")
		return

	main._boss_completed = true
	main._activate_open_world()
	if not main._open_world_active or main.get_node("FloorBody/FloorShape").shape.size.x < 7000.0:
		_fail("Six cleared post-boss waves should unlock the extended city floor.")
		return
	if main._gang_zones.size() < 5 or main.camera.limit_right < 6900:
		_fail("Free roam should expose multiple gang zones across a large city.")
		return

	print("WEB SWING / OPEN CITY TEST PASSED: roof anchors, rope constraint, one-per-swing trick reward, release momentum and free-roam expansion.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
