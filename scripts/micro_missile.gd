extends Node2D

const ComicPopupScript := preload("res://scripts/comic_popup.gd")
const HitBurstScript := preload("res://scripts/hit_burst.gd")

var direction: Vector2 = Vector2.RIGHT
var speed: float = 820.0
var max_distance: float = 720.0
var owner_node: Node2D = null
var _traveled: float = 0.0


func setup(start_pos: Vector2, dir: Vector2, shooter: Node2D) -> void:
	global_position = start_pos
	direction = dir.normalized()
	owner_node = shooter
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
			_explode(hc)
			return

	if _traveled >= max_distance or global_position.x < 30.0 or global_position.x > 2170.0:
		_explode(global_position)


func _explode(pos: Vector2) -> void:
	SoundFX.play_sfx("boom")
	if owner_node and owner_node.main_scene:
		owner_node.main_scene.add_shake(10.0)
		owner_node.main_scene.trigger_hit_stop(0.045)

	var burst := HitBurstScript.new()
	burst.setup(pos, Color(1.0, 0.5, 0.12), 56.0)
	get_parent().add_child(burst)

	var pop := ComicPopupScript.new()
	pop.setup(pos + Vector2(0, -28), "BOOM!", Color(1.0, 0.45, 0.15), false, 0.75)
	get_parent().add_child(pop)

	var dsign := 1.0 if direction.x >= 0.0 else -1.0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.is_dead:
			continue
		var ec: Vector2 = enemy.global_position + Vector2(0, -40)
		if pos.distance_to(ec) <= (140.0 if is_instance_valid(owner_node) and str(owner_node.get("hero_id")) == "iron_man" and GameProgress.has_skill("stark_missile_payload") else 115.0):
			var missile_damage := 52.0 if is_instance_valid(owner_node) and str(owner_node.get("hero_id")) == "iron_man" and GameProgress.has_skill("stark_missile_payload") else 38.0
			if is_instance_valid(owner_node) and owner_node.has_method("get_focus_damage_multiplier"):
				missile_damage *= float(owner_node.call("get_focus_damage_multiplier"))
			enemy.take_hit(int(round(missile_damage)), Vector2(dsign * 430.0, -320.0), true)
			if owner_node and owner_node.has_method("on_ranged_hit"):
				owner_node.on_ranged_hit("missile_hit")

	queue_free()


func _draw() -> void:
	var d := direction
	var n := Vector2(-d.y, d.x)
	var nose := d * 12.0
	var back := -d * 10.0
	var pts := PackedVector2Array([nose, back + n * 5.0, back - n * 5.0])
	draw_polygon(pts, PackedColorArray([Color(0.88, 0.2, 0.2)]))
	draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[0]]), Color.BLACK, 2.5)
	draw_circle(back - d * 4.0, 5.0, Color(1.0, 0.8, 0.2))
