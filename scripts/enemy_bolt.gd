extends Node2D

var direction: Vector2 = Vector2.LEFT
var speed: float = 470.0
var damage: int = 12
var _life: float = 2.6


func setup(pos: Vector2, dir: Vector2, dmg: int = 12) -> void:
	global_position = pos
	direction = dir.normalized()
	damage = dmg
	z_index = 22


func _process(delta: float) -> void:
	_life -= delta
	if _life <= 0.0:
		queue_free()
		return

	global_position += direction * speed * delta
	queue_redraw()

	for p in get_tree().get_nodes_in_group("player"):
		if not is_instance_valid(p) or p.is_dead:
			continue
		var pc: Vector2 = p.global_position + Vector2(0, -48)
		if global_position.distance_to(pc) <= 32.0:
			p.take_damage(damage, Vector2(signf(direction.x) * 230.0, -180.0))
			queue_free()
			return


func _draw() -> void:
	draw_circle(Vector2.ZERO, 10.0, Color.BLACK)
	draw_circle(Vector2.ZERO, 7.5, Color(1.0, 0.35, 0.12))
	draw_circle(Vector2.ZERO, 4.0, Color(1.0, 0.94, 0.4))
