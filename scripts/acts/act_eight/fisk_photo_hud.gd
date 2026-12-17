extends Control
class_name FiskPhotoHud

var _feedback := ""
var _feedback_color := Color(0.82, 0.94, 1.0)
var _feedback_timer := 0.0
var _flash_timer := 0.0
var _photo_count := 0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 80
	queue_redraw()


func _process(delta: float) -> void:
	_feedback_timer = maxf(0.0, _feedback_timer - delta)
	_flash_timer = maxf(0.0, _flash_timer - delta)
	queue_redraw()


func set_photo_count(value: int) -> void:
	_photo_count = value
	queue_redraw()


func show_feedback(message: String, color: Color = Color(0.82, 0.94, 1.0)) -> void:
	_feedback = message
	_feedback_color = color
	_feedback_timer = 1.55
	queue_redraw()


func flash() -> void:
	_flash_timer = 0.11
	queue_redraw()


func _draw() -> void:
	var size := get_viewport_rect().size
	var center := size * 0.5
	var accent := Color(0.54, 0.90, 0.94, 0.86)
	draw_rect(Rect2(24.0, 24.0, 330.0, 78.0), Color(0.006, 0.014, 0.026, 0.78))
	draw_rect(Rect2(24.0, 24.0, 330.0, 78.0), accent, false, 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(42.0, 52.0), "FISK TOWER  /  EVIDENCE CAMERA", HORIZONTAL_ALIGNMENT_LEFT, 300.0, 13, Color(0.91, 0.94, 0.90))
	draw_string(ThemeDB.fallback_font, Vector2(42.0, 82.0), "R — УБРАТЬ  •  ПКМ — СНИМОК  •  A/D + SPACE", HORIZONTAL_ALIGNMENT_LEFT, 310.0, 9, Color(0.70, 0.82, 0.86))
	draw_string(ThemeDB.fallback_font, Vector2(size.x - 210.0, 48.0), "ФОТО  %d / 4" % _photo_count, HORIZONTAL_ALIGNMENT_LEFT, 180.0, 16, Color(0.91, 0.94, 0.90))
	var left := center.x - 185.0
	var right := center.x + 185.0
	var top := center.y - 124.0
	var bottom := center.y + 124.0
	var corner := 23.0
	for side in [-1.0, 1.0]:
		var x := left if side < 0.0 else right
		for vertical in [-1.0, 1.0]:
			var y := top if vertical < 0.0 else bottom
			draw_line(Vector2(x, y), Vector2(x + corner * side, y), accent, 3.0)
			draw_line(Vector2(x, y), Vector2(x, y + corner * vertical), accent, 3.0)
	draw_line(Vector2(center.x - 13.0, center.y), Vector2(center.x + 13.0, center.y), Color(1.0, 0.95, 0.75, 0.85), 1.6)
	draw_line(Vector2(center.x, center.y - 13.0), Vector2(center.x, center.y + 13.0), Color(1.0, 0.95, 0.75, 0.85), 1.6)
	draw_circle(center, 2.7, Color(1.0, 0.95, 0.75, 0.9))
	var camera_rect := Rect2(size.x - 184.0, size.y - 112.0, 132.0, 72.0)
	draw_rect(camera_rect, Color(0.020, 0.040, 0.057, 0.96))
	draw_rect(camera_rect, Color(0.56, 0.70, 0.75), false, 3.0)
	draw_rect(Rect2(size.x - 154.0, size.y - 128.0, 55.0, 17.0), Color(0.13, 0.19, 0.23))
	draw_circle(Vector2(size.x - 118.0, size.y - 76.0), 24.0, Color(0.09, 0.16, 0.21))
	draw_circle(Vector2(size.x - 118.0, size.y - 76.0), 15.0, Color(0.28, 0.62, 0.71))
	draw_circle(Vector2(size.x - 118.0, size.y - 76.0), 6.0, Color(0.015, 0.035, 0.052))
	draw_circle(Vector2(size.x - 75.0, size.y - 94.0), 5.0, Color(0.95, 0.30, 0.20))
	if _feedback_timer > 0.0:
		draw_rect(Rect2(center.x - 190.0, size.y - 183.0, 380.0, 36.0), Color(0.006, 0.014, 0.026, 0.86))
		draw_string(ThemeDB.fallback_font, Vector2(center.x - 174.0, size.y - 160.0), _feedback, HORIZONTAL_ALIGNMENT_CENTER, 348.0, 12, _feedback_color)
	if _flash_timer > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 1.0, 0.95, _flash_timer / 0.11 * 0.72))
