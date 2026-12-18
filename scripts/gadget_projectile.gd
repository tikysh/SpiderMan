extends Node2D

const HitBurstScript := preload("res://scripts/hit_burst.gd")
const ComicPopupScript := preload("res://scripts/comic_popup.gd")

var gadget_id := "web_bomb"
var level := 0
var direction := Vector2.RIGHT
var speed := 610.0
var max_distance := 680.0
var owner_node: Node2D = null
var _traveled := 0.0
var _resolved := false


func setup(start_pos: Vector2, dir: Vector2, shooter: Node2D, selected_id: String, selected_level: int) -> void:
	global_position = start_pos
	direction = dir.normalized()
	rotation = direction.angle()
	owner_node = shooter
	gadget_id = selected_id
	level = clampi(selected_level, 0, 5)
	speed = GameProgress.get_gadget_stat(gadget_id, "speed")
	max_distance = 520.0 if gadget_id == "web_bomb" else GameProgress.get_gadget_stat(gadget_id, "distance")
	z_index = 22


func _process(delta: float) -> void:
	if _resolved:
		return
	if not is_instance_valid(owner_node):
		queue_free()
		return
	var step := speed * delta
	global_position += direction * step
	_traveled += step
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or bool(enemy.get("is_dead")):
			continue
		var center: Vector2 = enemy.global_position + Vector2(0.0, -44.0)
		if global_position.distance_to(center) <= 42.0:
			if gadget_id == "web_bomb":
				_explode(global_position)
			else:
				_hit_impact(enemy, center)
			return
	if _traveled >= max_distance:
		if gadget_id == "web_bomb":
			_explode(global_position)
		else:
			_resolved = true
			queue_free()


func _is_boss(enemy: Node) -> bool:
	var max_hp_value: Variant = enemy.get("max_hp")
	return max_hp_value != null and int(max_hp_value) >= 400


func _damage_multiplier() -> float:
	if is_instance_valid(owner_node) and owner_node.has_method("get_focus_damage_multiplier"):
		return float(owner_node.call("get_focus_damage_multiplier"))
	return 1.0


func _explode(center: Vector2) -> void:
	if _resolved:
		return
	_resolved = true
	var radius := GameProgress.get_gadget_stat("web_bomb", "radius")
	var damage := GameProgress.get_gadget_stat("web_bomb", "damage") * _damage_multiplier()
	var duration := GameProgress.get_gadget_stat("web_bomb", "web_duration")
	var hit_count := 0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or bool(enemy.get("is_dead")):
			continue
		var enemy_center: Vector2 = enemy.global_position + Vector2(0.0, -44.0)
		var distance := center.distance_to(enemy_center)
		if distance > radius:
			continue
		var falloff := 1.0 - clampf(distance / (radius * 1.4), 0.0, 0.22)
		var boss := _is_boss(enemy)
		var final_damage := damage * falloff * (0.48 if boss else 1.0)
		var away := signf(enemy.global_position.x - center.x)
		if is_zero_approx(away):
			away = float(direction.x)
		if enemy.has_method("take_hit"):
			enemy.take_hit(int(round(final_damage)), Vector2(away * 170.0, -185.0), false)
		if enemy.has_method("apply_web"):
			enemy.apply_web(duration * (0.24 if boss else 1.0))
		if owner_node.has_method("on_gadget_hit"):
			owner_node.call("on_gadget_hit", "web_bomb", enemy)
		hit_count += 1
	SoundFX.play_sfx("boom", 0.04)
	var burst := HitBurstScript.new()
	burst.setup(center, Color(0.76, 0.91, 1.0), radius * 0.62)
	get_parent().add_child(burst)
	var popup := ComicPopupScript.new()
	popup.setup(center + Vector2(0.0, -38.0), "WEB BOMB!", Color(0.76, 0.91, 1.0), false, 0.72)
	get_parent().add_child(popup)
	var main_scene: Variant = owner_node.get("main_scene")
	if is_instance_valid(main_scene) and main_scene.has_method("add_shake"):
		main_scene.call("add_shake", 5.5 if hit_count < 2 else 8.0)
	if hit_count > 0 and is_instance_valid(main_scene) and main_scene.has_method("trigger_hit_stop"):
		main_scene.call("trigger_hit_stop", 0.035)
	queue_free()


func _hit_impact(enemy: Node2D, center: Vector2) -> void:
	if _resolved:
		return
	_resolved = true
	var damage := GameProgress.get_gadget_stat("impact_web", "damage") * _damage_multiplier()
	var boss := _is_boss(enemy)
	if boss:
		damage *= 0.70
	var direction_away := 1.0 if direction.x >= 0.0 else -1.0
	if enemy.has_method("take_hit"):
		enemy.take_hit(int(round(damage)), Vector2(direction_away * (720.0 if not boss else 380.0), -310.0), true)
	if enemy.has_method("apply_web"):
		enemy.apply_web(0.45 if boss else 0.9)
	if owner_node.has_method("on_gadget_hit"):
		owner_node.call("on_gadget_hit", "impact_web", enemy)
	var burst := HitBurstScript.new()
	burst.setup(center, Color(0.34, 0.87, 1.0), 48.0)
	get_parent().add_child(burst)
	var popup := ComicPopupScript.new()
	popup.setup(center + Vector2(0.0, -34.0), "IMPACT!", Color(0.34, 0.87, 1.0), false, 0.64)
	get_parent().add_child(popup)
	SoundFX.play_sfx("heavy", 0.04)
	var main_scene: Variant = owner_node.get("main_scene")
	if is_instance_valid(main_scene) and main_scene.has_method("add_shake"):
		main_scene.call("add_shake", 7.5)
	if is_instance_valid(main_scene) and main_scene.has_method("trigger_hit_stop"):
		main_scene.call("trigger_hit_stop", 0.045)
	queue_free()


func _draw() -> void:
	if gadget_id == "web_bomb":
		draw_circle(Vector2.ZERO, 13.0, Color(0.84, 0.91, 1.0))
		draw_arc(Vector2.ZERO, 13.0, 0.0, TAU, 20, Color(0.015, 0.025, 0.055), 3.2)
		draw_line(Vector2(-8.0, -6.0), Vector2(8.0, 6.0), Color(0.31, 0.43, 0.63), 2.0)
		draw_line(Vector2(8.0, -6.0), Vector2(-8.0, 6.0), Color(0.31, 0.43, 0.63), 2.0)
		draw_rect(Rect2(-4.0, -15.0, 8.0, 5.0), Color(0.93, 0.19, 0.22))
	else:
		draw_line(Vector2(-25.0, 0.0), Vector2(9.0, 0.0), Color(0.28, 0.84, 1.0, 0.42), 13.0)
		draw_line(Vector2(-19.0, 0.0), Vector2(9.0, 0.0), Color(0.79, 0.96, 1.0), 6.0)
		draw_circle(Vector2(10.0, 0.0), 9.0, Color(0.92, 0.97, 1.0))
		draw_circle(Vector2(10.0, 0.0), 5.0, Color(0.26, 0.83, 1.0))
