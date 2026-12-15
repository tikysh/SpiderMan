extends Node2D

var target_player: CharacterBody2D = null
var velocity := Vector2.ZERO
var life_timer := 3.8
var damage := 9
var _clock := 0.0

func _ready() -> void:
	add_to_group("enemy_projectiles")

func setup(start: Vector2, target: Vector2, player: CharacterBody2D) -> void:
	global_position = start
	target_player = player
	velocity = (target - start).normalized() * 620.0

func _process(delta: float) -> void:
	_clock += delta
	life_timer -= delta
	global_position += velocity * delta
	if life_timer <= 0.0:
		queue_free()
		return
	if is_instance_valid(target_player) and not target_player.is_dead:
		if global_position.distance_to(target_player.global_position + Vector2(0.0, -40.0)) <= 28.0:
			target_player.take_damage(damage, velocity.normalized() * 180.0 + Vector2(0.0, -120.0))
			queue_free()
			return
	queue_redraw()

func _draw() -> void:
	var direction := velocity.normalized()
	draw_line(-direction * 20.0, direction * 7.0, Color(1.0, 0.32, 0.16, 0.78), 5.0)
	draw_circle(Vector2.ZERO, 5.0 + sin(_clock * 18.0) * 1.0, Color(1.0, 0.72, 0.34))
	draw_circle(Vector2.ZERO, 2.0, Color.WHITE)
