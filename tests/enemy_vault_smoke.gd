extends Node

const MainScene := preload("res://scenes/main.tscn")
const ThugScene := preload("res://scenes/thug.tscn")
const ThrowablePropScript := preload("res://scripts/throwable_prop.gd")
const EnemyVault := preload("res://scripts/enemy_vault.gd")


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var main := MainScene.instantiate()
	add_child(main)

	var taxi := main.get_node_or_null("TaxiPlatform") as Node2D
	var dumpster := main.get_node_or_null("DumpsterPlatform") as Node2D
	if taxi == null or dumpster == null:
		push_error("Main scene must contain TaxiPlatform and DumpsterPlatform.")
		get_tree().quit(1)
		return
	if not EnemyVault.is_supported_obstacle(taxi) or not EnemyVault.is_supported_obstacle(dumpster):
		push_error("Taxi and dumpster must be the only supported obstacle names.")
		get_tree().quit(1)
		return
	var registered_obstacles := get_tree().get_nodes_in_group("climbable_obstacles")
	var registered_names: Array[String] = []
	for obstacle in registered_obstacles:
		registered_names.append(String(obstacle.name))
	registered_names.sort()
	if registered_names != ["DumpsterPlatform", "TaxiPlatform"]:
		push_error("Only taxi and dumpster should be registered as climbable obstacles: %s" % str(registered_names))
		get_tree().quit(1)
		return

	var player := Node2D.new()
	player.name = "VaultTestTarget"
	main.add_child(player)

	var thug := ThugScene.instantiate()
	main.add_child(thug)
	thug.global_position = Vector2(650.0, 580.0)
	player.global_position = Vector2(1250.0, 580.0)

	var taxi_path: Dictionary = EnemyVault.find_vault_path(thug, player, 1)
	if taxi_path.is_empty():
		push_error("Taxi vault path was not found.")
		get_tree().quit(1)
		return

	var collision_taxi_path: Dictionary = EnemyVault.find_vault_path(thug, player, 1, taxi)
	if collision_taxi_path.is_empty():
		push_error("Collision-triggered taxi vault path was not found.")
		get_tree().quit(1)
		return

	thug.global_position = Vector2(1200.0, 580.0)
	player.global_position = Vector2(1780.0, 580.0)
	var dumpster_path: Dictionary = EnemyVault.find_vault_path(thug, player, 1)
	if dumpster_path.is_empty():
		push_error("Dumpster vault path was not found.")
		get_tree().quit(1)
		return

	var trash_can := ThrowablePropScript.new()
	trash_can.setup(Vector2(640.0, 580.0), "trash_can", main)
	main.add_child(trash_can)
	var crate := ThrowablePropScript.new()
	crate.setup(Vector2(1160.0, 580.0), "crate", main)
	main.add_child(crate)

	if EnemyVault.is_supported_obstacle(trash_can) or EnemyVault.is_supported_obstacle(crate):
		push_error("A decorative throwable prop passed the obstacle allow-list.")
		get_tree().quit(1)
		return

	print("ENEMY VAULT TEST PASSED: taxi + dumpster are supported; trash can + crate are excluded.")
	get_tree().quit(0)
