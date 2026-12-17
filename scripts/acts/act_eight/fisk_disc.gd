extends Node2D
class_name FiskEvidenceDisc

var cracked := false
var _clock := 0.0


func set_cracked(enabled: bool = true) -> void:
 cracked = enabled
 queue_redraw()


func _process(delta: float) -> void:
 _clock += delta
 queue_redraw()


func _draw() -> void:
 # A compact SD memory card extracted from Peter's evidence camera.
 draw_polygon(PackedVector2Array([
  Vector2(-31.0, -35.0), Vector2(19.0, -35.0),
  Vector2(33.0, -21.0), Vector2(33.0, 35.0), Vector2(-31.0, 35.0)
 ]), PackedColorArray([Color(0.08, 0.12, 0.16)]))
 draw_polyline(PackedVector2Array([
  Vector2(-31.0, -35.0), Vector2(19.0, -35.0),
  Vector2(33.0, -21.0), Vector2(33.0, 35.0), Vector2(-31.0, 35.0), Vector2(-31.0, -35.0)
 ]), Color(0.70, 0.78, 0.80), 2.5, true)
 draw_rect(Rect2(-21.0, -29.0, 9.0, 9.0), Color(0.70, 0.75, 0.76))
 draw_rect(Rect2(-8.0, -29.0, 9.0, 9.0), Color(0.70, 0.75, 0.76))
 draw_rect(Rect2(5.0, -29.0, 9.0, 9.0), Color(0.70, 0.75, 0.76))
 draw_string(ThemeDB.fallback_font, Vector2(-22.0, 5.0), "FISK", HORIZONTAL_ALIGNMENT_LEFT, 46.0, 9, Color(0.85, 0.91, 0.90))
 draw_string(ThemeDB.fallback_font, Vector2(-22.0, 18.0), "RAW FILES", HORIZONTAL_ALIGNMENT_LEFT, 54.0, 6, Color(0.55, 0.76, 0.80))
 if cracked:
  var fracture := PackedVector2Array([
   Vector2(29.0, -17.0), Vector2(14.0, -8.0),
   Vector2(7.0, 1.0), Vector2(-2.0, 7.0), Vector2(-10.0, 22.0)
  ])
  draw_polyline(fracture, Color(0.005, 0.009, 0.014), 4.0, true)
  draw_polyline(fracture, Color(0.98, 0.91, 0.78), 1.3, true)
  draw_line(Vector2(7.0, 1.0), Vector2(17.0, 12.0), Color(0.95, 0.90, 0.79), 1.1)
