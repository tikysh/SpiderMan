extends RefCounted

const ALLOWED_OBSTACLE_NAMES := ["TaxiPlatform", "DumpsterPlatform"]

static func is_supported_obstacle(obstacle: Node2D) -> bool:
	if not is_instance_valid(obstacle):
		return false
	return obstacle.is_in_group("climbable_obstacles") and ALLOWED_OBSTACLE_NAMES.has(String(obstacle.name))


static func find_vault_path(
	actor: CharacterBody2D,
	target: Node2D,
	direction: int,
	forced_obstacle: Node2D = null,
	ray_length: float = 380.0,
	min_travel: float = 48.0,
	max_travel: float = 520.0,
	landing_margin: float = 20.0
) -> Dictionary:
	if not is_instance_valid(actor) or not is_instance_valid(target) or direction == 0:
		return {}

	var actor_half_width: float = 20.0
	var actor_half_height: float = 43.0
	var actor_center_y: float = actor.global_position.y
	var actor_shape := actor.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if actor_shape != null and actor_shape.shape is RectangleShape2D:
		var actor_rect := actor_shape.shape as RectangleShape2D
		actor_half_width = actor_rect.size.x * 0.5
		actor_half_height = actor_rect.size.y * 0.5
		actor_center_y = actor_shape.global_position.y

	var target_distance: float = (target.global_position.x - actor.global_position.x) * float(direction)
	if target_distance <= 0.0:
		return {}

	var candidates: Array = []
	if is_instance_valid(forced_obstacle):
		if is_supported_obstacle(forced_obstacle):
			candidates.append(forced_obstacle)
	else:
		for candidate in actor.get_tree().get_nodes_in_group("climbable_obstacles"):
			if candidate is Node2D and is_supported_obstacle(candidate as Node2D):
				candidates.append(candidate)

	var best_shape: CollisionShape2D = null
	var best_near_edge: float = INF
	var best_half_width: float = 0.0
	var best_half_height: float = 0.0
	var actor_top: float = actor_center_y - actor_half_height
	var actor_bottom: float = actor_center_y + actor_half_height

	for candidate in candidates:
		var obstacle := candidate as Node2D
		var obstacle_shape: CollisionShape2D = null
		for child in obstacle.get_children():
			if child is CollisionShape2D:
				obstacle_shape = child as CollisionShape2D
				break
		if obstacle_shape == null or obstacle_shape.disabled or obstacle_shape.shape == null:
			continue

		var half_width: float = 0.0
		var half_height: float = 0.0
		if obstacle_shape.shape is RectangleShape2D:
			var rect_shape := obstacle_shape.shape as RectangleShape2D
			half_width = rect_shape.size.x * 0.5
			half_height = rect_shape.size.y * 0.5
		elif obstacle_shape.shape is CircleShape2D:
			var circle_shape := obstacle_shape.shape as CircleShape2D
			half_width = circle_shape.radius
			half_height = circle_shape.radius
		else:
			continue

		var near_edge: float = (obstacle_shape.global_position.x - actor.global_position.x) * float(direction) - half_width
		var far_edge: float = near_edge + half_width * 2.0
		# Ignore obstacles that are behind the enemy or much too far away.
		if far_edge < -actor_half_width - 20.0 or near_edge > ray_length:
			continue

		# Proactive scan: the player must be at/past the obstacle's near side.
		# Collision-triggered scan: the body has already hit this exact obstacle,
		# so do not require the player to be beyond the far edge.
		if not is_instance_valid(forced_obstacle) and target_distance < near_edge - actor_half_width:
			continue

		var obstacle_top: float = obstacle_shape.global_position.y - half_height
		var obstacle_bottom: float = obstacle_shape.global_position.y + half_height
		if obstacle_bottom < actor_top + 8.0 or obstacle_top > actor_bottom - 8.0:
			continue

		if near_edge < best_near_edge:
			best_near_edge = near_edge
			best_shape = obstacle_shape
			best_half_width = half_width
			best_half_height = half_height

	if best_shape == null:
		return {}

	var landing_x: float = best_shape.global_position.x + float(direction) * (best_half_width + actor_half_width + landing_margin)
	var travel: float = absf(landing_x - actor.global_position.x)
	if travel < min_travel or travel > max_travel:
		return {}

	# The artwork has a roof/lid higher than the lower side collision box.
	# This apex comfortably clears the taxi roof and dumpster lid.
	var vault_height: float = maxf(158.0, best_half_height * 1.2 + 90.0)
	return {
		"start": actor.global_position,
		"end": Vector2(landing_x, actor.global_position.y),
		"distance": travel,
		"height": vault_height,
	}
