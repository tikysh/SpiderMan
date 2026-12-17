extends Node2D

var owner_node: Node2D = null
var level := 0
var _life := 0.0
var _attack_timer := 0.0
var _orbit_angle := 0.0
var _beam_timer := 0.0
var _beam_start_local := Vector2.ZERO
var _beam_end_local := Vector2.ZERO
var _sprite: Sprite2D


func setup(shooter: Node2D, selected_level: int) -> void:
	owner_node = shooter
	level = clampi(selected_level, 0, 5)
	_life = GameProgress.get_gadget_stat("spider_drone", "duration")
	_attack_timer = 0.25
	z_index = 21


func _ready() -> void:
	var texture := AtlasTexture.new()
	texture.atlas = load("res://assets/gadgets/gadget_atlas.svg")
	texture.region = Rect2(256.0, 256.0, 256.0, 256.0)
	_sprite = Sprite2D.new()
	_sprite.texture = texture
	_sprite.scale = Vector2(0.14, 0.14)
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)


func _process(delta: float) -> void:
	if not is_instance_valid(owner_node):
		queue_free()
		return
	_life -= delta
	if _life <= 0.0:
		queue_free()
		return
	_orbit_angle += delta * 3.4
	global_position = owner_node.global_position + Vector2(cos(_orbit_angle) * 54.0, -106.0 + sin(_orbit_angle * 0.82) * 22.0)
	rotation = sin(_orbit_angle) * 0.10
	_attack_timer -= delta
	_beam_timer = maxf(0.0, _beam_timer - delta)
	if _attack_timer <= 0.0:
		_attack_timer = GameProgress.get_gadget_stat("spider_drone", "interval")
		_attack_nearest_enemy()
	queue_redraw()


func _attack_nearest_enemy() -> void:
	var best: Node2D = null
	var best_distance := GameProgress.get_gadget_stat("spider_drone", "range")
	for candidate in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(candidate) or bool(candidate.get("is_dead")):
			continue
		var distance := global_position.distance_to(candidate.global_position + Vector2(0.0, -48.0))
		if distance < best_distance:
			best_distance = distance
			best = candidate as Node2D
	if not is_instance_valid(best):
		return
	var center := best.global_position + Vector2(0.0, -48.0)
	var max_hp_value: Variant = best.get("max_hp")
	var is_boss := max_hp_value != null and int(max_hp_value) >= 400
	var damage := GameProgress.get_gadget_stat("spider_drone", "damage")
	if is_boss:
		damage *= 0.72
	if best.has_method("take_hit"):
		best.take_hit(int(round(damage)), (center - global_position).normalized() * 95.0 + Vector2(0.0, -65.0), false)
	_beam_start_local = Vector2.ZERO
	_beam_end_local = to_local(center)
	_beam_timer = 0.13
	if owner_node.has_method("on_gadget_hit"):
		owner_node.call("on_gadget_hit", "spider_drone", best)
	SoundFX.play_sfx("repulsor", 0.012)


func _draw() -> void:
	if _beam_timer > 0.0:
		var alpha := clampf(_beam_timer / 0.13, 0.0, 1.0)
		draw_line(_beam_start_local, _beam_end_local, Color(0.28, 0.84, 1.0, alpha * 0.42), 9.0)
		draw_line(_beam_start_local, _beam_end_local, Color(0.84, 0.98, 1.0, alpha), 3.0)
	var total_life := maxf(0.1, GameProgress.get_gadget_stat("spider_drone", "duration"))
	var remaining := clampf(_life / total_life, 0.0, 1.0)
	draw_arc(Vector2.ZERO, 39.0, -PI * 0.5, -PI * 0.5 + TAU * remaining, 32, Color(0.25, 0.84, 1.0, 0.35), 2.0)
