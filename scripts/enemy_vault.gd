extends RefCounted

static func find_vault_path(
	actor: CharacterBody2D,
	target: Node2D,
	direction: int,
	ray_length: float = 320.0,
	min_target_distance: float = 36.0,
	min_travel: float = 56.0,
	max_travel: float = 480.0,
	landing_margin: float = 14.0
) -> Dictionary:
	if not is_instance_valid(actor) or not is_instance_valid(target) or direction == 0:
		return {}

	# The previous ray began only five pixels from the enemy origin. Since the
	# enemy is 40-56 px wide, it was already inside a blocking vehicle by the
	# time it tried to detect it. Start just behind the enemy's trailing edge.
	var actor_half_width: float = 20.0
	var actor_shape := actor.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if actor_shape != null and actor_shape.shape is RectangleShape2D:
		var actor_rect := actor_shape.shape as RectangleShape2D
		actor_half_width = actor_rect.size.x * 0.5

	var target_distance: float = (target.global_position.x - actor.global_position.x) * float(direction)
	if target_distance < min_target_distance:
		return {}

	var ray_origin := actor.global_position - Vector2(float(direction) * (actor_half_width + 4.0), 0.0)
	var ray_from := ray_origin + Vector2(0.0, -25.0)
	var ray_to := ray_from + Vector2(float(direction) * ray_length, 0.0)
	var query := PhysicsRayQueryParameters2D.create(ray_from, ray_to, 8)
	query.exclude = [actor.get_rid()]
	query.collide_with_bodies = true
	query.collide_with_areas = false

	var hit: Dictionary = actor.get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return {}

	var obstacle := hit.get("collider") as Node2D
	if obstacle == null or not obstacle.is_in_group("climbable_obstacles"):
		return {}

	var obstacle_shape: CollisionShape2D = null
	for child in obstacle.get_children():
		if child is CollisionShape2D:
			obstacle_shape = child as CollisionShape2D
			break
	if obstacle_shape == null or obstacle_shape.disabled or obstacle_shape.shape == null:
		return {}

	var half_width: float = 32.0
	var obstacle_height: float = 56.0
	if obstacle_shape.shape is RectangleShape2D:
		var rect_shape := obstacle_shape.shape as RectangleShape2D
		half_width = rect_shape.size.x * 0.5
		obstacle_height = rect_shape.size.y
	elif obstacle_shape.shape is CircleShape2D:
		var circle_shape := obstacle_shape.shape as CircleShape2D
		half_width = circle_shape.radius
		obstacle_height = circle_shape.radius * 2.0

	# Land beyond both the obstacle and the enemy's own collision width.
	var landing_x: float = obstacle_shape.global_position.x + float(direction) * (half_width + actor_half_width + landing_margin)
	var travel: float = absf(landing_x - actor.global_position.x)
	if travel < min_travel or travel > max_travel:
		return {}

	return {
		"start": actor.global_position,
		"end": Vector2(landing_x, actor.global_position.y),
		"distance": travel,
		"height": maxf(118.0, obstacle_height + 68.0),
	}
