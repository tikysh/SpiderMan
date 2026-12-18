extends Node2D

const HitBurstScript := preload("res://scripts/hit_burst.gd")

var velocity: Vector2 = Vector2.ZERO
var target_player: Node2D = null
var damage: int = 11
var _life: float = 2.2
var _spin: float = 9.0
var _age: float = 0.0


func _ready() -> void:
	add_to_group("enemy_projectiles")


func setup(start_pos: Vector2, target_pos: Vector2, target: Node2D) -> void:
	global_position = start_pos
	target_player = target
	var flight_time := clampf(absf(target_pos.x - start_pos.x) / 440.0, 0.48, 0.88)
	velocity.x = (target_pos.x - start_pos.x) / flight_time
	velocity.y = (target_pos.y - start_pos.y - 0.5 * 900.0 * flight_time * flight_time) / flight_time
	_spin = 8.0 if velocity.x >= 0.0 else -8.0
	z_index = 22


func _process(delta: float) -> void:
	_age += delta
	_life -= delta
	if _life <= 0.0:
		queue_free()
		return
	velocity.y += 900.0 * delta
	global_position += velocity * delta
	rotation += _spin * delta
	queue_redraw()

	for player in get_tree().get_nodes_in_group("player"):
		if not is_instance_valid(player) or player.is_dead:
			continue
		var center: Vector2 = player.global_position + Vector2(0.0, -44.0)
		if global_position.distance_to(center) <= 30.0:
			player.take_damage(damage, Vector2(signf(velocity.x) * 210.0, -170.0))
			var burst := HitBurstScript.new()
			burst.setup(center, Color(0.55, 0.95, 0.45), 30.0)
			get_parent().add_child(burst)
			queue_free()
			return
	if global_position.y >= 580.0:
		queue_free()


func _draw() -> void:
	var ink := Color(0.04, 0.05, 0.06)
	draw_line(Vector2(-8.0, 0.0), Vector2(-22.0, 6.0), Color(0.72, 0.56, 0.24, 0.55), 2.0)
	draw_circle(Vector2.ZERO, 7.0, ink)
	draw_rect(Rect2(-5.0, -11.0, 10.0, 19.0), Color(0.24, 0.58, 0.34), true)
	draw_rect(Rect2(-5.0, -11.0, 10.0, 19.0), ink, false, 2.0)
	draw_rect(Rect2(-2.5, -15.0, 5.0, 5.0), Color(0.82, 0.74, 0.5), true)
