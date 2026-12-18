extends RigidBody2D
class_name MysterioStagePiece

var piece_kind := "beam"
var dimensions := Vector2(360.0, 34.0)
var damage := 8
var _has_hit_player := false
var _webbed := false
var _clock := 0.0


func configure(kind: String, size: Vector2, damage_value: int = 8) -> void:
	piece_kind = kind
	dimensions = Vector2(maxf(24.0, size.x), maxf(12.0, size.y))
	damage = maxi(1, damage_value)
	collision_layer = 1
	collision_mask = 3
	contact_monitor = true
	max_contacts_reported = 8
	gravity_scale = 0.0
	freeze = true
	mass = 18.0 if piece_kind == "beam" else 8.0
	var collision := CollisionShape2D.new()
	collision.name = "PhysicalShape"
	var rectangle := RectangleShape2D.new()
	rectangle.size = dimensions
	collision.shape = rectangle
	add_child(collision)
	queue_redraw()


func release(drop_impulse: Vector2 = Vector2.ZERO) -> void:
	if _webbed:
		return
	freeze = false
	sleeping = false
	gravity_scale = 1.0
	if drop_impulse != Vector2.ZERO:
		apply_central_impulse(drop_impulse)


func apply_web() -> void:
	_webbed = true
	freeze = true
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0
	gravity_scale = 0.0
	queue_redraw()


func is_webbed() -> bool:
	return _webbed


func get_piece_probe() -> Dictionary:
	return {
		"kind": piece_kind,
		"physical": true,
		"webbed": _webbed,
		"released": not freeze,
		"damage": damage,
		"collision_layer": collision_layer,
		"collision_mask": collision_mask
	}


func _ready() -> void:
	z_index = 24
	body_entered.connect(_on_body_entered)
	queue_redraw()


func _process(delta: float) -> void:
	_clock += delta
	if piece_kind == "beam":
		queue_redraw()


func _on_body_entered(body: Node) -> void:
	if _has_hit_player or _webbed or not body is CharacterBody2D:
		return
	if not body.has_method("take_damage"):
		return
	var target := body as CharacterBody2D
	var direction := signf(target.global_position.x - global_position.x)
	if is_zero_approx(direction):
		direction = 1.0
	var knockback := Vector2(direction * 185.0, -115.0)
	target.call("take_damage", damage, knockback)
	_has_hit_player = true


func _draw() -> void:
	var half := dimensions * 0.5
	if piece_kind == "beam":
		var beam := PackedVector2Array([
			Vector2(-half.x, -half.y + 5.0),
			Vector2(-half.x + 18.0, -half.y),
			Vector2(half.x, -half.y + 3.0),
			Vector2(half.x - 12.0, half.y),
			Vector2(-half.x + 8.0, half.y - 2.0)
		])
		draw_colored_polygon(beam, Color(0.23, 0.31, 0.40))
		var outline := beam.duplicate()
		outline.append(beam[0])
		draw_polyline(outline, Color(0.012, 0.018, 0.030), 5.0, true)
		draw_line(Vector2(-half.x + 20.0, -half.y + 7.0), Vector2(half.x - 22.0, -half.y + 10.0), Color(0.60, 0.70, 0.77), 3.0, true)
		for x in [-half.x + 45.0, 0.0, half.x - 45.0]:
			draw_line(Vector2(x, -half.y + 3.0), Vector2(x + 8.0, half.y - 3.0), Color(0.07, 0.12, 0.19), 4.0, true)
			draw_circle(Vector2(x, 0.0), 4.0, Color(0.79, 0.67, 0.42))
	elif piece_kind == "debris":
		draw_rect(Rect2(-half.x, -half.y, dimensions.x, dimensions.y), Color(0.34, 0.36, 0.38), true)
		draw_rect(Rect2(-half.x, -half.y, dimensions.x, dimensions.y), Color(0.012, 0.018, 0.030), false, 4.0)
		draw_line(Vector2(-half.x + 8.0, -half.y + 4.0), Vector2(half.x - 6.0, half.y - 4.0), Color(0.68, 0.60, 0.47), 2.0, true)
	else:
		draw_rect(Rect2(-half.x, -half.y, dimensions.x, dimensions.y), Color(0.12, 0.20, 0.28), true)
		draw_rect(Rect2(-half.x, -half.y, dimensions.x, dimensions.y), Color(0.012, 0.018, 0.030), false, 3.0)
		draw_circle(Vector2.ZERO, minf(half.y * 0.48, 9.0), Color(0.28, 0.83, 0.96) if not _webbed else Color(0.95, 0.66, 0.26))
	if _webbed:
		draw_line(Vector2(-half.x, -half.y), Vector2(half.x, half.y), Color(0.91, 0.97, 1.0), 3.0, true)
		draw_line(Vector2(-half.x, half.y), Vector2(half.x, -half.y), Color(0.91, 0.97, 1.0), 2.0, true)
