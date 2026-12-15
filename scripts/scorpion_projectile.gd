extends Node2D

enum Kind {
	STINGER,
	SHOCKWAVE
}

var kind: Kind = Kind.STINGER
var target_player: CharacterBody2D = null
var main_scene: Node = null
var velocity := Vector2.ZERO
var damage := 14
var life_timer := 2.8
var _clock := 0.0
var _spin := 0.0


func _ready() -> void:
	z_index = 24
	add_to_group("enemy_projectiles")


func setup_stinger(start_pos: Vector2, target_pos: Vector2, player: CharacterBody2D, hit_damage: int, owner: Node = null) -> void:
	kind = Kind.STINGER
	global_position = start_pos
	target_player = player
	main_scene = owner
	damage = hit_damage
	life_timer = 2.8
	velocity = (target_pos - start_pos).normalized() * 690.0
	_spin = -signf(velocity.x) * 5.0


func setup_shockwave(start_pos: Vector2, direction: int, speed: float, player: CharacterBody2D, hit_damage: int, owner: Node = null) -> void:
	kind = Kind.SHOCKWAVE
	global_position = start_pos
	target_player = player
	main_scene = owner
	damage = hit_damage
	life_timer = 2.4
	velocity = Vector2((1.0 if direction >= 0 else -1.0) * speed, 0.0)
	_spin = float(signi(direction))


func _process(delta: float) -> void:
	_clock += delta
	life_timer -= delta
	if life_timer <= 0.0 or not is_instance_valid(target_player) or target_player.is_dead:
		queue_free()
		return

	global_position += velocity * delta
	rotation += _spin * delta * (2.0 if kind == Kind.STINGER else 0.0)

	var target_point := target_player.global_position + Vector2(0.0, -46.0 if kind == Kind.STINGER else -8.0)
	var hit_radius := 27.0 if kind == Kind.STINGER else 35.0
	if global_position.distance_to(target_point) <= hit_radius:
		target_player.take_damage(damage, velocity.normalized() * (215.0 if kind == Kind.STINGER else 265.0) + Vector2(0.0, -150.0))
		if is_instance_valid(main_scene) and main_scene.has_method("add_shake"):
			main_scene.call("add_shake", 7.0 if kind == Kind.STINGER else 9.0)
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	if kind == Kind.STINGER:
		var direction := velocity.normalized()
		var normal := Vector2(-direction.y, direction.x)
		draw_line(-direction * 31.0, direction * 13.0, Color(1.0, 0.28, 0.12, 0.24), 13.0)
		draw_line(-direction * 25.0, direction * 12.0, Color(1.0, 0.36, 0.12, 0.92), 6.0)
		var spike := PackedVector2Array([
			direction * 20.0,
			-direction * 12.0 + normal * 8.0,
			-direction * 5.0,
			-direction * 12.0 - normal * 8.0
		])
		draw_polygon(spike, PackedColorArray([Color(0.19, 0.28, 0.20)]))
		draw_polyline(PackedVector2Array([spike[0], spike[1], spike[2], spike[3], spike[0]]), Color(0.025, 0.045, 0.035), 2.4)
		draw_circle(Vector2.ZERO, 4.0 + sin(_clock * 22.0) * 1.1, Color(1.0, 0.74, 0.35))
	else:
		var pulse := 0.75 + 0.25 * sin(_clock * 18.0)
		draw_line(Vector2(-36.0, 12.0), Vector2(36.0, 12.0), Color(1.0, 0.22, 0.08, 0.18), 18.0)
		draw_line(Vector2(-30.0, 9.0), Vector2(30.0, 9.0), Color(1.0, 0.32, 0.10, 0.88 * pulse), 7.0)
		draw_polyline(PackedVector2Array([
			Vector2(-28.0, 9.0), Vector2(-19.0, -4.0), Vector2(-10.0, 9.0),
			Vector2(0.0, -11.0), Vector2(10.0, 9.0), Vector2(20.0, -4.0), Vector2(29.0, 9.0)
		]), Color(1.0, 0.76, 0.31, pulse), 3.2)
