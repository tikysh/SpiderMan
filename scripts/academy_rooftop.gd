extends Node2D

const CityLayerScript := preload("res://scripts/academy_rooftop_city_layer.gd")

const LAYER_SETUP := [
	{"name": "Sky", "kind": 0, "parallax": 0.00, "z": -4},
	{"name": "FarCity", "kind": 1, "parallax": 0.025, "z": -3},
	{"name": "MidCity", "kind": 2, "parallax": 0.07, "z": -2},
	{"name": "Roofline", "kind": 3, "parallax": 0.16, "z": -1},
]

var time_source: Node2D = null
var camera_ref: Camera2D = null
var player_ref: Node2D = null

var _layers: Dictionary = {}
var _palette_refresh := 0.0
var _camera_anchor := Vector2.ZERO
var _camera_anchor_ready := false


func _ready() -> void:
	z_index = -7
	_resolve_world_references()
	_build_city_layers()
	_refresh_sky()


func _process(delta: float) -> void:
	_update_camera_follow(delta)
	_palette_refresh -= delta
	if _palette_refresh <= 0.0:
		_palette_refresh = 0.10
		_refresh_sky()


func _resolve_world_references() -> void:
	if not is_instance_valid(camera_ref) and is_instance_valid(time_source):
		var linked_camera: Variant = time_source.get("camera_ref")
		if linked_camera is Camera2D:
			camera_ref = linked_camera as Camera2D


func _build_city_layers() -> void:
	for setup in LAYER_SETUP:
		var layer := Node2D.new()
		layer.name = str(setup["name"])
		layer.set_script(CityLayerScript)
		layer.set("layer_kind", int(setup["kind"]))
		layer.set("parallax_factor", float(setup["parallax"]))
		layer.z_index = int(setup["z"])
		add_child(layer)
		_layers[layer.name] = layer

	var deck := get_node_or_null("Deck")
	if is_instance_valid(deck) and deck.has_method("set_environment"):
		deck.call("set_environment", _default_palette(), 0.22)


func _default_palette() -> Dictionary:
	return {
		"top": Color(0.18, 0.47, 0.84),
		"mid": Color(0.35, 0.66, 0.94),
		"low": Color(0.66, 0.84, 0.98),
		"night": 0.0,
		"warm": 0.0,
	}


func _refresh_sky() -> void:
	var palette := _default_palette()
	var phase := 0.22
	if is_instance_valid(time_source):
		if time_source.has_method("get_sky_palette"):
			palette = time_source.call("get_sky_palette")
		var phase_value: Variant = time_source.get("time_of_day")
		if phase_value != null:
			phase = fposmod(float(phase_value), 1.0)

	for layer_name in _layers:
		var layer := _layers[layer_name] as Node2D
		if is_instance_valid(layer) and layer.has_method("set_environment"):
			layer.call("set_environment", palette, phase)

	var deck := get_node_or_null("Deck")
	if is_instance_valid(deck) and deck.has_method("set_environment"):
		deck.call("set_environment", palette, phase)


func _update_camera_follow(delta: float) -> void:
	if not is_instance_valid(camera_ref) and is_instance_valid(time_source):
		_resolve_world_references()
	if is_instance_valid(camera_ref) and is_instance_valid(player_ref):
		var camera_target := player_ref.global_position + Vector2(0.0, -110.0)
		camera_ref.global_position = camera_ref.global_position.lerp(
			camera_target,
			clampf(delta * 9.0, 0.0, 1.0)
		)

	if not is_instance_valid(camera_ref):
		return
	if not _camera_anchor_ready:
		_camera_anchor = camera_ref.global_position
		_camera_anchor_ready = true

	var camera_delta := camera_ref.global_position - _camera_anchor
	for layer_name in _layers:
		var layer := _layers[layer_name] as Node2D
		if not is_instance_valid(layer):
			continue
		var factor := float(layer.get("parallax_factor"))
		layer.position = Vector2(
			camera_delta.x * (1.0 - factor),
			camera_delta.y * (1.0 - factor) * 0.38
		)


func reset_parallax_origin() -> void:
	# The Academy teleports the live hero and camera away from their city position.
	# Rebase the parallax after that snap so the distant skyline does not inherit
	# the entire distance travelled from the previous open-world camera location.
	if not is_instance_valid(camera_ref):
		_resolve_world_references()
	if not is_instance_valid(camera_ref):
		return
	_camera_anchor = camera_ref.global_position
	_camera_anchor_ready = true
	for layer_name in _layers:
		var layer := _layers[layer_name] as Node2D
		if is_instance_valid(layer):
			layer.position = Vector2.ZERO


func get_layer_offset(layer_name: String) -> Vector2:
	var layer := _layers.get(layer_name) as Node2D
	return layer.position if is_instance_valid(layer) else Vector2.ZERO


func get_layer_parallax_factor(layer_name: String) -> float:
	var layer := _layers.get(layer_name) as Node2D
	return float(layer.get("parallax_factor")) if is_instance_valid(layer) else -1.0


func get_current_palette() -> Dictionary:
	if _layers.has("Sky"):
		var sky_layer := _layers["Sky"] as Node2D
		return sky_layer.get("palette")
	return _default_palette()
