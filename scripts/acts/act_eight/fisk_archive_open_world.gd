extends Node2D
class_name FiskArchiveOpenWorld

const WORLD_WIDTH := 5200.0
const FLOOR_Y := 600.0
const FLOOR_BODY_Y := 640.0
const INK := Color(0.006, 0.012, 0.020)
const PANEL := Color(0.035, 0.055, 0.073)
const GLASS := Color(0.12, 0.27, 0.34)
const GOLD := Color(0.78, 0.60, 0.35)
const CYAN := Color(0.26, 0.82, 0.94)

var _clock := 0.0
var _window_broken := false
var _recording_stage := 0
var _recording_interrupted := false


func _ready() -> void:
 name = "FiskArchiveOpenWorld"
 z_index = -8
 add_to_group("fisk_archive_open_world")
 _create_only_floor_collision()
 queue_redraw()


func is_open_archive_world() -> bool:
 return true


func get_world_width() -> float:
 return WORLD_WIDTH


func _create_only_floor_collision() -> void:
 # This is intentionally the only solid body in the whole archive map.
 # Shelves, desks, windows, doors and camera mounts are visual set dressing.
 var body := StaticBody2D.new()
 body.name = "OpenArchiveFloor"
 body.collision_layer = 1
 body.collision_mask = 0
 body.position = Vector2(WORLD_WIDTH * 0.5, FLOOR_BODY_Y)
 var shape := CollisionShape2D.new()
 shape.name = "FloorShape"
 var rectangle := RectangleShape2D.new()
 rectangle.size = Vector2(WORLD_WIDTH + 500.0, 80.0)
 shape.shape = rectangle
 body.add_child(shape)
 add_child(body)


func break_window() -> void:
 if _window_broken:
  return
 _window_broken = true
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
 # A single wide, continuous archive floor: no side walls, corridor blockers,
 # collision cabinets or hidden doors. The player can cross the entire level.
 draw_rect(Rect2(0.0, 0.0, WORLD_WIDTH, 720.0), Color(0.010, 0.020, 0.032))

 # Manhattan night skyline behind a continuous glass facade.
 for i in range(26):
  var x := float(i) * 205.0
  var h := 120.0 + float((i * 47) % 190)
  draw_rect(Rect2(x, 112.0 + float(i % 3) * 12.0, 188.0, 420.0), Color(0.018, 0.038, 0.060))
  draw_rect(Rect2(x + 10.0, 126.0 + float(i % 3) * 12.0, 168.0, 390.0), Color(0.035, 0.078, 0.105, 0.84))
  draw_line(Vector2(x + 94.0, 126.0), Vector2(x + 94.0, 516.0), Color(0.26, 0.40, 0.47, 0.42), 2.0)
  for row in range(5):
   for col in range(3):
    if (i * 5 + row * 3 + col) % 8 < 2:
     draw_rect(Rect2(x + 24.0 + float(col) * 48.0, 150.0 + float(row) * 66.0, 17.0, 26.0), Color(0.94, 0.68, 0.36, 0.27))

 # Open industrial ceiling; the beams are deliberately non-colliding art.
 draw_rect(Rect2(0.0, 0.0, WORLD_WIDTH, 78.0), Color(0.020, 0.034, 0.049))
 draw_line(Vector2(0.0, 78.0), Vector2(WORLD_WIDTH, 78.0), Color(0.30, 0.39, 0.44), 4.0)
 for i in range(14):
  var x := 90.0 + float(i) * 390.0
  draw_rect(Rect2(x, 80.0, 16.0, 82.0), Color(0.045, 0.069, 0.088))
  draw_rect(Rect2(x - 34.0, 78.0, 84.0, 8.0), GOLD.darkened(0.24))
  draw_line(Vector2(x + 8.0, 162.0), Vector2(x + 8.0, 218.0), Color(0.15, 0.22, 0.27), 5.0)

 # A broad, uninterrupted floor and clear visual route markers.
 draw_rect(Rect2(0.0, FLOOR_Y, WORLD_WIDTH, 120.0), Color(0.045, 0.062, 0.078))
 draw_line(Vector2(0.0, FLOOR_Y), Vector2(WORLD_WIDTH, FLOOR_Y), Color(0.54, 0.60, 0.62), 5.0)
 for x in range(0, int(WORLD_WIDTH), 150):
  draw_line(Vector2(float(x), 626.0), Vector2(float(x + 62), 626.0), Color(0.13, 0.19, 0.23), 2.0)
 for zone_x in [720.0, 2500.0, 4480.0]:
  draw_line(Vector2(zone_x - 180.0, 594.0), Vector2(zone_x + 180.0, 594.0), Color(0.20, 0.61, 0.70, 0.65), 3.0)

 # Loading bay and the broken-window escape point at the far left.
 draw_rect(Rect2(110.0, 210.0, 250.0, 360.0), Color(0.023, 0.045, 0.065))
 draw_rect(Rect2(110.0, 210.0, 250.0, 360.0), Color(0.44, 0.55, 0.60), false, 5.0)
 if not _window_broken:
  draw_rect(Rect2(132.0, 232.0, 206.0, 316.0), Color(0.17, 0.38, 0.49, 0.58))
  draw_line(Vector2(235.0, 232.0), Vector2(235.0, 548.0), Color(0.58, 0.73, 0.78, 0.72), 5.0)
  draw_line(Vector2(132.0, 390.0), Vector2(338.0, 390.0), Color(0.58, 0.73, 0.78, 0.72), 5.0)
 else:
  draw_polygon(PackedVector2Array([Vector2(132.0,232.0),Vector2(218.0,244.0),Vector2(194.0,348.0),Vector2(136.0,370.0)]), PackedColorArray([Color(0.18,0.42,0.54,0.45)]))
  draw_polygon(PackedVector2Array([Vector2(252.0,236.0),Vector2(338.0,232.0),Vector2(322.0,356.0),Vector2(264.0,380.0)]), PackedColorArray([Color(0.18,0.42,0.54,0.42)]))
  draw_polygon(PackedVector2Array([Vector2(134.0,410.0),Vector2(214.0,380.0),Vector2(226.0,548.0),Vector2(156.0,548.0)]), PackedColorArray([Color(0.18,0.42,0.54,0.38)]))
  draw_polygon(PackedVector2Array([Vector2(256.0,402.0),Vector2(334.0,378.0),Vector2(336.0,548.0),Vector2(270.0,548.0)]), PackedColorArray([Color(0.18,0.42,0.54,0.38)]))
  for shard in range(14):
   var sx := 140.0 + float((shard * 31) % 190)
   var sy := 248.0 + float((shard * 47) % 270)
   draw_line(Vector2(sx, sy), Vector2(sx + float((shard % 3) * 7 - 5), sy + 16.0), Color(0.75,0.90,0.95,0.62), 2.0)
 draw_string(ThemeDB.fallback_font, Vector2(118.0, 196.0), "LOADING BAY  /  EMERGENCY WINDOW", HORIZONTAL_ALIGNMENT_LEFT, 330.0, 14, Color(0.86, 0.77, 0.61))

 # Zone 01: service access. The console is scenery, not a collision object.
 draw_rect(Rect2(570.0, 354.0, 300.0, 215.0), PANEL)
 draw_rect(Rect2(570.0, 354.0, 300.0, 215.0), GOLD, false, 3.0)
 draw_string(ThemeDB.fallback_font, Vector2(592.0, 388.0), "SERVICE ACCESS", HORIZONTAL_ALIGNMENT_LEFT, 260.0, 18, GOLD)
 draw_rect(Rect2(606.0, 414.0, 230.0, 92.0), Color(0.012, 0.046, 0.064))
 draw_rect(Rect2(606.0, 414.0, 230.0, 92.0), CYAN.darkened(0.15), false, 2.0)
 for i in range(4):
  draw_rect(Rect2(622.0 + float(i) * 49.0, 430.0, 34.0, 58.0), Color(0.05, 0.20 + float(i) * 0.025, 0.24))
 draw_string(ThemeDB.fallback_font, Vector2(615.0, 535.0), "PANEL  /  ACCESS LOG", HORIZONTAL_ALIGNMENT_LEFT, 230.0, 11, Color(0.68, 0.81, 0.82))

 # Zone 02: open records hall with wide aisles. All shelving is decorative.
 for row in range(2):
  var y := 430.0 + float(row) * 78.0
  for col in range(5):
   var x := 1110.0 + float(col) * 260.0
   draw_rect(Rect2(x, y, 174.0, 62.0), Color(0.060, 0.082, 0.099))
   draw_rect(Rect2(x, y, 174.0, 62.0), Color(0.27, 0.35, 0.39), false, 2.0)
   for shelf in range(3):
    draw_line(Vector2(x + 10.0, y + 18.0 + float(shelf) * 17.0), Vector2(x + 164.0, y + 18.0 + float(shelf) * 17.0), Color(0.22, 0.29, 0.33), 1.5)
 draw_string(ThemeDB.fallback_font, Vector2(1110.0, 350.0), "OPEN RECORDS HALL  /  AISLES 01-10", HORIZONTAL_ALIGNMENT_LEFT, 950.0, 20, Color(0.76, 0.83, 0.85))
 draw_string(ThemeDB.fallback_font, Vector2(1110.0, 380.0), "WIDE WALKWAYS  •  NO LOCKED CORRIDORS", HORIZONTAL_ALIGNMENT_LEFT, 950.0, 13, Color(0.37, 0.70, 0.75))

 # Zone 03: observation gallery with three visible camera feeds.
 draw_rect(Rect2(2300.0, 310.0, 500.0, 250.0), Color(0.018, 0.034, 0.048))
 draw_rect(Rect2(2300.0, 310.0, 500.0, 250.0), GOLD.darkened(0.10), false, 3.0)
 draw_string(ThemeDB.fallback_font, Vector2(2330.0, 346.0), "OBSERVATION GALLERY", HORIZONTAL_ALIGNMENT_LEFT, 440.0, 19, GOLD)
 for i in range(3):
  var sx := 2330.0 + float(i) * 145.0
  draw_rect(Rect2(sx, 372.0, 126.0, 104.0), Color(0.015, 0.075, 0.092))
  draw_rect(Rect2(sx, 372.0, 126.0, 104.0), CYAN.darkened(0.22), false, 2.0)
  draw_line(Vector2(sx + 12.0, 455.0), Vector2(sx + 112.0, 392.0), Color(0.38, 0.72, 0.77, 0.60), 2.0)
  draw_circle(Vector2(sx + 63.0, 424.0), 6.0, Color(1.0, 0.27, 0.18, 0.8))
  draw_string(ThemeDB.fallback_font, Vector2(sx + 12.0, 494.0), "CAM 0%d" % (i + 1), HORIZONTAL_ALIGNMENT_LEFT, 108.0, 11, CYAN)
 draw_string(ThemeDB.fallback_font, Vector2(2330.0, 532.0), "WEB THE CAMERAS TO CUT THE ALARM", HORIZONTAL_ALIGNMENT_LEFT, 440.0, 11, Color(0.66, 0.78, 0.79))

 # Open cross-aisles and more non-solid archive shelving to the right.
 for col in range(4):
  var x := 3020.0 + float(col) * 275.0
  draw_rect(Rect2(x, 438.0, 190.0, 132.0), Color(0.052, 0.073, 0.090))
  draw_rect(Rect2(x, 438.0, 190.0, 132.0), Color(0.27, 0.34, 0.38), false, 2.0)
  for shelf in range(4):
   draw_line(Vector2(x + 12.0, 462.0 + float(shelf) * 26.0), Vector2(x + 178.0, 462.0 + float(shelf) * 26.0), Color(0.22, 0.29, 0.33), 1.5)

 # Zone 04: original CCTV terminal and DVD extraction station.
 draw_rect(Rect2(4210.0, 278.0, 850.0, 290.0), Color(0.012, 0.025, 0.041))
 draw_rect(Rect2(4210.0, 278.0, 850.0, 290.0), GOLD, false, 3.0)
 draw_string(ThemeDB.fallback_font, Vector2(4245.0, 316.0), "FISK SECURITY  /  LOCAL CCTV ARCHIVE", HORIZONTAL_ALIGNMENT_LEFT, 780.0, 19, GOLD)
 for i in range(4):
  var sx := 4245.0 + float(i) * 190.0
  if _recording_interrupted:
   draw_rect(Rect2(sx, 342.0, 166.0, 120.0), Color(0.004, 0.008, 0.014))
   draw_rect(Rect2(sx, 342.0, 166.0, 120.0), Color(0.58, 0.20, 0.17, 0.9), false, 2.0)
   for noise in range(8):
    var ny := 350.0 + float((noise * 13 + int(_clock * 31.0)) % 100)
    draw_line(Vector2(sx + 8.0, ny), Vector2(sx + 158.0, ny), Color(0.76, 0.20, 0.17, 0.24), 1.0)
   draw_string(ThemeDB.fallback_font, Vector2(sx + 14.0, 405.0), "SIGNAL LOST", HORIZONTAL_ALIGNMENT_LEFT, 140.0, 11, Color(1.0, 0.40, 0.29))
  else:
   draw_rect(Rect2(sx, 342.0, 166.0, 120.0), Color(0.018, 0.075, 0.095))
   draw_rect(Rect2(sx, 342.0, 166.0, 120.0), Color(0.29, 0.55, 0.61, 0.82), false, 2.0)
   draw_line(Vector2(sx + 12.0, 450.0), Vector2(sx + 154.0, 354.0), Color(0.45, 0.78, 0.83, 0.5), 2.0)
   draw_circle(Vector2(sx + 84.0, 404.0), 7.0, Color(0.9, 0.22, 0.16, 0.7 + 0.18 * sin(_clock * 2.0 + float(i))))
   if _recording_stage > 0 and i == 0:
    # Clip one: Fisk giving Scorpion orders. Clip two: Fisk kills a subordinate.
    draw_rect(Rect2(sx + 92.0, 362.0, 38.0, 78.0), Color(0.008, 0.012, 0.020))
    draw_circle(Vector2(sx + 111.0, 357.0), 13.0, Color(0.006, 0.010, 0.016))
    draw_rect(Rect2(sx + 34.0, 390.0, 22.0, 55.0), Color(0.12, 0.20, 0.25))
    draw_circle(Vector2(sx + 45.0, 382.0), 10.0, Color(0.18, 0.26, 0.31))
    draw_string(ThemeDB.fallback_font, Vector2(sx + 10.0, 355.0), "CAM 04  •  REC", HORIZONTAL_ALIGNMENT_LEFT, 150.0, 9, Color(1.0,0.35,0.27))
    if _recording_stage >= 2:
     draw_line(Vector2(sx + 54.0, 416.0), Vector2(sx + 78.0, 443.0), Color(0.36,0.42,0.47), 5.0)
     draw_line(Vector2(sx + 78.0, 443.0), Vector2(sx + 104.0, 450.0), Color(0.36,0.42,0.47), 5.0)
 draw_rect(Rect2(4260.0, 486.0, 740.0, 10.0), Color(0.23, 0.34, 0.39))
 draw_string(ThemeDB.fallback_font, Vector2(4260.0, 538.0), "ORIGINAL DISC DOCK  /  EVIDENCE COPY", HORIZONTAL_ALIGNMENT_LEFT, 740.0, 12, CYAN)

 # Direction signs on the floor make the main route obvious.
 draw_string(ThemeDB.fallback_font, Vector2(520.0, 88.0), "01  SERVICE ACCESS", HORIZONTAL_ALIGNMENT_LEFT, 340.0, 15, GOLD)
 draw_string(ThemeDB.fallback_font, Vector2(2280.0, 88.0), "02  OBSERVATION", HORIZONTAL_ALIGNMENT_LEFT, 380.0, 15, CYAN)
 draw_string(ThemeDB.fallback_font, Vector2(4190.0, 88.0), "03  ORIGINAL CCTV / DVD", HORIZONTAL_ALIGNMENT_LEFT, 640.0, 15, GOLD)
 draw_string(ThemeDB.fallback_font, Vector2(70.0, 692.0), "FISK TOWER  /  10TH FLOOR ARCHIVE", HORIZONTAL_ALIGNMENT_LEFT, 420.0, 12, Color(0.45, 0.55, 0.60))
