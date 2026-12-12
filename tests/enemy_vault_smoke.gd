extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const ThugScene := preload("res://scenes/thug.tscn")
const ThrowablePropScript := preload("res://scripts/throwable_prop.gd")
const EnemyVault := preload("res://scripts/enemy_vault.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var main := MainScene.instantiate()
	root.add_child(main)
	await process_frame
	await physics_frame

	var obstacles := get_nodes_in_group("climbable_obstacles")
	var names: Array[String] = []
	for obstacle in obstacles:
		names.append(String(obstacle.name))
	names.sort()
	if names != ["DumpsterPlatform", "TaxiPlatform"]:
		push_error("Expected only taxi and dumpster as vault obstacles. Found: %s" % str(names))
		quit(1)
		return

	var player := Node2D.new()
	player.name = "VaultTestTarget"
	main.add_child(player)

	var thug := ThugScene.instantiate()
	main.add_child(thug)
	thug.global_position = Vector2(650.0, 580.0)
	player.global_position = Vector2(1250.0, 580.0)
	await physics_frame
	var taxi_path: Dictionary = EnemyVault.find_vault_path(thug, player, 1)
	if taxi_path.is_empty() or String(taxi_path.get("end", Vector2.ZERO)) == "":
		push_error("Taxi vault path was not found.")
		quit(1)
		return

	thug.global_position = Vector2(1200.0, 580.0)
	player.global_position = Vector2(1780.0, 580.0)
	await physics_frame
	var dumpster_path: Dictionary = EnemyVault.find_vault_path(thug, player, 1)
	if dumpster_path.is_empty():
		push_error("Dumpster vault path was not found.")
		quit(1)
		return

	var trash_can := ThrowablePropScript.new()
	trash_can.setup(Vector2(640.0, 580.0), "trash_can", main)
	main.add_child(trash_can)
	var crate := ThrowablePropScript.new()
	crate.setup(Vector2(1160.0, 580.0), "crate", main)
	main.add_child(crate)
	await process_frame
	if trash_can.is_in_group("climbable_obstacles") or crate.is_in_group("climbable_obstacles"):
		push_error("A decorative throwable prop was incorrectly registered as a vault obstacle.")
		quit(1)
		return

	print("ENEMY VAULT TEST PASSED: taxi and dumpster detected; trash can and crate excluded.")
	quit(0)
