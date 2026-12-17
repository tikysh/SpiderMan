extends Node2D
class_name FiskRooftopChase

const INK := Color(0.008, 0.013, 0.024)
const PLATFORM_DATA := [
 {"x": 370.0, "width": 760.0, "top": 580.0},
 {"x": 1220.0, "width": 690.0, "top": 548.0},
 {"x": 2070.0, "width": 740.0, "top": 590.0},
 {"x": 2940.0, "width": 710.0, "top": 550.0},
 {"x": 3820.0, "width": 740.0, "top": 586.0},
 {"x": 4700.0, "width": 700.0, "top": 544.0},
 {"x": 5580.0, "width": 740.0, "top": 585.0},
 {"x": 6435.0, "width": 700.0, "top": 555.0}
]

var _clock := 0.0
var _platform_tops: Array[float] = []


func _draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
 var points := PackedVector2Array()
 for i in range(32):
  var angle := TAU * float(i) / 32.0
  points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
 draw_colored_polygon(points, color)

func _ready() -> void:
 z_index = -8
 _build_rooftops()
 queue_redraw()


func get_start_position() -> Vector2:
 return Vector2(300.0, 580.0)


func get_finish_x() -> float:
 return 6740.0


func get_jump_trigger_xs() -> Array[float]:
 var triggers: Array[float] = []
 for index in range(PLATFORM_DATA.size() - 1):
  var entry: Dictionary = PLATFORM_DATA[index]
  var right_edge := float(entry["x"]) + float(entry["width"]) * 0.5
  # Trigger early enough that a normal run speed carries Spider-Man across
  # the gap and onto the next roof before the jump arc ends.
  triggers.append(right_edge - 135.0)
 return triggers


func get_platform_tops() -> Array[float]:
 return _platform_tops.duplicate()


func _build_rooftops() -> void:
 _platform_tops.clear()
 for entry in PLATFORM_DATA:
  var center_x := float(entry["x"])
  var width := float(entry["width"])
  var top := float(entry["top"])
  _platform_tops.append(top)
  var body := StaticBody2D.new()
  body.name = "RooftopPlatform_%02d" % _platform_tops.size()
  body.collision_layer = 1
  body.collision_mask = 0
  body.position = Vector2(center_x, top + 42.0)
  var collision := CollisionShape2D.new()
  var rectangle := RectangleShape2D.new()
  rectangle.size = Vector2(width, 84.0)
  collision.shape = rectangle
  body.add_child(collision)
  add_child(body)


func _process(delta: float) -> void:
 _clock += delta
 queue_redraw()


func _draw() -> void:
 draw_rect(Rect2(0.0, 0.0, 7200.0, 720.0), Color(0.014, 0.025, 0.046))
 # Deep city layers, held fixed in world coordinates.
 for layer in range(3):
  for i in range(42):
   var x := float(i) * 182.0 - 120.0 + float(layer) * 27.0
   var h := 170.0 + float((i * 53 + layer * 29) % 280)
   var top := 575.0 - h - float(layer) * 20.0
   var width := 142.0 - float(layer) * 12.0
   var col := Color(0.022, 0.040, 0.067) if layer == 0 else Color(0.035, 0.052, 0.079)
   draw_rect(Rect2(x, top, width, h), col)
   draw_rect(Rect2(x, top, width, h), Color(0.005, 0.009, 0.018), false, 3.0)
   for row in range(6):
    for column in range(3):
     var lit := (i * 7 + row * 3 + column * 5 + layer) % 9 < 3
     if lit:
      draw_rect(Rect2(x + 18.0 + float(column) * 39.0, top + 25.0 + float(row) * 34.0, 16.0, 20.0), Color(0.84, 0.66, 0.42, 0.32))
 # Distant elevated rail and suspended signs.
 for i in range(6):
  var x := 240.0 + float(i) * 1210.0
  draw_line(Vector2(x, 305.0), Vector2(x + 360.0, 305.0), Color(0.10, 0.17, 0.24), 9.0)
  draw_line(Vector2(x + 40.0, 305.0), Vector2(x + 40.0, 410.0), Color(0.11, 0.18, 0.25), 5.0)
  draw_rect(Rect2(x + 100.0, 242.0, 230.0, 62.0), Color(0.015, 0.034, 0.052, 0.92))
  draw_rect(Rect2(x + 100.0, 242.0, 230.0, 62.0), Color(0.32, 0.44, 0.51, 0.62), false, 2.0)
  draw_string(ThemeDB.fallback_font, Vector2(x + 122.0, 280.0), "MANHATTAN  /  FISK", HORIZONTAL_ALIGNMENT_LEFT, 192.0, 14, Color(0.78, 0.80, 0.76))
 # Rooftops and their distinct landmarks; geometry mirrors the collision platforms.
 for index in range(PLATFORM_DATA.size()):
  var entry: Dictionary = PLATFORM_DATA[index]
  var x := float(entry["x"]) - float(entry["width"]) * 0.5
  var width := float(entry["width"])
  var top := float(entry["top"])
  draw_rect(Rect2(x, top, width, 105.0), Color(0.058, 0.075, 0.091))
  draw_line(Vector2(x, top), Vector2(x + width, top), Color(0.47, 0.54, 0.58), 5.0)
  draw_line(Vector2(x + 14.0, top + 20.0), Vector2(x + width - 18.0, top + 20.0), Color(0.18, 0.24, 0.29), 3.0)
  # Railings and parapets leave a clear traversal lane.
  for post in range(5):
   var px := x + 24.0 + float(post) * (width - 48.0) / 4.0
   draw_line(Vector2(px, top - 48.0), Vector2(px, top), Color(0.23, 0.31, 0.37), 4.0)
  draw_line(Vector2(x + 24.0, top - 48.0), Vector2(x + width - 24.0, top - 48.0), Color(0.30, 0.39, 0.44), 4.0)
  # Rooftop dressing.
  var vent_x := x + 100.0 + float(index % 2) * 260.0
  draw_rect(Rect2(vent_x, top - 55.0, 122.0, 55.0), Color(0.10, 0.14, 0.18))
  draw_rect(Rect2(vent_x, top - 55.0, 122.0, 55.0), INK, false, 3.0)
  for fin in range(5):
   draw_line(Vector2(vent_x + 12.0 + float(fin) * 23.0, top - 48.0), Vector2(vent_x + 12.0 + float(fin) * 23.0, top - 8.0), Color(0.35, 0.42, 0.47), 3.0)
  if index % 2 == 0:
   var tank_x := x + width - 190.0
   draw_rect(Rect2(tank_x, top - 118.0, 112.0, 62.0), Color(0.12, 0.15, 0.18))
   draw_rect(Rect2(tank_x, top - 118.0, 112.0, 62.0), INK, false, 4.0)
   _draw_ellipse(Vector2(tank_x + 56.0, top - 118.0), Vector2(56.0, 12.0), Color(0.31, 0.38, 0.43))
 # The final rooftop ends above a wide, unmistakable gap.
 var finish_top := float(PLATFORM_DATA[7]["top"])
 draw_rect(Rect2(6820.0, finish_top - 8.0, 360.0, 18.0), Color(0.92, 0.26, 0.18, 0.30))
 draw_line(Vector2(6820.0, finish_top - 8.0), Vector2(7180.0, finish_top - 8.0), Color(0.97, 0.43, 0.24, 0.65), 4.0)
 # The gap is deliberately empty; no hidden floor catches the player.
