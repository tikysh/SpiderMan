extends Node2D

const ComicPopupScript := preload("res://scripts/comic_popup.gd")
const HitBurstScript := preload("res://scripts/hit_burst.gd")

var direction: Vector2 = Vector2.RIGHT
var speed: float = 1100.0
var max_distance: float = 700.0
var origin_pos: Vector2 = Vector2.ZERO
var owner_node: Node2D = null
var gadget_style_id := ""

var _traveled: float = 0.0


func setup(start_pos: Vector2, dir: Vector2, shooter: Node2D, style_id: String = "") -> void:
	global_position = start_pos
	origin_pos = start_pos
	direction = dir.normalized()
	owner_node = shooter
	gadget_style_id = style_id
	z_index = 20


func _process(delta: float) -> void:
	var step := speed * delta
	global_position += direction * step
	_traveled += step
	queue_redraw()

	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.is_dead:
			continue
		var hit_center: Vector2 = enemy.global_position + Vector2(0, -40)
		if global_position.distance_to(hit_center) <= 42.0:
			var symbiote_web := is_instance_valid(owner_node) and bool(owner_node.get("symbiote_suit"))
			var web_duration := 2.8
			if is_instance_valid(owner_node) and owner_node.has_method("get_web_shot_duration"):
				web_duration = float(owner_node.call("get_web_shot_duration")) + 0.9
			enemy.apply_web(web_duration, symbiote_web)
			var burst_color := Color(0.5, 0.58, 0.68) if symbiote_web else Color.WHITE
			var burst := HitBurstScript.new()
			burst.setup(hit_center, burst_color, 26.0)
			get_parent().add_child(burst)
			if not gadget_style_id.is_empty() and is_instance_valid(owner_node) and owner_node.has_method("on_gadget_hit"):
				owner_node.call("on_gadget_hit", gadget_style_id, enemy)
			elif owner_node and owner_node.has_method("on_web_hit"):
				owner_node.on_web_hit(enemy)
			queue_free()
			return

	if _traveled >= max_distance:
		queue_free()


func _draw() -> void:
	var local_origin := to_local(origin_pos)
	var symbiote_web := is_instance_valid(owner_node) and bool(owner_node.get("symbiote_suit"))
	if symbiote_web:
		draw_line(local_origin, Vector2.ZERO, Color(0.78, 0.84, 0.92, 0.88), 4.0)
		draw_line(local_origin, Vector2.ZERO, Color(0.012, 0.018, 0.028), 2.4)
		draw_circle(Vector2.ZERO, 9.0, Color(0.78, 0.84, 0.92))
		draw_circle(Vector2.ZERO, 6.5, Color(0.012, 0.018, 0.028))
	else:
		draw_line(local_origin, Vector2.ZERO, Color(1, 1, 1, 0.85), 3.0)
		draw_circle(Vector2.ZERO, 9.0, Color.BLACK)
		draw_circle(Vector2.ZERO, 6.5, Color.WHITE)
