extends Node2D
class_name FiskPoliceArrival

var _clock := 0.0
var _sirens := 0.0
var _arrived := false
var _start_x := 0.0
var _target_x := 0.0


func arrive(start_x: float, target_x: float) -> void:
 _start_x = start_x
 _target_x = target_x
 global_position.x = start_x
 _arrived = true
 _sirens = 0.0


func _process(delta: float) -> void:
 _clock += delta
 _sirens += delta
 if _arrived:
  global_position.x = move_toward(global_position.x, _target_x, 620.0 * delta)
 queue_redraw()


func _draw() -> void:
 var bob := sin(_clock * 8.0) * 1.2
 var car := PackedVector2Array([
  Vector2(-110.0, -18.0 + bob), Vector2(-86.0, -54.0 + bob),
  Vector2(-30.0, -63.0 + bob), Vector2(63.0, -58.0 + bob),
  Vector2(104.0, -25.0 + bob), Vector2(116.0, -2.0 + bob),
  Vector2(-118.0, -2.0 + bob)
 ])
 draw_polygon(car, PackedColorArray([Color(0.90, 0.92, 0.92)]))
 draw_polyline(PackedVector2Array([car[0],car[1],car[2],car[3],car[4],car[5],car[6],car[0]]), Color(0.008,0.014,0.022), 4.0)
 draw_rect(Rect2(-113.0, -21.0 + bob, 228.0, 12.0), Color(0.045,0.10,0.18))
 draw_polygon(PackedVector2Array([
  Vector2(-75.0,-52.0+bob),Vector2(-30.0,-57.0+bob),
  Vector2(-25.0,-27.0+bob),Vector2(-90.0,-27.0+bob)
 ]), PackedColorArray([Color(0.055,0.13,0.20)]))
 draw_polygon(PackedVector2Array([
  Vector2(-20.0,-57.0+bob),Vector2(46.0,-52.0+bob),
  Vector2(71.0,-27.0+bob),Vector2(-20.0,-27.0+bob)
 ]), PackedColorArray([Color(0.055,0.13,0.20)]))
 draw_rect(Rect2(-22.0,-75.0+bob, 44.0, 9.0), Color(0.035,0.05,0.07))
 var pulse := 0.55 + 0.45 * sin(_sirens * 9.0)
 draw_rect(Rect2(-25.0,-82.0+bob, 25.0, 8.0), Color(1.0,0.10,0.13,pulse))
 draw_rect(Rect2(0.0,-82.0+bob, 25.0, 8.0), Color(0.12,0.44,1.0,1.0-pulse))
 draw_circle(Vector2(-73.0, -1.0 + bob), 19.0, Color(0.018,0.025,0.034))
 draw_circle(Vector2(76.0, -1.0 + bob), 19.0, Color(0.018,0.025,0.034))
 draw_circle(Vector2(-73.0, -1.0 + bob), 8.0, Color(0.42,0.48,0.54))
 draw_circle(Vector2(76.0, -1.0 + bob), 8.0, Color(0.42,0.48,0.54))
 draw_string(ThemeDB.fallback_font, Vector2(-48.0, -12.0+bob), "POLICE", HORIZONTAL_ALIGNMENT_LEFT, 96.0, 11, Color(0.04,0.08,0.13))
 draw_circle(Vector2(0.0, 40.0), 24.0 + pulse * 10.0, Color(0.2,0.5,1.0,0.04))
