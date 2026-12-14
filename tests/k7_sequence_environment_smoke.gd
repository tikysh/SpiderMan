extends Node

const EnvironmentScene := preload("res://scenes/k7_sequence_environment.tscn")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var environment := EnvironmentScene.instantiate() as Node2D
	add_child(environment)
	await get_tree().process_frame

	if environment.get("mode") != "arena":
		_fail("The K-7 environment must start in its dedicated arena mode.")
		return
	for node_name in ["K7Floor", "K7LeftBoundary", "K7RightBoundary"]:
		var body := environment.get_node_or_null(node_name) as StaticBody2D
		if body == null:
			_fail("Missing world collision body: " + node_name)
			return
		var shape_node := body.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if shape_node == null or not shape_node.shape is RectangleShape2D:
			_fail("K-7 world boundary must use an actual rectangular collision shape: " + node_name)
			return
	if (environment.get_node("K7Floor/CollisionShape2D").shape as RectangleShape2D).size.x < 1200.0:
		_fail("The arena floor must span the full playable room.")
		return

	environment.call("set_mode", "chase")
	if environment.get("mode") != "chase":
		_fail("The dedicated K-7 environment must expose a static corridor mode.")
		return
	environment.call("set_mode", "nightmare")
	if environment.get("mode") != "nightmare":
		_fail("The boss arena must transition to its symbiote-overrun third-phase dressing.")
		return

	environment.queue_free()
	await get_tree().process_frame
	print("K7 WORLD-SPACE TEST PASSED: fixed corridor, dedicated resonance arena, floor and side-boundary collisions, and nightmare overgrowth mode.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
