extends Node2D
class_name FiskPhotoEvidence

var evidence_id := ""
var evidence_title := ""
var evidence_kind := "contract"
var photographed := false


func configure(id: String, title: String, kind: String) -> void:
	evidence_id = id
	evidence_title = title
	evidence_kind = kind
	queue_redraw()


func set_photographed(value: bool) -> void:
	photographed = value
	queue_redraw()


func _draw() -> void:
	var paper := Color(0.90, 0.88, 0.78) if not photographed else Color(0.58, 0.75, 0.70)
	var ink := Color(0.025, 0.040, 0.060)
	draw_rect(Rect2(-78.0, -49.0, 156.0, 98.0), Color(0.018, 0.030, 0.044, 0.84))
	draw_rect(Rect2(-74.0, -46.0, 148.0, 92.0), paper)
	draw_rect(Rect2(-74.0, -46.0, 148.0, 92.0), Color(0.70, 0.54, 0.34), false, 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(-64.0, -27.0), evidence_title.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, 128.0, 9, ink)
	match evidence_kind:
		"contract":
			draw_string(ThemeDB.fallback_font, Vector2(-61.0, -8.0), "FISK REDEVELOPMENT", HORIZONTAL_ALIGNMENT_LEFT, 124.0, 8, ink)
			for row in range(3):
				draw_line(Vector2(-60.0, 4.0 + float(row) * 11.0), Vector2(49.0 - float(row) * 9.0, 4.0 + float(row) * 11.0), Color(0.19, 0.24, 0.28), 1.6)
			draw_line(Vector2(15.0, 34.0), Vector2(54.0, 25.0), Color(0.70, 0.12, 0.15), 2.3)
			draw_string(ThemeDB.fallback_font, Vector2(16.0, 42.0), "W. FISK", HORIZONTAL_ALIGNMENT_LEFT, 56.0, 8, Color(0.70, 0.12, 0.15))
		"ledger":
			draw_rect(Rect2(-61.0, -13.0, 122.0, 54.0), Color(0.055, 0.105, 0.13))
			draw_rect(Rect2(-61.0, -13.0, 122.0, 54.0), Color(0.36, 0.57, 0.59), false, 1.5)
			for row in range(3):
				var y := -3.0 + float(row) * 14.0
				draw_line(Vector2(-51.0, y), Vector2(51.0, y), Color(0.45, 0.72, 0.68, 0.85), 1.0)
				draw_string(ThemeDB.fallback_font, Vector2(-46.0, y + 9.0), ["SHELL A", "SHELL B", "FISK FUND"][row], HORIZONTAL_ALIGNMENT_LEFT, 92.0, 7, Color(0.72, 0.91, 0.84))
		"scorpion_order":
			draw_string(ThemeDB.fallback_font, Vector2(-60.0, -8.0), "PRIVATE SECURITY ORDER", HORIZONTAL_ALIGNMENT_LEFT, 120.0, 8, ink)
			draw_string(ThemeDB.fallback_font, Vector2(-58.0, 10.0), "SUBJECT: MAC GARGAN", HORIZONTAL_ALIGNMENT_LEFT, 120.0, 8, Color(0.68, 0.10, 0.13))
			draw_string(ThemeDB.fallback_font, Vector2(-58.0, 29.0), "PAYMENT APPROVED", HORIZONTAL_ALIGNMENT_LEFT, 120.0, 8, ink)
			draw_circle(Vector2(47.0, 28.0), 13.0, Color(0.68, 0.10, 0.13, 0.20))
			draw_arc(Vector2(47.0, 28.0), 13.0, 0.0, TAU, 28, Color(0.68, 0.10, 0.13), 1.8)
		"authorization":
			draw_string(ThemeDB.fallback_font, Vector2(-60.0, -8.0), "EXECUTIVE APPROVAL", HORIZONTAL_ALIGNMENT_LEFT, 120.0, 8, ink)
			draw_string(ThemeDB.fallback_font, Vector2(-58.0, 10.0), "COERCE CITY OFFICIALS", HORIZONTAL_ALIGNMENT_LEFT, 122.0, 8, Color(0.68, 0.10, 0.13))
			draw_line(Vector2(-56.0, 28.0), Vector2(50.0, 28.0), Color(0.28, 0.33, 0.37), 1.2)
			draw_string(ThemeDB.fallback_font, Vector2(-51.0, 42.0), "W. FISK  /  SIGNED", HORIZONTAL_ALIGNMENT_LEFT, 112.0, 8, Color(0.68, 0.10, 0.13))
	if photographed:
		draw_rect(Rect2(-74.0, -46.0, 148.0, 92.0), Color(0.08, 0.28, 0.20, 0.18))
		draw_string(ThemeDB.fallback_font, Vector2(-33.0, 56.0), "СНЯТО", HORIZONTAL_ALIGNMENT_LEFT, 68.0, 9, Color(0.35, 0.95, 0.65))
