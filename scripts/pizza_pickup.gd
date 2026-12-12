extends Node2D

var heal_amount: int = 24
var _time: float = 0.0


func _ready() -> void:
	z_index = 12


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

	for player in get_tree().get_nodes_in_group("player"):
		if is_instance_valid(player) and not player.is_dead:
			if global_position.distance_to(player.global_position + Vector2(0, -25)) < 50.0:
				SoundFX.play_sfx("pizza", 0.03)
				player.heal(heal_amount)
				queue_free()
				return


func _draw() -> void:
	var bob := sin(_time * 5.0) * 5.0
	var c := Vector2(0, -18 + bob)
	draw_circle(c, 22.0, Color(1.0, 0.9, 0.2, 0.28))

	var slice := PackedVector2Array([
		c + Vector2(-14, -10),
		c + Vector2(14, -10),
		c + Vector2(0, 14),
	])
	draw_polygon(slice, PackedColorArray([Color(1.0, 0.82, 0.2)]))
	draw_polyline(PackedVector2Array([slice[0], slice[1], slice[2], slice[0]]), Color.BLACK, 2.5)
	draw_line(c + Vector2(-14, -10), c + Vector2(14, -10), Color(0.85, 0.5, 0.15), 6.0)
	draw_circle(c + Vector2(-3, -2), 3.5, Color(0.85, 0.15, 0.15))
	draw_circle(c + Vector2(4, 2), 3.0, Color(0.85, 0.15, 0.15))
