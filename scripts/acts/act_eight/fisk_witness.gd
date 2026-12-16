extends Node2D
class_name FiskWitness

var rescued := false
var health := 4
var _clock := 0.0


func _draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
 var points := PackedVector2Array()
 for i in range(32):
  var angle := TAU * float(i) / 32.0
  points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
 draw_colored_polygon(points, color)

func get_health() -> int:
 return health


func is_safe() -> bool:
 return health > 0


func take_damage(amount: int) -> void:
 health = maxi(0, health - maxi(1, amount))
 queue_redraw()


func _process(delta: float) -> void:
 _clock += delta
 queue_redraw()


func mark_rescued() -> void:
 rescued = true
 queue_redraw()


func _draw() -> void:
 var bob := sin(_clock * 2.0) * 1.2
 _draw_ellipse(Vector2(0.0, 1.0), Vector2(24.0, 5.0), Color(0.0, 0.0, 0.0, 0.24))
 draw_polygon(PackedVector2Array([
  Vector2(-18.0, -72.0 + bob), Vector2(18.0, -72.0 + bob),
  Vector2(25.0, -12.0), Vector2(-24.0, -12.0)
 ]), PackedColorArray([Color(0.17, 0.24, 0.34)]))
 draw_polyline(PackedVector2Array([
  Vector2(-18.0, -72.0 + bob), Vector2(18.0, -72.0 + bob),
  Vector2(25.0, -12.0), Vector2(-24.0, -12.0), Vector2(-18.0, -72.0 + bob)
 ]), Color(0.008, 0.014, 0.022), 3.0)
 draw_line(Vector2(-8.0, -16.0), Vector2(-12.0, 0.0), Color(0.10, 0.12, 0.17), 10.0)
 draw_line(Vector2(8.0, -16.0), Vector2(13.0, 0.0), Color(0.10, 0.12, 0.17), 10.0)
 draw_line(Vector2(-16.0, -63.0 + bob), Vector2(-31.0, -36.0), Color(0.17, 0.24, 0.34), 8.0)
 draw_line(Vector2(16.0, -63.0 + bob), Vector2(30.0, -42.0), Color(0.17, 0.24, 0.34), 8.0)
 draw_circle(Vector2(0.0, -93.0 + bob), 18.0, Color(0.74, 0.57, 0.47))
 draw_arc(Vector2(0.0, -96.0 + bob), 18.0, PI, TAU, 22, Color(0.15, 0.11, 0.12), 6.0)
 draw_circle(Vector2(-7.0, -94.0 + bob), 1.8, Color(0.012, 0.014, 0.018))
 draw_circle(Vector2(7.0, -94.0 + bob), 1.8, Color(0.012, 0.014, 0.018))
 if rescued:
  draw_arc(Vector2(0.0, -116.0), 27.0, PI, TAU, 30, Color(0.43, 0.96, 0.72), 3.0)
