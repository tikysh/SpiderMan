extends RefCounted

# Only level-authored physical obstacles belong to this group:
# TaxiPlatform and DumpsterPlatform. Small throwable props are deliberately excluded.
static func find_vault_path(
	actor: CharacterBody2D,
	target: Node2D,
	direction: int,
	ray_length: float = 380.0,
	min_target_distance: float = 36.0,
	min_travel: float = 48.0,
	max_travel: float = 520.0,
	landing_margin: float = 18.0
) -> Dictionary:
	if not is_instance_valid(actor) or not is_instance_valid(target) or direction == 0:
		return {}

	var actor_half_width: float = 20.0
	var actor_half_height: float = 43.0
	var actor_shape := actor.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if actor_shape != null and actor_shape.shape is RectangleShape2D:
		var actor_rect := actor_shape.shape as RectangleShape2D
		actor_half_width = actor_rect.size.x * 0.5
		actor_half_height = actor_rect.size.y * 0.5

	var target_distance: float = (target.global_position.x - actor.global_position.x) * float(direction)
	if target_distance < min_target_distance:
		return {}

	var best_shape: CollisionShape2D = null
	var best_near_edge: float = INF
	var best_half_width: float = 0.0
	var best_half_height: float = 0.0

	# Read the actual authored collision shapes directly. This avoids raycasts
	# that start inside a vehicle or get blocked by unrelated decorative props.
	for candidate in actor.get_tree().get_nodes_in_group("climbable_obstacles"):
		if not is_instance_valid(candidate) or not (candidate is Node2D):
			continue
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
		# It must be in front of the enemy, near enough, and between enemy and target.
		if far_edge < -actor_half_width - 8.0 or near_edge > ray_length:
			continue
		if target_distance < far_edge - 8.0:
			continue

		# Ignore props whose collider does not rise into the character's body.
		var obstacle_top: float = obstacle_shape.global_position.y - half_height
		var obstacle_bottom: float = obstacle_shape.global_position.y + half_height
		var enemy_body_top: float = actor.global_position.y - actor_half_height
		if obstacle_bottom < enemy_body_top + 8.0 or obstacle_top > actor.global_position.y + 4.0:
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

	# Clear the drawn taxi roof / dumpster lid, not merely the lower collision box.
	var vault_height: float = maxf(150.0, best_half_height * 2.0 + 92.0)
	return {
		"start": actor.global_position,
		"end": Vector2(landing_x, actor.global_position.y),
		"distance": travel,
		"height": vault_height,
	}
