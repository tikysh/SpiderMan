extends Node2D
class_name FiskArchiveFloor

const INK := Color(0.008, 0.014, 0.024)
const GLASS := Color(0.12, 0.23, 0.31)
const GOLD := Color(0.70, 0.54, 0.34)

var _clock := 0.0
var _window_broken := false
var _recording_stage := 0
var _recording_interrupted := false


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


func break_window() -> void:
 if _window_broken:
  return
 _window_broken = true
 SoundFX.play_sfx("glass")
 queue_redraw()


func show_recording(stage: int) -> void:
 _recording_stage = clampi(stage, 0, 2)
 _recording_interrupted = false
 queue_redraw()


func interrupt_recording() -> void:
 _recording_interrupted = true
 _recording_stage = 0
 queue_redraw()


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
  if _recording_interrupted:
   draw_rect(Rect2(sx, 366.0, 118.0, 82.0), Color(0.004, 0.008, 0.014))
   draw_rect(Rect2(sx, 366.0, 118.0, 82.0), Color(0.54, 0.18, 0.16, 0.9), false, 2.0)
   for noise in range(7):
    var ny := 372.0 + float((noise * 11 + int(_clock * 29.0)) % 68)
    draw_line(Vector2(sx + 5.0, ny), Vector2(sx + 112.0, ny), Color(0.72, 0.20, 0.17, 0.26), 1.0)
   draw_string(ThemeDB.fallback_font, Vector2(sx + 12.0, 411.0), "SIGNAL LOST", HORIZONTAL_ALIGNMENT_LEFT, 100.0, 10, Color(1.0, 0.40, 0.29))
  else:
   draw_rect(Rect2(sx, 366.0, 118.0, 82.0), Color(0.018, 0.075, 0.095))
   draw_rect(Rect2(sx, 366.0, 118.0, 82.0), Color(0.29, 0.55, 0.61, 0.82), false, 2.0)
   draw_line(Vector2(sx + 10.0, 432.0), Vector2(sx + 108.0, 380.0), Color(0.45, 0.78, 0.83, 0.5), 2.0)
   draw_circle(Vector2(sx + 60.0, 407.0), 6.0, Color(0.9, 0.22, 0.16, 0.7 + 0.18 * sin(_clock * 2.0 + float(i))))
   if _recording_stage > 0 and i == 0:
    # Live CCTV preview: Fisk's broad silhouette faces Scorpion at the desk.
    draw_rect(Rect2(sx + 6.0, 373.0, 106.0, 65.0), Color(0.035, 0.055, 0.066))
    draw_circle(Vector2(sx + 84.0, 392.0), 9.0, Color(0.006, 0.010, 0.016))
    draw_rect(Rect2(sx + 72.0, 400.0, 25.0, 29.0), Color(0.008, 0.012, 0.020))
    draw_line(Vector2(sx + 76.0, 428.0), Vector2(sx + 69.0, 438.0), Color(0.008,0.012,0.020), 5.0)
    draw_line(Vector2(sx + 93.0, 428.0), Vector2(sx + 99.0, 438.0), Color(0.008,0.012,0.020), 5.0)
    draw_circle(Vector2(sx + 38.0, 400.0), 7.0, Color(0.18, 0.26, 0.31))
    draw_rect(Rect2(sx + 32.0, 406.0, 13.0, 24.0), Color(0.12,0.20,0.25))
    draw_line(Vector2(sx + 38.0, 430.0), Vector2(sx + 57.0, 434.0), Color(0.62,0.70,0.74), 2.0)
    draw_string(ThemeDB.fallback_font, Vector2(sx + 7.0, 380.0), "CAM 04  •  REC", HORIZONTAL_ALIGNMENT_LEFT, 108.0, 8, Color(1.0,0.35,0.27))
    if _recording_stage >= 2:
     # The second clip shows a body falling beside Fisk's desk.
     draw_line(Vector2(sx + 53.0, 415.0), Vector2(sx + 61.0, 430.0), Color(0.36,0.42,0.47), 4.0)
     draw_line(Vector2(sx + 61.0, 430.0), Vector2(sx + 72.0, 433.0), Color(0.36,0.42,0.47), 4.0)
 draw_rect(Rect2(1920.0, 467.0, 480.0, 7.0), Color(0.23, 0.34, 0.39))
 # Archive cabinets and a locked side-office door.
 for i in range(4):
  var x := 490.0 + float(i) * 285.0
  draw_rect(Rect2(x, 392.0, 170.0, 180.0), Color(0.075, 0.093, 0.11))
  draw_rect(Rect2(x, 392.0, 170.0, 180.0), Color(0.30, 0.36, 0.39), false, 3.0)
  for shelf in range(4):
   draw_line(Vector2(x + 14.0, 424.0 + float(shelf) * 35.0), Vector2(x + 156.0, 424.0 + float(shelf) * 35.0), Color(0.25, 0.31, 0.35), 2.0)
  draw_circle(Vector2(x + 149.0, 486.0), 3.0, GOLD)
 # High-rise window used by the escape beat: its frame and glass visibly shatter.
 draw_rect(Rect2(68.0, 215.0, 232.0, 350.0), Color(0.025, 0.041, 0.060))
 draw_rect(Rect2(68.0, 215.0, 232.0, 350.0), Color(0.48, 0.55, 0.57), false, 5.0)
 draw_rect(Rect2(88.0, 237.0, 192.0, 306.0), Color(0.05, 0.14, 0.20))
 if not _window_broken:
  draw_rect(Rect2(95.0, 244.0, 178.0, 292.0), Color(0.20, 0.43, 0.53, 0.62))
  draw_line(Vector2(184.0, 244.0), Vector2(184.0, 536.0), Color(0.53, 0.68, 0.73, 0.72), 5.0)
  draw_line(Vector2(95.0, 389.0), Vector2(273.0, 389.0), Color(0.53, 0.68, 0.73, 0.72), 5.0)
  draw_arc(Vector2(183.0, 389.0), 54.0 + 5.0 * sin(_clock * 2.0), 0.0, TAU, 48, Color(0.58, 0.79, 0.86, 0.20), 2.0)
 else:
  draw_polygon(PackedVector2Array([Vector2(95.0,244.0),Vector2(168.0,252.0),Vector2(146.0,339.0),Vector2(98.0,365.0)]), PackedColorArray([Color(0.17,0.35,0.44,0.42)]))
  draw_polygon(PackedVector2Array([Vector2(191.0,248.0),Vector2(273.0,244.0),Vector2(258.0,350.0),Vector2(204.0,374.0)]), PackedColorArray([Color(0.17,0.35,0.44,0.42)]))
  draw_polygon(PackedVector2Array([Vector2(98.0,408.0),Vector2(162.0,378.0),Vector2(178.0,536.0),Vector2(120.0,534.0)]), PackedColorArray([Color(0.17,0.35,0.44,0.38)]))
  draw_polygon(PackedVector2Array([Vector2(190.0,400.0),Vector2(267.0,370.0),Vector2(271.0,536.0),Vector2(202.0,534.0)]), PackedColorArray([Color(0.17,0.35,0.44,0.38)]))
  for shard in range(12):
   var sx := 104.0 + float((shard * 37) % 158)
   var sy := 257.0 + float((shard * 53) % 260)
   draw_line(Vector2(sx, sy), Vector2(sx + float((shard % 3) * 7 - 5), sy + 15.0), Color(0.72,0.88,0.92,0.58), 2.0)
 draw_string(ThemeDB.fallback_font, Vector2(107.0, 203.0), "10TH FLOOR  /  FISK TOWER", HORIZONTAL_ALIGNMENT_LEFT, 190.0, 13, Color(0.82, 0.74, 0.59))
