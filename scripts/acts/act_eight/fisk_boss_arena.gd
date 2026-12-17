extends Node2D
class_name FiskBossArena

const INK := Color(0.008, 0.012, 0.022)
const STEEL := Color(0.17, 0.23, 0.30)
const GOLD := Color(0.72, 0.56, 0.34)

var _clock := 0.0
var _damage := [0.0, 0.0, 0.0]
var _broken := [false, false, false]
var _flash := [0.0, 0.0, 0.0]


func _ready() -> void:
 z_index = -8
 _build_collision()
 queue_redraw()


func _process(delta: float) -> void:
 _clock += delta
 for i in range(_flash.size()):
  _flash[i] = maxf(0.0, _flash[i] - delta)
 queue_redraw()


func _build_collision() -> void:
 # The boss arena is an open rooftop deck. The HVAC units and rails are
 # decorative / damageable set dressing only; they must never block actors.
 # One broad floor is the entire solid geometry of this arena.
 _add_static_rect(Vector2(1320.0, 626.0), Vector2(3400.0, 84.0), "ArenaFloor")


func get_solid_body_count() -> int:
 var count := 0
 for child in get_children():
  if child is StaticBody2D:
   count += 1
 return count


func get_floor_collision_width() -> float:
 var body := get_node_or_null("ArenaFloor") as StaticBody2D
 if not is_instance_valid(body):
  return 0.0
 for child in body.get_children():
  if child is CollisionShape2D and (child as CollisionShape2D).shape is RectangleShape2D:
   return ((child as CollisionShape2D).shape as RectangleShape2D).size.x
 return 0.0


func _add_static_rect(at: Vector2, dimensions: Vector2, node_name: String) -> void:
 var body := StaticBody2D.new()
 body.name = node_name
 body.collision_layer = 1
 body.collision_mask = 0
 body.position = at
 var shape := CollisionShape2D.new()
 var rectangle := RectangleShape2D.new()
 rectangle.size = dimensions
 shape.shape = rectangle
 body.add_child(shape)
 add_child(body)


func damage_near(world_x: float, impact: float = 1.0) -> int:
 var positions := [520.0, 1320.0, 2110.0]
 var chosen := -1
 var nearest := 230.0
 var local_x := to_local(Vector2(world_x, global_position.y)).x
 for i in range(positions.size()):
  if _broken[i]:
   continue
  var distance := absf(local_x - float(positions[i]))
  if distance < nearest:
   nearest = distance
   chosen = i
 if chosen < 0:
  return -1
 _damage[chosen] += maxf(0.3, impact)
 _flash[chosen] = 0.5
 if _damage[chosen] >= 1.0:
  _broken[chosen] = true
 queue_redraw()
 return chosen


func get_broken_count() -> int:
 return int(_broken.count(true))


func _draw() -> void:
 draw_rect(Rect2(0.0, 0.0, 2640.0, 720.0), Color(0.012, 0.019, 0.035))
 # Manhattan depth: fixed silhouettes, windows and tower lights.
 for layer in range(3):
  for i in range(18):
   var x := float(i) * 158.0 - 70.0 + float(layer) * 36.0
   var h := 170.0 + float((i * 43 + layer * 61) % 250)
   var top := 575.0 - h - float(layer) * 22.0
   var w := 118.0 - float(layer) * 8.0
   var facade := Color(0.018, 0.032, 0.061) if layer == 0 else Color(0.032, 0.046, 0.076)
   draw_rect(Rect2(x, top, w, h), facade)
   draw_rect(Rect2(x, top, w, h), Color(0.004, 0.009, 0.018), false, 3.0)
   for row in range(5):
    for col in range(3):
     var lit := (i * 5 + row * 3 + col * 7 + layer) % 8 < 3
     var light := Color(0.92, 0.68, 0.36, 0.42) if lit else Color(0.10, 0.21, 0.34, 0.24)
     draw_rect(Rect2(x + 13.0 + float(col) * 31.0, top + 23.0 + float(row) * 39.0, 12.0, 19.0), light)
 # Fisk tower in the distance.
 draw_rect(Rect2(900.0, 54.0, 660.0, 470.0), Color(0.018, 0.030, 0.048))
 draw_rect(Rect2(900.0, 54.0, 660.0, 470.0), Color(0.32, 0.37, 0.43), false, 5.0)
 for i in range(11):
  var wx := 928.0 + float(i) * 58.0
  draw_rect(Rect2(wx, 104.0, 34.0, 334.0), Color(0.08, 0.16, 0.23, 0.75))
  draw_line(Vector2(wx + 17.0, 104.0), Vector2(wx + 17.0, 438.0), Color(0.37, 0.50, 0.58, 0.32), 2.0)
 draw_rect(Rect2(1002.0, 126.0, 430.0, 84.0), Color(0.012, 0.020, 0.031, 0.95))
 draw_rect(Rect2(1002.0, 126.0, 430.0, 84.0), GOLD, false, 2.0)
 draw_string(ThemeDB.fallback_font, Vector2(1044.0, 178.0), "FISK  /  CITY PROTECTION", HORIZONTAL_ALIGNMENT_LEFT, 350.0, 25, Color(0.93, 0.84, 0.67))
 # Antenna, cranes and safety lights.
 for i in range(6):
  var lx := 110.0 + float(i) * 482.0
  var pulse := 0.58 + 0.28 * sin(_clock * 2.4 + float(i))
  draw_circle(Vector2(lx, 492.0), 7.0, Color(1.0, 0.42, 0.18, pulse))
  draw_circle(Vector2(lx, 492.0), 18.0, Color(1.0, 0.36, 0.14, 0.10 * pulse))
 # Roof deck and fixed architectural landmarks.
 draw_rect(Rect2(0.0, 584.0, 2640.0, 136.0), Color(0.055, 0.073, 0.095))
 draw_line(Vector2(0.0, 584.0), Vector2(2640.0, 584.0), Color(0.43, 0.50, 0.55), 6.0)
 draw_line(Vector2(0.0, 602.0), Vector2(2640.0, 602.0), Color(0.018, 0.027, 0.039), 4.0)
 for x in range(0, 2640, 92):
  draw_line(Vector2(float(x), 621.0), Vector2(float(x + 38), 621.0), Color(0.30, 0.37, 0.42, 0.48), 3.0)
  draw_line(Vector2(float(x), 692.0), Vector2(float(x + 38), 692.0), Color(0.30, 0.37, 0.42, 0.25), 3.0)
 for i in range(3):
  var x: float = [520.0, 1320.0, 2110.0][i]
  if _broken[i]:
   draw_line(Vector2(x - 50.0, 581.0), Vector2(x - 12.0, 532.0), STEEL, 10.0)
   draw_line(Vector2(x - 12.0, 532.0), Vector2(x + 36.0, 548.0), STEEL, 8.0)
   draw_circle(Vector2(x + 12.0, 535.0), 17.0 + _flash[i] * 14.0, Color(1.0, 0.54, 0.22, 0.2 + _flash[i] * 0.45))
  else:
   draw_rect(Rect2(x - 65.0, 520.0, 130.0, 64.0), Color(0.12, 0.16, 0.20))
   draw_rect(Rect2(x - 65.0, 520.0, 130.0, 64.0), INK, false, 4.0)
   for fin in range(6):
    draw_line(Vector2(x - 52.0 + float(fin) * 20.0, 528.0), Vector2(x - 52.0 + float(fin) * 20.0, 574.0), Color(0.39, 0.48, 0.55), 3.0)
    if _flash[i] > 0.0:
     draw_circle(Vector2(x, 550.0), 14.0 + _flash[i] * 18.0, Color(1.0, 0.82, 0.42, _flash[i]))
 # Foreground rails and warning stripes.
 for x in [220.0, 2360.0]:
  draw_line(Vector2(x, 520.0), Vector2(x, 584.0), Color(0.27, 0.33, 0.39), 7.0)
  draw_line(Vector2(x - 45.0, 520.0), Vector2(x + 45.0, 520.0), Color(0.35, 0.43, 0.49), 5.0)
 draw_rect(Rect2(0.0, 576.0, 2640.0, 9.0), Color(0.82, 0.55, 0.18))
 for x in range(0, 2640, 48):
  draw_line(Vector2(float(x), 576.0), Vector2(float(x + 20), 585.0), INK, 4.0)
