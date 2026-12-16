extends Node2D

var time_source: Node2D = null
var _backdrop_material: ShaderMaterial = null
var _palette_refresh := 0.0


func _ready() -> void:
	z_index = -7
	var backdrop := get_node_or_null("Backdrop") as Sprite2D
	if is_instance_valid(backdrop):
		_backdrop_material = backdrop.material as ShaderMaterial
	_refresh_sky()


func _process(delta: float) -> void:
	_palette_refresh -= delta
	if _palette_refresh <= 0.0:
		_palette_refresh = 0.12
		_refresh_sky()


func _refresh_sky() -> void:
	if not is_instance_valid(_backdrop_material):
		return
	var palette: Dictionary = {}
	if is_instance_valid(time_source) and time_source.has_method("get_sky_palette"):
		palette = time_source.call("get_sky_palette")
	var top: Color = palette.get("top", Color(0.18, 0.38, 0.72))
	var mid: Color = palette.get("mid", Color(0.35, 0.48, 0.72))
	var night := float(palette.get("night", 0.0))
	var warm := float(palette.get("warm", 0.0))
	var tint := Color(
		clampf(top.r * 1.85 + mid.r * 0.18, 0.28, 1.3),
		clampf(top.g * 1.75 + mid.g * 0.16, 0.28, 1.3),
		clampf(top.b * 1.46 + mid.b * 0.16, 0.32, 1.35),
		1.0
	)
	_backdrop_material.set_shader_parameter("sky_tint", tint)
	_backdrop_material.set_shader_parameter("night_strength", clampf(night, 0.0, 1.0))
	_backdrop_material.set_shader_parameter("warm_strength", clampf(warm, 0.0, 1.0))
