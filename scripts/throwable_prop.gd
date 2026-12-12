extends Node2D

const ComicPopupScript := preload("res://scripts/comic_popup.gd")
const HitBurstScript := preload("res://scripts/hit_burst.gd")

var prop_type: String = "trash_can"
var is_flying: bool = false
var is_consumed: bool = false
var velocity: Vector2 = Vector2.ZERO
var _spin: float = 0.0
var _main_scene: Node = null
var _obstacle_body: StaticBody2D = null


func setup(pos: Vector2, kind: String = "trash_can", main_ref: Node = null) -> void:
	global_position = pos
	prop_type = kind
	_main_scene = main_ref


func _ready() -> void:
	z_index = 12
	add_to_group("props")
	_create_obstacle_collider()
	queue_redraw()


func _create_obstacle_collider() -> void:
	var body := StaticBody2D.new()
	body.name = "EnemyObstacleBody"
	body.collision_layer = 8
	body.collision_mask = 0
	body.add_to_group("climbable_obstacles")
	add_child(body)
	_obstacle_body = body
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	match prop_type:
		"crate":
			shape.size = Vector2(44.0, 44.0)
			shape_node.position = Vector2(0.0, -22.0)
		"hydrant":
			shape.size = Vector2(34.0, 48.0)
			shape_node.position = Vector2(0.0, -24.0)
		_:
			shape.size = Vector2(40.0, 48.0)
			shape_node.position = Vector2(0.0, -26.0)
	shape_node.shape = shape
	body.add_child(shape_node)


func launch(dir_x: float) -> void:
	if is_flying or is_consumed:
		return
	is_flying = true
	if is_instance_valid(_obstacle_body):
		_obstacle_body.collision_layer = 0
	velocity = Vector2(dir_x * 920.0, -210.0)
	_spin = dir_x * 12.0
	z_index = 25


func _process(delta: float) -> void:
	if is_consumed:
		return

	if is_flying:
		velocity.y += 780.0 * delta
		global_position += velocity * delta
		rotation += _spin * delta

		for enemy in get_tree().get_nodes_in_group("enemies"):
			if not is_instance_valid(enemy) or enemy.is_dead:
				continue
			var ec: Vector2 = enemy.global_position + Vector2(0, -40)
			if global_position.distance_to(ec) <= 58.0:
				_smash_at(ec)
				return

		if global_position.y >= 580.0 or global_position.x < 20.0 or global_position.x > 2180.0:
			_smash_at(Vector2(clampf(global_position.x, 40.0, 2160.0), minf(global_position.y, 570.0)))
			return

	queue_redraw()


func _smash_at(pos: Vector2) -> void:
	is_consumed = true
	SoundFX.play_sfx("boom")
	if _main_scene and _main_scene.has_method("add_shake"):
		_main_scene.add_shake(11.0)
		_main_scene.trigger_hit_stop(0.05)

	var burst := HitBurstScript.new()
	burst.setup(pos, Color(1.0, 0.55, 0.15), 58.0)
	get_parent().add_child(burst)

	var pop := ComicPopupScript.new()
	pop.setup(pos + Vector2(0, -30), "CRASH!", Color(1.0, 0.4, 0.15), false, 0.8)
	get_parent().add_child(pop)

	var dir_sign := 1.0 if velocity.x >= 0.0 else -1.0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy.is_dead:
			continue
		var ec: Vector2 = enemy.global_position + Vector2(0, -40)
		if pos.distance_to(ec) <= 105.0:
			enemy.take_hit(48, Vector2(dir_sign * 420.0, -340.0), true)

	queue_free()


func _draw() -> void:
	var outline := Color.BLACK
	match prop_type:
		"crate":
			var r := Rect2(-22, -44, 44, 44)
			draw_rect(r, Color(0.76, 0.5, 0.24), true)
			draw_rect(r, outline, false, 3.0)
			draw_line(Vector2(-22, -44), Vector2(22, 0), outline, 2.5)
			draw_line(Vector2(22, -44), Vector2(-22, 0), outline, 2.5)
		"hydrant":
			var body := Rect2(-12, -38, 24, 38)
			draw_rect(body, Color(0.9, 0.16, 0.18), true)
			draw_rect(body, outline, false, 3.0)
			draw_circle(Vector2(0, -40), 12.0, outline)
			draw_circle(Vector2(0, -40), 9.0, Color(0.92, 0.2, 0.22))
			draw_rect(Rect2(-17, -28, 34, 8), Color(0.85, 0.85, 0.88), true)
			draw_rect(Rect2(-17, -28, 34, 8), outline, false, 2.5)
		_:
			var bin := Rect2(-18, -46, 36, 46)
			draw_rect(bin, Color(0.58, 0.62, 0.68), true)
			draw_rect(bin, outline, false, 3.0)
			for i in range(3):
				var lx := -9.0 + float(i) * 9.0
				draw_line(Vector2(lx, -38), Vector2(lx, -6), Color(0.35, 0.38, 0.44), 2.5)
			draw_rect(Rect2(-21, -52, 42, 8), Color(0.72, 0.76, 0.82), true)
			draw_rect(Rect2(-21, -52, 42, 8), outline, false, 3.0)
