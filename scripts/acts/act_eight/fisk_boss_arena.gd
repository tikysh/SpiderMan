extends Node2D
class_name FiskBossArena

const INK := Color(0.008, 0.012, 0.022)
const STEEL := Color(0.17, 0.23, 0.30)
const GOLD := Color(0.72, 0.56, 0.34)

var _clock := 0.0
var _damage := [0.0, 0.0, 0.0]
var _broken := [false, false, false]
var _flash := [0.0, 0.0, 0.0]
var _lightning_timer := 4.2
var _lightning_flash := 0.0
var _lightning_variant := 0
var _impact_flash := 0.0
var _impact_strength := 0.0
var _thunder_delay := 0.0
var _thunder_pending := false


func _ready() -> void:
 z_index = -8
 _build_collision()
 queue_redraw()


func _process(delta: float) -> void:
 _clock += delta
 _lightning_timer -= delta
 _lightning_flash = maxf(0.0, _lightning_flash - delta * 2.8)
 _impact_flash = maxf(0.0, _impact_flash - delta * 5.5)
 if _thunder_pending:
  _thunder_delay -= delta
  if _thunder_delay <= 0.0:
   _thunder_pending = false
   SoundFX.play_story_sfx("thunder", 0.035, -8.5)
 for i in range(_flash.size()):
  _flash[i] = maxf(0.0, _flash[i] - delta)
 if _lightning_timer <= 0.0:
  trigger_lightning(randi_range(0, 2))
  _lightning_timer = randf_range(5.2, 8.6)
 queue_redraw()


func trigger_lightning(variant: int = -1) -> void:
 _lightning_variant = randi_range(0, 2) if variant < 0 else posmod(variant, 3)
 _lightning_flash = 0.34
 _thunder_delay = randf_range(0.22, 0.42)
 _thunder_pending = true
 if get_parent() != null and get_parent().has_method("add_shake"):
  get_parent().call("add_shake", 2.6)


func trigger_impact_flash(strength: float = 0.6) -> void:
 _impact_strength = clampf(strength, 0.0, 1.0)
 _impact_flash = maxf(_impact_flash, 0.11 + _impact_strength * 0.08)
 queue_redraw()


func get_billboard_world_position() -> Vector2:
 return to_global(get_billboard_local_rect().get_center())


func get_billboard_local_rect() -> Rect2:
 return Rect2(414.0, 194.0, 462.0, 178.0)


func get_billboard_host_rect() -> Rect2:
 return Rect2(390.0, 78.0, 510.0, 506.0)


func get_background_draw_height() -> float:
 return 960.0


func get_lightning_world_position() -> Vector2:
 var x_values := [410.0, 2210.0, 1310.0]
 return to_global(Vector2(float(x_values[_lightning_variant]), 72.0))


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
 draw_rect(Rect2(0.0, 0.0, 2640.0, 960.0), Color(0.012, 0.019, 0.035))
 # Brief light from lightning and heavy impacts is painted into the arena
 # itself: these are world-space surfaces, not screen-fixed overlays.
 if _lightning_flash > 0.0:
  draw_rect(Rect2(0.0, 0.0, 2640.0, 960.0), Color(0.56, 0.72, 0.94, _lightning_flash * 0.20))
 if _impact_flash > 0.0:
  draw_rect(Rect2(0.0, 0.0, 2640.0, 960.0), Color(0.72, 0.82, 0.96, _impact_flash * (0.08 + _impact_strength * 0.14)))
 _draw_lightning()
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
 # Large foreground skyline silhouettes give the fight a deeper Manhattan scale.
 var towers := [
  {"rect": Rect2(72.0, 112.0, 188.0, 472.0), "color": Color(0.015, 0.027, 0.047)},
  {"rect": Rect2(292.0, 64.0, 226.0, 520.0), "color": Color(0.020, 0.035, 0.060)},
  {"rect": Rect2(1580.0, 82.0, 170.0, 502.0), "color": Color(0.014, 0.026, 0.048)},
  {"rect": Rect2(2290.0, 138.0, 242.0, 446.0), "color": Color(0.020, 0.032, 0.056)}
 ]
 for tower in towers:
  var tower_rect: Rect2 = tower["rect"]
  draw_rect(tower_rect, tower["color"])
  draw_rect(tower_rect, Color(0.004, 0.008, 0.016), false, 5.0)
  for row in range(8):
   for column in range(3):
    var lit := (row * 7 + column * 5 + int(tower_rect.position.x)) % 9 < 4
    if lit:
     draw_rect(Rect2(tower_rect.position.x + 24.0 + float(column) * 52.0, tower_rect.position.y + 24.0 + float(row) * 53.0, 20.0, 29.0), Color(0.84, 0.68, 0.48, 0.35))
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
 # World-space Daily Bugle media facade. The head sway and mouth animation
 # are drawn at fixed arena coordinates, so camera movement reveals new world
 # space instead of dragging this display across the screen.
 _draw_daily_bugle_building()
 _draw_jjj_billboard()
 # Antenna, cranes and safety lights.
 for i in range(6):
  var lx := 110.0 + float(i) * 482.0
  var pulse := 0.58 + 0.28 * sin(_clock * 2.4 + float(i))
  draw_circle(Vector2(lx, 492.0), 7.0, Color(1.0, 0.42, 0.18, pulse))
  draw_circle(Vector2(lx, 492.0), 18.0, Color(1.0, 0.36, 0.14, 0.10 * pulse))
 # Roof deck and fixed architectural landmarks.
 draw_rect(Rect2(0.0, 584.0, 2640.0, 376.0), Color(0.055, 0.073, 0.095))
 draw_line(Vector2(0.0, 584.0), Vector2(2640.0, 584.0), Color(0.43, 0.50, 0.55), 6.0)
 draw_line(Vector2(0.0, 602.0), Vector2(2640.0, 602.0), Color(0.018, 0.027, 0.039), 4.0)
 for lane_row in range(5):
  var lane_y := 621.0 + float(lane_row) * 76.0
  for x in range(0, 2640, 92):
   var lane_alpha := 0.48 if lane_row == 0 else 0.22
   draw_line(Vector2(float(x), lane_y), Vector2(float(x + 38), lane_y), Color(0.30, 0.37, 0.42, lane_alpha), 3.0)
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


func _draw_lightning() -> void:
 if _lightning_flash <= 0.01:
  return
 var bolt_positions: Array[float] = [410.0, 2210.0, 1310.0]
 var bolt_x: float = bolt_positions[clampi(_lightning_variant, 0, bolt_positions.size() - 1)]
 var points := PackedVector2Array([
  Vector2(bolt_x, -18.0),
  Vector2(bolt_x - 30.0, 62.0),
  Vector2(bolt_x + 18.0, 112.0),
  Vector2(bolt_x - 46.0, 184.0),
  Vector2(bolt_x + 4.0, 225.0),
  Vector2(bolt_x - 62.0, 318.0)
 ])
 draw_polyline(points, Color(0.42, 0.65, 1.0, _lightning_flash * 0.42), 19.0, true)
 draw_polyline(points, Color(0.76, 0.88, 1.0, _lightning_flash * 0.96), 4.0, true)
 draw_line(points[2], points[2] + Vector2(82.0, 38.0), Color(0.66, 0.82, 1.0, _lightning_flash * 0.82), 3.0, true)
 draw_line(points[3], points[3] + Vector2(-72.0, 48.0), Color(0.66, 0.82, 1.0, _lightning_flash * 0.72), 2.5, true)


func _draw_daily_bugle_building() -> void:
 var host := get_billboard_host_rect()
 draw_rect(host, Color(0.014, 0.026, 0.047))
 draw_rect(host, Color(0.004, 0.008, 0.016), false, 7.0)
 draw_rect(Rect2(host.position + Vector2(10.0, 14.0), Vector2(host.size.x - 20.0, 12.0)), Color(0.16, 0.22, 0.29))
 # Tall window bays and steel ribs make the screen part of a proper tower facade.
 for row in range(7):
  for column in range(5):
   var wx := host.position.x + 20.0 + float(column) * 96.0
   var wy := host.position.y + 30.0 + float(row) * 63.0
   draw_rect(Rect2(wx, wy, 64.0, 36.0), Color(0.025, 0.055, 0.086))
   draw_rect(Rect2(wx + 5.0, wy + 5.0, 54.0, 26.0), Color(0.12, 0.19, 0.25, 0.72))
   draw_line(Vector2(wx + 5.0, wy + 7.0), Vector2(wx + 59.0, wy + 7.0), Color(0.28, 0.42, 0.52, 0.35), 2.0)
 for column in range(6):
  var rib_x := host.position.x + 10.0 + float(column) * 98.0
  draw_rect(Rect2(rib_x, host.position.y + 18.0, 8.0, host.size.y - 34.0), Color(0.075, 0.11, 0.15))
  draw_line(Vector2(rib_x + 4.0, host.position.y + 22.0), Vector2(rib_x + 4.0, host.position.y + host.size.y - 20.0), Color(0.26, 0.34, 0.40, 0.35), 2.0)
 # A roof lip and visible steel brackets physically tie the display to the tower.
 draw_rect(Rect2(host.position + Vector2(-8.0, -8.0), Vector2(host.size.x + 16.0, 18.0)), Color(0.12, 0.17, 0.22))
 var board := get_billboard_local_rect()
 for mount_x in [board.position.x + 22.0, board.end.x - 22.0]:
  draw_rect(Rect2(mount_x - 7.0, board.position.y - 16.0, 14.0, board.size.y + 40.0), Color(0.12, 0.17, 0.22))
  var brace_direction := 10.0 if mount_x < board.get_center().x else -10.0
  draw_line(Vector2(mount_x, board.end.y + 10.0), Vector2(mount_x + brace_direction, board.end.y + 38.0), Color(0.33, 0.40, 0.46), 6.0)
 draw_circle(Vector2(host.position.x + 32.0, host.position.y + 24.0), 5.0, Color(1.0, 0.22, 0.16, 0.9))
 draw_circle(Vector2(host.end.x - 32.0, host.position.y + 24.0), 5.0, Color(1.0, 0.22, 0.16, 0.9))


func _draw_jjj_billboard() -> void:
 var board := get_billboard_local_rect()
 # Deep casing, rear shadow and emissive edge make this a real city display.
 draw_rect(board.grow(16.0), Color(0.002, 0.004, 0.009, 0.96))
 draw_rect(board.grow(7.0), Color(0.12, 0.17, 0.22))
 draw_rect(board, Color(0.012, 0.025, 0.039))
 draw_rect(board, Color(0.49, 0.63, 0.70), false, 4.0)
 var header := Rect2(board.position + Vector2(8.0, 8.0), Vector2(board.size.x - 16.0, 37.0))
 draw_rect(header, Color(0.70, 0.10, 0.12))
 draw_string(ThemeDB.fallback_font, header.position + Vector2(16.0, 27.0), "DAILY BUGLE", HORIZONTAL_ALIGNMENT_LEFT, 260.0, 24, Color(1.0, 0.97, 0.90))

 var portrait := Rect2(board.position + Vector2(16.0, 55.0), Vector2(130.0, 110.0))
 draw_rect(portrait, Color(0.025, 0.052, 0.073))
 draw_rect(portrait, Color(0.34, 0.53, 0.62), false, 2.0)
 var sway := sin(_clock * 1.25) * 4.0
 var head := portrait.position + Vector2(65.0 + sway, 55.0 + sin(_clock * 1.9) * 1.8)
 var talk := 0.5 + 0.5 * sin(_clock * 12.5)
 draw_circle(head, 36.0, Color(0.73, 0.55, 0.43))
 # Jameson's swept-back silver hair, sharp brows and animated jaw.
 draw_arc(head + Vector2(0.0, -5.0), 34.0, PI, TAU, 28, Color(0.78, 0.81, 0.81), 11.0, true)
 draw_line(head + Vector2(-33.0, -7.0), head + Vector2(-27.0, -27.0), Color(0.75, 0.78, 0.78), 8.0, true)
 draw_line(head + Vector2(-20.0, -25.0), head + Vector2(-4.0, -36.0), Color(0.84, 0.86, 0.85), 7.0, true)
 draw_line(head + Vector2(4.0, -35.0), head + Vector2(23.0, -29.0), Color(0.77, 0.80, 0.80), 7.0, true)
 draw_line(head + Vector2(25.0, -22.0), head + Vector2(34.0, -8.0), Color(0.72, 0.75, 0.76), 7.0, true)
 draw_line(head + Vector2(-21.0, -6.0), head + Vector2(-6.0, -9.0), Color(0.07, 0.045, 0.04), 4.0)
 draw_line(head + Vector2(6.0, -9.0), head + Vector2(21.0, -6.0), Color(0.07, 0.045, 0.04), 4.0)
 draw_circle(head + Vector2(-14.0, 1.0), 3.0, Color(0.015, 0.015, 0.018))
 draw_circle(head + Vector2(14.0, 1.0), 3.0, Color(0.015, 0.015, 0.018))
 draw_rect(Rect2(head + Vector2(-10.0, 15.0), Vector2(20.0, 3.0 + 8.0 * talk)), Color(0.13, 0.018, 0.022))
 draw_line(head + Vector2(-7.0, 14.0), head + Vector2(7.0, 14.0), Color(0.91, 0.76, 0.65), 1.5)

 var headline_x := board.position.x + 170.0
 draw_string(ThemeDB.fallback_font, Vector2(headline_x, board.position.y + 108.0), "SPIDER-MAN", HORIZONTAL_ALIGNMENT_LEFT, 275.0, 28, Color(0.98, 0.96, 0.88))
 draw_string(ThemeDB.fallback_font, Vector2(headline_x, board.position.y + 147.0), "MENACE OR HERO?", HORIZONTAL_ALIGNMENT_LEFT, 280.0, 21, Color(1.0, 0.38, 0.28))
 draw_rect(Rect2(headline_x, board.position.y + 157.0, 260.0, 4.0), Color(0.70, 0.10, 0.12))
 # Subtle scan lines give the surface an electronic, lit-pixel finish.
 for scan in range(4):
  var scan_y := board.position.y + 55.0 + float(scan) * 28.0
  draw_line(Vector2(board.position.x + 7.0, scan_y), Vector2(board.end.x - 7.0, scan_y), Color(0.58, 0.76, 0.82, 0.055), 1.0)
