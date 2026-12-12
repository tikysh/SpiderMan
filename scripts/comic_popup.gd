extends Node2D

var text_str: String = "POW!"
var fill_color: Color = Color(1.0, 0.9, 0.15)
var is_speech: bool = false
var lifetime: float = 0.75
var float_speed: float = 55.0

var _label: Label
var _age: float = 0.0
var _tilt: float = 0.0


func setup(pos: Vector2, msg: String, color: Color = Color(1.0, 0.9, 0.15), speech: bool = false, duration: float = 0.85) -> void:
	global_position = pos
	text_str = msg
	fill_color = color
	is_speech = speech
	lifetime = duration
	_tilt = randf_range(-0.14, 0.14) if not speech else 0.0


func _ready() -> void:
	z_index = 50
	rotation = _tilt

	_label = Label.new()
	_label.text = text_str
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", 18 if is_speech else 28)
	_label.add_theme_color_override("font_color", Color.BLACK if is_speech else fill_color)
	_label.add_theme_color_override("font_outline_color", Color.WHITE if is_speech else Color.BLACK)
	_label.add_theme_constant_override("outline_size", 2 if is_speech else 8)
	add_child(_label)

	await get_tree().process_frame
	if is_instance_valid(_label):
		_label.position = -_label.size * 0.5
	queue_redraw()

	scale = Vector2(0.3, 0.3)
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "scale", Vector2.ONE, 0.16)


func _draw() -> void:
	if is_speech and is_instance_valid(_label):
		var pad := Vector2(14, 8)
		var rect := Rect2(-_label.size * 0.5 - pad, _label.size + pad * 2.0)
		draw_rect(rect, Color.WHITE, true)
		draw_rect(rect, Color.BLACK, false, 3.0)
		var tail := PackedVector2Array([
			Vector2(-8, rect.end.y - 1),
			Vector2(0, rect.end.y + 12),
			Vector2(10, rect.end.y - 1),
		])
		draw_polygon(tail, PackedColorArray([Color.WHITE]))
		draw_polyline(tail, Color.BLACK, 3.0)
	elif not is_speech:
		var pts := PackedVector2Array()
		var spikes := 10
		for i in range(spikes * 2):
			var angle := float(i) * PI / float(spikes)
			var r := 38.0 if i % 2 == 0 else 22.0
			pts.append(Vector2(cos(angle) * r * 1.4, sin(angle) * r * 0.85))
		draw_polygon(pts, PackedColorArray([Color(1, 1, 1, 0.18)]))


func _process(delta: float) -> void:
	_age += delta
	position.y -= (20.0 if is_speech else float_speed) * delta
	if _age >= lifetime * 0.65:
		var t := (_age - lifetime * 0.65) / (lifetime * 0.35)
		modulate.a = clampf(1.0 - t, 0.0, 1.0)
	if _age >= lifetime:
		queue_free()
