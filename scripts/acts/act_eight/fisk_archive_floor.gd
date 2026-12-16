extends Node2D
class_name FiskArchiveFloor

const INK := Color(0.008, 0.014, 0.024)
const GLASS := Color(0.12, 0.23, 0.31)
const GOLD := Color(0.70, 0.54, 0.34)

var _clock := 0.0


func _ready() -> void:
 z_index = -7
 _add_rect(Vector2(1300.0, 640.0), Vector2(2600.0, 80.0), "ArchiveFloor")
 _add_rect(Vector2(-28.0, 340.0), Vector2(56.0, 720.0), "ArchiveLeftWall")
 _add_rect(Vector2(2628.0, 340.0), Vector2(56.0, 720.0), "ArchiveRightWall")
 _add_rect(Vector2(990.0, 575.0), Vector2(124.0, 34.0), "ServerCabinetWest")
 _add_rect(Vector2(1530.0, 575.0), Vector2(124.0, 34.0), "ServerCabinetEast")
 queue_redraw()


func _add_rect(at: Vector2, dimensions: Vector2, node_name: String) -> void:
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


func _process(delta: float) -> void:
 _clock += delta
 queue_redraw()


func _draw() -> void:
 draw_rect(Rect2(0.0, 0.0, 2600.0, 720.0), Color(0.012, 0.022, 0.036))
 # Long glass wall and distant Manhattan night skyline.
 for i in range(13):
  var x := float(i) * 205.0
  var h := 135.0 + float((i * 43) % 170)
  draw_rect(Rect2(x, 84.0 + float(i % 3) * 14.0, 180.0, 390.0), Color(0.025, 0.050, 0.078))
  draw_rect(Rect2(x + 12.0, 98.0 + float(i % 3) * 14.0, 154.0, 354.0), Color(0.045, 0.095, 0.13, 0.82))
  draw_line(Vector2(x + 90.0, 98.0), Vector2(x + 90.0, 450.0), Color(0.31, 0.40, 0.45, 0.54), 3.0)
  for row in range(5):
   for col in range(3):
    var lit := (i * 3 + row * 5 + col) % 7 < 2
    if lit:
     draw_rect(Rect2(x + 23.0 + float(col) * 43.0, 125.0 + float(row) * 57.0, 15.0, 24.0), Color(0.91, 0.69, 0.40, 0.30))
 # Interior ceiling, columns and clean corporate surfaces.
 draw_rect(Rect2(0.0, 0.0, 2600.0, 74.0), Color(0.025, 0.039, 0.057))
 draw_line(Vector2(0.0, 74.0), Vector2(2600.0, 74.0), Color(0.34, 0.42, 0.47), 4.0)
 for i in range(8):
  var x := 120.0 + float(i) * 340.0
  draw_rect(Rect2(x, 76.0, 18.0, 478.0), Color(0.055, 0.078, 0.10))
  draw_rect(Rect2(x - 9.0, 74.0, 36.0, 8.0), GOLD)
  draw_rect(Rect2(x - 12.0, 548.0, 42.0, 24.0), Color(0.08, 0.11, 0.14))
 # Floor, panels and carpet lines.
 draw_rect(Rect2(0.0, 580.0, 2600.0, 140.0), Color(0.055, 0.070, 0.087))
 draw_line(Vector2(0.0, 580.0), Vector2(2600.0, 580.0), Color(0.50, 0.53, 0.52), 5.0)
 for x in range(0, 2600, 180):
  draw_line(Vector2(float(x), 604.0), Vector2(float(x + 70), 604.0), Color(0.15, 0.20, 0.24), 2.0)
 # Surveillance terminal at the far end of the floor.
 draw_rect(Rect2(1850.0, 300.0, 620.0, 230.0), Color(0.012, 0.025, 0.042))
 draw_rect(Rect2(1850.0, 300.0, 620.0, 230.0), GOLD, false, 3.0)
 draw_string(ThemeDB.fallback_font, Vector2(1890.0, 344.0), "FISK SECURITY  /  LOCAL ARCHIVE", HORIZONTAL_ALIGNMENT_LEFT, 540.0, 20, Color(0.92, 0.82, 0.65))
 for i in range(4):
  var sx := 1888.0 + float(i) * 137.0
  draw_rect(Rect2(sx, 366.0, 118.0, 82.0), Color(0.018, 0.075, 0.095))
  draw_rect(Rect2(sx, 366.0, 118.0, 82.0), Color(0.29, 0.55, 0.61, 0.82), false, 2.0)
  draw_line(Vector2(sx + 10.0, 432.0), Vector2(sx + 108.0, 380.0), Color(0.45, 0.78, 0.83, 0.5), 2.0)
  draw_circle(Vector2(sx + 60.0, 407.0), 6.0, Color(0.9, 0.22, 0.16, 0.7 + 0.18 * sin(_clock * 2.0 + float(i))))
 draw_rect(Rect2(1920.0, 467.0, 480.0, 7.0), Color(0.23, 0.34, 0.39))
 # Archive cabinets and a locked side-office door.
 for i in range(4):
  var x := 490.0 + float(i) * 285.0
  draw_rect(Rect2(x, 392.0, 170.0, 180.0), Color(0.075, 0.093, 0.11))
  draw_rect(Rect2(x, 392.0, 170.0, 180.0), Color(0.30, 0.36, 0.39), false, 3.0)
  for shelf in range(4):
   draw_line(Vector2(x + 14.0, 424.0 + float(shelf) * 35.0), Vector2(x + 156.0, 424.0 + float(shelf) * 35.0), Color(0.25, 0.31, 0.35), 2.0)
  draw_circle(Vector2(x + 149.0, 486.0), 3.0, GOLD)
 draw_rect(Rect2(70.0, 240.0, 220.0, 340.0), Color(0.026, 0.043, 0.058))
 draw_rect(Rect2(70.0, 240.0, 220.0, 340.0), Color(0.43, 0.48, 0.48), false, 4.0)
 draw_rect(Rect2(94.0, 265.0, 172.0, 282.0), Color(0.07, 0.11, 0.14))
 draw_line(Vector2(235.0, 410.0), Vector2(235.0, 455.0), GOLD, 5.0)
 draw_string(ThemeDB.fallback_font, Vector2(107.0, 228.0), "AUTHORIZED", HORIZONTAL_ALIGNMENT_LEFT, 175.0, 13, Color(0.82, 0.74, 0.59))
