extends Node2D
class_name FiskNoteVisual

## Peter's pre-written Kingpin roast sheet. Attached to the existing Spider-Man actor.

const PAPER := Color(0.96, 0.92, 0.81)
const PAPER_SHADOW := Color(0.79, 0.73, 0.60)
const INK := Color(0.025, 0.035, 0.05)
const RED_INK := Color(0.72, 0.15, 0.17)

var _clock := 0.0
var _base_rotation := -0.055
var _base_position := Vector2(35.0, -138.0)


func _ready() -> void:
 z_index = 28
 position = _base_position
 rotation = _base_rotation
 queue_redraw()


func _process(delta: float) -> void:
 _clock += delta
 rotation = lerp_angle(rotation, _base_rotation + sin(_clock * 2.2) * 0.018, clampf(delta * 7.0, 0.0, 1.0))
 position.y = _base_position.y + sin(_clock * 2.8) * 1.4
 queue_redraw()


func _draw() -> void:
 var paper := PackedVector2Array([
  Vector2(-42.0, -62.0), Vector2(36.0, -58.0),
  Vector2(43.0, 61.0), Vector2(-39.0, 65.0)
 ])
 draw_colored_polygon(paper, PAPER)
 draw_polyline(PackedVector2Array([paper[0], paper[1], paper[2], paper[3], paper[0]]), INK, 3.2, true)
 draw_polygon(PackedVector2Array([
  Vector2(22.0, -59.0), Vector2(36.0, -58.0), Vector2(38.0, -42.0)
 ]), PackedColorArray([PAPER_SHADOW]))
 draw_line(Vector2(22.0, -59.0), Vector2(38.0, -42.0), INK, 1.6, true)

 draw_string(ThemeDB.fallback_font, Vector2(-30.0, -39.0), "ДЛЯ ФИСКА", HORIZONTAL_ALIGNMENT_LEFT, 70.0, 10, INK)
 draw_line(Vector2(-30.0, -34.0), Vector2(28.0, -32.0), RED_INK, 1.7, true)

 for row in range(4):
  var y := -19.0 + float(row) * 17.0
  draw_string(ThemeDB.fallback_font, Vector2(-29.0, y), "%d." % (row + 1), HORIZONTAL_ALIGNMENT_LEFT, 14.0, 8, RED_INK)
  var widths := [48.0, 39.0, 52.0, 43.0]
  draw_line(Vector2(-10.0, y - 3.0), Vector2(-10.0 + float(widths[row]), y - 3.0), INK, 1.8, true)
  draw_line(Vector2(-10.0, y + 2.0), Vector2(-10.0 + float(widths[row]) * 0.72, y + 2.0), PAPER_SHADOW, 1.2, true)

 draw_circle(Vector2(23.0, 38.0), 8.0, RED_INK)
 draw_arc(Vector2(23.0, 38.0), 8.0, 0.0, TAU, 22, INK, 1.3)
 draw_line(Vector2(20.0, 36.0), Vector2(17.0, 33.0), Color.WHITE, 2.0, true)
 draw_line(Vector2(26.0, 36.0), Vector2(29.0, 33.0), Color.WHITE, 2.0, true)
 for side in [-1.0, 1.0]:
  for offset in [-1.0, 0.0, 1.0]:
   draw_line(Vector2(23.0 + side * 6.0, 40.0), Vector2(23.0 + side * (13.0 + absf(offset) * 2.0), 38.0 + offset * 7.0), INK, 1.0, true)

 draw_string(ThemeDB.fallback_font, Vector2(-30.0, 56.0), "НЕ ЗАБЫТЬ УЛЫБАТЬСЯ", HORIZONTAL_ALIGNMENT_LEFT, 75.0, 6, Color(0.22, 0.25, 0.27))
