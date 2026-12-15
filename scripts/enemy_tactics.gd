extends RefCounted

# Keeps the street encounter readable: only a small number of close-range
# attackers commit at once, while the rest spread around the player's position.
static func can_start_melee_attack(
	attacker: Node2D,
	target: Node2D,
	max_active: int = 2,
	radius: float = 330.0
) -> bool:
	if not is_instance_valid(attacker) or not is_instance_valid(target):
		return false
	var active_count := 0
	for enemy in attacker.get_tree().get_nodes_in_group("enemies"):
		if enemy == attacker or not is_instance_valid(enemy) or enemy.is_queued_for_deletion():
			continue
		if enemy.get("is_dead") != null and bool(enemy.get("is_dead")):
			continue
		if not enemy.has_method("is_committing_attack"):
			continue
		if str(enemy.get("combat_role")) == "ranged":
			continue
		if not enemy.is_committing_attack():
			continue
		if enemy.global_position.distance_to(target.global_position) <= radius:
			active_count += 1
	return active_count < max_active


static func can_start_ranged_attack(
	attacker: Node2D,
	target: Node2D,
	max_active: int = 1,
	radius: float = 620.0
) -> bool:
	if not is_instance_valid(attacker) or not is_instance_valid(target):
		return false
	var active_count := 0
	for enemy in attacker.get_tree().get_nodes_in_group("enemies"):
		if enemy == attacker or not is_instance_valid(enemy) or enemy.is_queued_for_deletion():
			continue
		if not enemy.has_method("is_committing_attack"):
			continue
		if str(enemy.get("combat_role")) != "ranged":
			continue
		if not enemy.is_committing_attack():
			continue
		if enemy.global_position.distance_to(target.global_position) <= radius:
			active_count += 1
	return active_count < max_active


static func get_staging_x(attacker: Node2D, target: Node2D, desired_distance: float = 150.0) -> float:
	if not is_instance_valid(attacker) or not is_instance_valid(target):
		return 0.0
	var left_count := 0
	var right_count := 0
	for enemy in attacker.get_tree().get_nodes_in_group("enemies"):
		if enemy == attacker or not is_instance_valid(enemy) or enemy.is_queued_for_deletion():
			continue
		if enemy.get("is_dead") != null and bool(enemy.get("is_dead")):
			continue
		var dx: float = enemy.global_position.x - target.global_position.x
		if absf(dx) > 280.0:
			continue
		if dx < -24.0:
			left_count += 1
		elif dx > 24.0:
			right_count += 1
	var current_side := -1.0 if attacker.global_position.x < target.global_position.x else 1.0
	var chosen_side := current_side
	if left_count > right_count:
		chosen_side = 1.0
	elif right_count > left_count:
		chosen_side = -1.0
	var same_side_count := left_count if chosen_side < 0.0 else right_count
	var spacing := desired_distance + minf(float(same_side_count) * 34.0, 102.0)
	return target.global_position.x + chosen_side * spacing
