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
 # A real, visible DVD silhouette with the data-side ring and hub.
 draw_circle(Vector2(0.0, 0.0), 35.0, Color(0.70, 0.75, 0.80))
 draw_circle(Vector2(0.0, 0.0), 32.0, Color(0.12, 0.18, 0.24))
 draw_circle(Vector2(0.0, 0.0), 27.0, Color(0.62, 0.73, 0.80))
 draw_circle(Vector2(0.0, 0.0), 22.0, Color(0.18, 0.28, 0.35))
 draw_circle(Vector2(0.0, 0.0), 8.0, Color(0.035, 0.052, 0.070))
 draw_arc(Vector2.ZERO, 29.0, 0.12, 2.25, 48, Color(0.93, 0.58, 0.34, 0.62), 2.0)
 draw_arc(Vector2.ZERO, 25.0, 2.35, 5.7, 48, Color(0.40, 0.78, 0.88, 0.42), 1.4)
 draw_string(ThemeDB.fallback_font, Vector2(-14.0, -12.0), "DVD", HORIZONTAL_ALIGNMENT_CENTER, 28.0, 8, Color(0.90, 0.94, 0.95))
 if cracked:
  # Hairline fracture starts at the outer edge and stops before the data hub.
  var crack := PackedVector2Array([
   Vector2(31.0, -7.0), Vector2(23.0, -3.0), Vector2(20.0, 5.0),
   Vector2(13.0, 7.0), Vector2(10.0, 13.0), Vector2(4.0, 15.0)
  ])
  draw_polyline(crack, Color(0.008, 0.012, 0.020), 3.0)
  draw_polyline(crack, Color(0.95, 0.90, 0.78, 0.95), 1.2)
  draw_line(Vector2(20.0, 5.0), Vector2(25.0, 13.0), Color(0.90, 0.90, 0.82, 0.9), 1.0)
