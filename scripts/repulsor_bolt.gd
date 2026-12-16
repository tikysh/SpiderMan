extends Node2D

const ComicPopupScript := preload("res://scripts/comic_popup.gd")
const HitBurstScript := preload("res://scripts/hit_burst.gd")

var direction: Vector2 = Vector2.RIGHT
var speed: float = 1220.0
var max_distance: float = 760.0
var damage: int = 24
var owner_node: Node2D = null
var _traveled: float = 0.0


func setup(start_pos: Vector2, dir: Vector2, shooter: Node2D) -> void:
	global_position = start_pos
	direction = dir.normalized()
	owner_node = shooter
	if is_instance_valid(shooter) and str(shooter.get("hero_id")) == "iron_man" and GameProgress.has_skill("stark_repulsor_focus"):
		damage = 31
	z_index = 22


func _process(delta: float) -> void:
	var step := speed * delta
	global_position += direction * step
	_traveled += step
	queue_redraw()

	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.is_dead:
			continue
		var hc: Vector2 = enemy.global_position + Vector2(0, -40)
		if global_position.distance_to(hc) <= 44.0:
			var hit_damage := float(damage)
			if is_instance_valid(owner_node) and owner_node.has_method("get_focus_damage_multiplier"):
				hit_damage *= float(owner_node.call("get_focus_damage_multiplier"))
			enemy.take_hit(int(round(hit_damage)), Vector2(signf(direction.x) * 280.0, -140.0), false)
			var burst := HitBurstScript.new()
			burst.setup(hc, Color(0.35, 0.95, 1.0), 32.0)
			get_parent().add_child(burst)
			var pop := ComicPopupScript.new()
			pop.setup(hc + Vector2(0, -28), "ZAP!", Color(0.4, 0.95, 1.0), false, 0.55)
			get_parent().add_child(pop)
			if owner_node and owner_node.has_method("on_ranged_hit"):
				owner_node.on_ranged_hit("repulsor_hit")
			queue_free()
			return

	if _traveled >= max_distance:
		queue_free()


func _draw() -> void:
	var tail := -direction * 26.0
	draw_line(tail, Vector2.ZERO, Color.BLACK, 11.0)
	draw_line(tail, Vector2.ZERO, Color(0.25, 0.9, 1.0), 7.0)
	draw_circle(Vector2.ZERO, 9.0, Color.BLACK)
	draw_circle(Vector2.ZERO, 6.0, Color(0.75, 0.98, 1.0))
