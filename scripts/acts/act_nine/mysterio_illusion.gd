extends Node2D
class_name MysterioIllusion

enum Reality { PURE_ILLUSION, REAL_TECH, MIXED_REALITY }

const INK := Color(0.008, 0.012, 0.026, 1.0)
const VIOLET := Color(0.67, 0.30, 1.0, 1.0)
const CYAN := Color(0.31, 0.91, 1.0, 1.0)
const AMBER := Color(1.0, 0.65, 0.20, 1.0)

var reality: Reality = Reality.PURE_ILLUSION
var label_text := "НЕИЗВЕСТНЫЙ ОБЪЕКТ"
var resolved := false
var revealed := false
var deactivated := false
var contact_danger := true
var _clock := 0.0
var _opacity := 1.0
var _hover_origin_y := 0.0
var _contact_hazard: Area2D


func _ready() -> void:
	_hover_origin_y = global_position.y
	_sync_contact_hazard()
	queue_redraw()


func configure(kind: int, description: String, has_contact_danger: bool = true) -> void:
	match kind:
		1: reality = Reality.REAL_TECH
		2: reality = Reality.MIXED_REALITY
		_: reality = Reality.PURE_ILLUSION
	label_text = description
	contact_danger = has_contact_danger
	resolved = false
	revealed = false
	deactivated = false
	_opacity = 1.0
	_sync_contact_hazard()
	queue_redraw()


func is_real_threat() -> bool:
	return reality != Reality.PURE_ILLUSION and not deactivated


func can_damage_player() -> bool:
	return is_real_threat() and contact_danger


func get_spider_sense_strength() -> float:
	if resolved or deactivated:
		return 0.0
	match reality:
		Reality.PURE_ILLUSION: return 0.08
		Reality.REAL_TECH: return 1.0
		Reality.MIXED_REALITY: return 0.58
	return 0.0


func probe_with_web() -> bool:
	if resolved:
		return false
	match reality:
		Reality.PURE_ILLUSION:
			resolved = true
			_opacity = 0.0
			_sync_contact_hazard()
			queue_redraw()
			return false
		Reality.REAL_TECH:
			revealed = true
			# Dangerous machinery is stopped; harmless cameras, media and
			# projectors are only tagged/inspected and remain operational.
			if contact_danger:
				deactivated = true
			resolved = true
			_sync_contact_hazard()
			queue_redraw()
			return true
		Reality.MIXED_REALITY:
			revealed = true
			resolved = true
			_sync_contact_hazard()
			queue_redraw()
			return true
	return false


func apply_contact_damage(target: Node) -> bool:
	if not can_damage_player() or not is_instance_valid(target) or not target is Node2D or not target.has_method("take_damage"):
		return false
	var target_body := target as Node2D
	var knockback := Vector2(target_body.global_position.x - global_position.x, -90.0).normalized() * 165.0
	target.call("take_damage", 8, knockback)
	return true


func _sync_contact_hazard() -> void:
	if not can_damage_player():
		if is_instance_valid(_contact_hazard):
			_contact_hazard.monitoring = false
			_contact_hazard.queue_free()
			_contact_hazard = null
		return
	if is_instance_valid(_contact_hazard):
		_contact_hazard.monitoring = true
		return

	_contact_hazard = Area2D.new()
	_contact_hazard.name = "PhysicalContactHazard"
	_contact_hazard.collision_layer = 0
	_contact_hazard.collision_mask = 2 # Spider-Man CharacterBody2D collision layer.
	_contact_hazard.monitoring = true
	_contact_hazard.monitorable = false
	_contact_hazard.body_entered.connect(_on_contact_hazard_body_entered)
	var contact_shape := CollisionShape2D.new()
	contact_shape.name = "ContactRadius"
	var circle := CircleShape2D.new()
	circle.radius = 48.0 if reality == Reality.MIXED_REALITY else 32.0
	contact_shape.shape = circle
	_contact_hazard.add_child(contact_shape)
	add_child(_contact_hazard)


func _on_contact_hazard_body_entered(body: Node2D) -> void:
	if can_damage_player():
		apply_contact_damage(body)


func get_contact_hazard_probe() -> Dictionary:
	var active := is_instance_valid(_contact_hazard) and _contact_hazard.monitoring
	var radius := 0.0
	var mask := 0
	if active:
		mask = _contact_hazard.collision_mask
		var shape_node := _contact_hazard.get_node_or_null("ContactRadius") as CollisionShape2D
		if is_instance_valid(shape_node) and shape_node.shape is CircleShape2D:
			radius = (shape_node.shape as CircleShape2D).radius
	return {"active": active, "radius": radius, "collision_mask": mask}


func get_truth_label() -> String:
	match reality:
		Reality.PURE_ILLUSION: return "ПРОЕКЦИЯ"
		Reality.REAL_TECH: return "ФИЗИЧЕСКОЕ УСТРОЙСТВО"
		Reality.MIXED_REALITY: return "ПРОЕКЦИЯ + РЕАЛЬНАЯ МЕХАНИКА"
	return "НЕИЗВЕСТНО"


func get_probe_state() -> Dictionary:
	return {
		"reality": Reality.keys()[reality],
		"resolved": resolved,
		"revealed": revealed,
		"deactivated": deactivated,
		"spider_sense": get_spider_sense_strength(),
		"can_damage": can_damage_player(),
		"contact_danger": contact_danger,
		"contact_hazard": get_contact_hazard_probe()
	}


func _process(delta: float) -> void:
	_clock += delta
	if reality == Reality.REAL_TECH and label_text.contains("ДРОН") and not deactivated:
		global_position.y = _hover_origin_y + sin(_clock * 3.2) * 4.0
	if resolved and reality == Reality.PURE_ILLUSION:
		_opacity = maxf(0.0, _opacity - delta * 2.8)
	queue_redraw()


func _draw() -> void:
	if _opacity <= 0.01:
		return
	var pulse := 0.5 + 0.5 * sin(_clock * 3.0)
	var ink := Color(INK.r, INK.g, INK.b, _opacity)
	var cyan := Color(CYAN.r, CYAN.g, CYAN.b, _opacity)
	var violet := Color(VIOLET.r, VIOLET.g, VIOLET.b, _opacity)
	var amber := Color(AMBER.r, AMBER.g, AMBER.b, _opacity)
	draw_ellipse(Vector2(0.0, 4.0), Vector2(48.0, 10.0), Color(0.0, 0.0, 0.0, 0.28 * _opacity))
	if reality == Reality.PURE_ILLUSION:
		if label_text.contains("ВЫХОД") or label_text.contains("КОРИДОР"):
			_draw_projected_exit(ink, violet, cyan, pulse)
		elif label_text.contains("ПОЖАР") or label_text.contains("ПЛАМЯ"):
			_draw_projected_fire(ink, violet, amber, pulse)
		elif label_text.contains("КОЛЛАПС"):
			_draw_projected_collapse(ink, violet, cyan, pulse)
		elif label_text.contains("ГОРОДА"):
			_draw_projected_city(violet, cyan, pulse)
		elif label_text.contains("ПАУКА"):
			_draw_projected_spider_copy(ink, violet, cyan, pulse)
		elif label_text.contains("ЗАПИСЬ"):
			_draw_projected_recording(ink, violet, cyan, pulse)
		elif label_text.contains("СЛЕД"):
			_draw_projected_repeating_trace(violet, cyan, pulse)
		elif label_text.contains("ПОВТОР"):
			_draw_projected_repeated_frame(ink, violet, cyan, pulse)
		elif label_text.contains("ТЕНЬ"):
			_draw_projected_shadow(violet, cyan, pulse)
		elif label_text.contains("ОТРАЖ"):
			_draw_projected_reflection(ink, violet, cyan, pulse)
		else:
			draw_arc(Vector2(0.0, -38.0), 34.0 + pulse * 3.0, 0.0, TAU, 56, violet, 2.0, true)
			draw_arc(Vector2(0.0, -38.0), 26.0, _clock * 0.7, _clock * 0.7 + 4.9, 36, Color(violet.r, violet.g, violet.b, 0.8), 2.0, true)
			_poly(PackedVector2Array([
				Vector2(-27.0, -15.0), Vector2(-23.0, -62.0), Vector2(-8.0, -82.0),
				Vector2(7.0, -78.0), Vector2(26.0, -53.0), Vector2(22.0, -13.0)
			]), Color(0.31, 0.18, 0.52, 0.20 * _opacity), violet, 2.2)
			for y in range(0, 6):
				var scan_y := -68.0 + float(y) * 9.0
				draw_line(Vector2(-20.0, scan_y), Vector2(20.0, scan_y), Color(0.75, 0.48, 1.0, 0.28 * _opacity), 1.0, true)
			if revealed:
				draw_circle(Vector2(0.0, -43.0), 7.0, Color(violet.r, violet.g, violet.b, 0.25))
	elif reality == Reality.REAL_TECH:
		if label_text.contains("СЕРВИСНЫЙ ДРОН"):
			# The theatre already shows this service drone; mark its housing rather than drawing a second one.
			_draw_physical_target_highlight(ink, cyan, amber, pulse)
		elif label_text.contains("ДРОН"):
			# Four-rotor street survey drone with a camera gimbal, not a generic glyph.
			for rotor in [Vector2(-43.0, -78.0), Vector2(43.0, -78.0), Vector2(-43.0, -8.0), Vector2(43.0, -8.0)]:
				var arm_start := Vector2(signf(rotor.x) * 12.0, -43.0 + signf(rotor.y + 43.0) * 5.0)
				draw_line(arm_start, rotor, ink, 6.0, true)
				draw_line(arm_start, rotor, Color(0.55, 0.68, 0.78, _opacity), 2.5, true)
				draw_arc(rotor, 10.0 + pulse * 2.0, _clock * 9.0, _clock * 9.0 + 4.8, 24, cyan, 2.0, true)
				draw_circle(rotor, 3.5, amber if deactivated else cyan)
			_poly(PackedVector2Array([
				Vector2(-20.0, -55.0), Vector2(-12.0, -65.0), Vector2(12.0, -65.0),
				Vector2(20.0, -55.0), Vector2(17.0, -29.0), Vector2(-17.0, -29.0)
			]), Color(0.13, 0.18, 0.25, _opacity), ink, 3.0)
			draw_circle(Vector2(0.0, -42.0), 8.0, ink)
			draw_circle(Vector2(0.0, -42.0), 4.8, amber if deactivated else cyan)
			draw_line(Vector2(0.0, -29.0), Vector2(0.0, -16.0), ink, 5.0, true)
			draw_circle(Vector2(0.0, -12.0), 5.0, amber if deactivated else Color(0.50, 0.76, 0.88, _opacity))
		elif label_text.contains("НОСИТЕЛЬ"):
			# A compact original-media cartridge: harmless, but a real physical item.
			_poly(PackedVector2Array([
				Vector2(-28.0, -56.0), Vector2(20.0, -56.0),
				Vector2(28.0, -46.0), Vector2(28.0, -8.0),
				Vector2(-28.0, -8.0)
			]), Color(0.13, 0.19, 0.27, _opacity), ink, 3.0)
			draw_rect(Rect2(-18.0, -45.0, 36.0, 19.0), Color(0.04, 0.10, 0.16, _opacity), true)
			draw_rect(Rect2(-13.0, -40.0, 26.0, 9.0), cyan if not deactivated else amber, true)
			for contact in range(5):
				draw_rect(Rect2(-19.0 + float(contact) * 9.5, -5.0, 5.0, 9.0), amber, true)
			draw_circle(Vector2(17.0, -48.0), 3.0, amber if deactivated else cyan)
		elif label_text.contains("МАЯК"):
			# A real rotating evacuation beacon: a base, lens and sweeping light.
			draw_rect(Rect2(-26.0, -35.0, 52.0, 42.0), Color(0.12, 0.17, 0.24, _opacity), true)
			draw_rect(Rect2(-26.0, -35.0, 52.0, 42.0), ink, false, 3.0)
			draw_rect(Rect2(-14.0, -52.0, 28.0, 20.0), amber if deactivated else cyan, true)
			draw_arc(Vector2(0.0, -51.0), 34.0, _clock * 4.0, _clock * 4.0 + PI, 32, amber, 3.0, true)
			draw_line(Vector2(0.0, -48.0), Vector2(50.0 * cos(_clock * 4.0), -48.0 + 50.0 * sin(_clock * 4.0)), amber, 2.5, true)
		elif label_text.contains("КАМЕРА ТРАНСЛЯЦИИ"):
			# The Bugle camera rig is already painted into the studio set.
			_draw_physical_target_highlight(ink, cyan, amber, pulse)
		elif label_text.contains("КАМЕРА"):
			# A tangible CCTV/TV camera with a real lens and wall bracket.
			_poly(PackedVector2Array([
				Vector2(-35.0, -63.0), Vector2(23.0, -63.0), Vector2(34.0, -52.0),
				Vector2(30.0, -30.0), Vector2(-35.0, -30.0)
			]), Color(0.15, 0.21, 0.29, _opacity), ink, 3.0)
			draw_rect(Rect2(-24.0, -57.0, 34.0, 5.0), Color(0.47, 0.60, 0.70, _opacity), true)
			draw_circle(Vector2(24.0, -46.0), 13.0, ink)
			draw_circle(Vector2(24.0, -46.0), 8.0, amber if deactivated else cyan)
			draw_circle(Vector2(24.0, -46.0), 3.2, Color(0.02, 0.06, 0.10, _opacity))
			draw_line(Vector2(-8.0, -30.0), Vector2(-8.0, -12.0), ink, 5.0, true)
			draw_line(Vector2(-8.0, -12.0), Vector2(-23.0, -3.0), ink, 5.0, true)
		elif label_text.contains("РЕГИСТРАТОР"):
			# A harmless but physical local recorder with removable media bay.
			_poly(PackedVector2Array([
				Vector2(-38.0, -51.0), Vector2(31.0, -51.0), Vector2(38.0, -43.0),
				Vector2(38.0, -9.0), Vector2(-38.0, -9.0)
			]), Color(0.13, 0.19, 0.26, _opacity), ink, 3.0)
			draw_rect(Rect2(-27.0, -40.0, 42.0, 15.0), Color(0.035, 0.08, 0.13, _opacity), true)
			draw_rect(Rect2(-20.0, -36.0, 27.0, 7.0), amber if deactivated else cyan, true)
			for light_index in range(3):
				draw_circle(Vector2(27.0, -35.0 + float(light_index) * 9.0), 2.2, amber if deactivated else cyan)
			draw_rect(Rect2(-28.0, -5.0, 56.0, 8.0), Color(0.24, 0.32, 0.43, _opacity), true)
		elif label_text.contains("ПРОЕКТОР НА КРОНШТЕЙНЕ") or label_text.contains("ИСТОЧНИК СВЕТА") or label_text.contains("ОПТИЧЕСКИЙ"):
			# The set already renders this real projector/lamp; mark its control point.
			_draw_physical_target_highlight(ink, cyan, amber, pulse)
		elif label_text.contains("ПРОЕКТОР"):
			# A real mounted light/projector module. Its beam is visible in the set.
			_poly(PackedVector2Array([
				Vector2(-31.0, -54.0), Vector2(23.0, -54.0),
				Vector2(31.0, -43.0), Vector2(24.0, -25.0), Vector2(-31.0, -25.0)
			]), Color(0.13, 0.18, 0.25, _opacity), ink, 3.0)
			draw_circle(Vector2(22.0, -40.0), 11.0, ink)
			draw_circle(Vector2(22.0, -40.0), 6.0, amber if deactivated else cyan)
			draw_line(Vector2(-13.0, -54.0), Vector2(-13.0, -77.0), ink, 5.0, true)
			draw_line(Vector2(-13.0, -77.0), Vector2(8.0, -77.0), ink, 5.0, true)
			draw_colored_polygon(PackedVector2Array([
				Vector2(30.0, -48.0), Vector2(30.0, -32.0),
				Vector2(75.0, 1.0), Vector2(75.0, 10.0)
			]), Color(cyan.r, cyan.g, cyan.b, 0.08 * _opacity))
		elif label_text.contains("ПРИВОД") or label_text.contains("ЛЕБЁДКИ") or label_text.contains("СТАБИЛИЗАТОР"):
			# The winch/motor is already built into the set; this is its web target.
			_draw_physical_target_highlight(ink, cyan, amber, pulse)
		else:
			_poly(PackedVector2Array([
				Vector2(-31.0, -48.0), Vector2(-10.0, -66.0), Vector2(17.0, -65.0),
				Vector2(34.0, -47.0), Vector2(25.0, -18.0), Vector2(-24.0, -18.0)
			]), Color(0.13, 0.18, 0.25, _opacity), ink, 3.0)
			for side in [-1.0, 1.0]:
				draw_line(Vector2(side * 18.0, -50.0), Vector2(side * 43.0, -74.0), ink, 5.0, true)
				draw_line(Vector2(side * 18.0, -50.0), Vector2(side * 43.0, -74.0), Color(0.53, 0.64, 0.72, _opacity), 2.4, true)
				draw_line(Vector2(side * 17.0, -27.0), Vector2(side * 42.0, -8.0), ink, 4.0, true)
				draw_line(Vector2(side * 17.0, -27.0), Vector2(side * 42.0, -8.0), Color(0.49, 0.59, 0.70, _opacity), 1.8, true)
				draw_arc(Vector2(side * 47.0, -78.0), 9.0 + pulse * 2.0, 0.0, TAU, 24, amber, 2.0, true)
			draw_circle(Vector2(0.0, -43.0), 10.5, ink)
			draw_circle(Vector2(0.0, -43.0), 6.8, amber if deactivated else cyan)
			draw_arc(Vector2(0.0, -43.0), 15.0, 0.0, TAU, 32, Color(cyan.r, cyan.g, cyan.b, 0.75 * _opacity), 1.6, true)
		if deactivated and label_text.contains("ДРОН"):
			draw_line(Vector2(-24.0, -70.0), Vector2(24.0, -14.0), amber, 3.0, true)
			draw_line(Vector2(24.0, -70.0), Vector2(-24.0, -14.0), amber, 3.0, true)
		elif revealed and not deactivated:
			# A small web tag records inspection without disabling safe equipment.
			draw_line(Vector2(-24.0, -6.0), Vector2(24.0, -72.0), Color(0.92, 0.97, 1.0, 0.82 * _opacity), 2.2, true)
	else:
		if label_text.contains("КРОНШТЕЙН КАМЕРЫ"):
			# Existing studio rig is physical; this violet ghost marks its displaced optical outline.
			_draw_physical_target_highlight(ink, cyan, amber, pulse)
			draw_arc(Vector2(0.0, -42.0), 50.0 + pulse * 2.0, -0.55, 2.9, 32, violet, 2.0, true)
		elif label_text.contains("КАМЕРА"):
			_draw_mixed_camera(ink, violet, cyan, amber, pulse)
		elif label_text.contains("ОБЛОМКИ"):
			# The rubble pile is already drawn by the set; mark its unstable contact zone.
			_draw_physical_target_highlight(ink, cyan, amber, pulse)
			draw_polyline(PackedVector2Array([
				Vector2(-36.0, -18.0), Vector2(-17.0, -53.0),
				Vector2(-2.0, -29.0), Vector2(14.0, -66.0),
				Vector2(34.0, -24.0)
			]), violet, 2.2, true)
		else:
			_poly(PackedVector2Array([
				Vector2(-54.0, -14.0), Vector2(-46.0, -82.0), Vector2(43.0, -82.0),
				Vector2(55.0, -14.0)
			]), Color(0.17, 0.26, 0.35, 0.22 * _opacity), violet, 2.0)
			draw_line(Vector2(-48.0, -79.0), Vector2(46.0, -79.0), cyan, 2.0, true)
			draw_line(Vector2(-45.0, -54.0), Vector2(43.0, -54.0), Color(0.7, 0.82, 0.93, 0.48 * _opacity), 1.0, true)
			draw_rect(Rect2(-10.0, -35.0, 20.0, 22.0), ink, true)
			draw_rect(Rect2(-7.0, -32.0, 14.0, 15.0), amber if revealed else cyan, true)
			draw_arc(Vector2(0.0, -23.0), 16.0 + pulse * 2.0, 0.0, TAU, 30, amber if revealed else cyan, 2.0, true)
			if revealed:
				draw_line(Vector2(-43.0, -12.0), Vector2(43.0, -83.0), amber, 2.5, true)



func _draw_physical_target_highlight(ink: Color, cyan: Color, amber: Color, pulse: float) -> void:
	# A compact inspection ring attaches to the already-visible stage device.
	var target_color := amber if revealed or deactivated else cyan
	draw_arc(Vector2(0.0, -42.0), 28.0 + pulse * 2.5, 0.0, TAU, 36, target_color, 2.4, true)
	draw_arc(Vector2(0.0, -42.0), 21.0, _clock * 0.6, _clock * 0.6 + 4.8, 28, Color(target_color.r, target_color.g, target_color.b, 0.68 * _opacity), 1.4, true)
	draw_line(Vector2(-34.0, -42.0), Vector2(-25.0, -42.0), ink, 2.0, true)
	draw_line(Vector2(25.0, -42.0), Vector2(34.0, -42.0), ink, 2.0, true)
	if revealed:
		draw_line(Vector2(-19.0, -9.0), Vector2(19.0, -75.0), amber, 2.0, true)


func _draw_projected_collapse(ink: Color, violet: Color, cyan: Color, pulse: float) -> void:
	# The real projected facade is already on the building; this is its unstable image layer.
	var shear := (pulse - 0.5) * 9.0
	for floor_index in range(5):
		var y := -74.0 + float(floor_index) * 25.0
		var floor_shear := shear if floor_index % 2 == 0 else -shear
		var alpha := (0.30 + 0.08 * float(floor_index % 2)) * _opacity
		draw_line(Vector2(-92.0 + floor_shear, y), Vector2(-22.0 + floor_shear, y), Color(cyan.r, cyan.g, cyan.b, alpha), 2.2, true)
		draw_line(Vector2(-12.0 - floor_shear, y + 2.0), Vector2(88.0 - floor_shear, y + 2.0), Color(violet.r, violet.g, violet.b, alpha), 2.0, true)
	for column in range(4):
		var x := -70.0 + float(column) * 43.0
		draw_line(Vector2(x, -82.0), Vector2(x + shear * 0.5, -55.0), Color(0.86, 0.95, 1.0, 0.18 * _opacity), 1.0, true)
	draw_polyline(PackedVector2Array([
		Vector2(-5.0, -88.0), Vector2(8.0, -59.0), Vector2(-7.0, -34.0),
		Vector2(11.0, -10.0), Vector2(2.0, 9.0)
	]), Color(0.96, 0.83, 1.0, 0.92 * _opacity), 2.8, true)
	draw_arc(Vector2(0.0, -35.0), 93.0 + pulse * 3.0, PI, TAU, 36, violet, 1.4, true)

func _draw_projected_shadow(violet: Color, cyan: Color, pulse: float) -> void:
	# A delayed human-shaped shadow remains after the pedestrian has moved away.
	for index in range(3):
		var offset := float(index) * 8.0
		var alpha := (0.18 + float(index) * 0.07) * _opacity
		var ghost := Color(violet.r, violet.g, violet.b, alpha)
		draw_circle(Vector2(-8.0 + offset, -72.0 - offset * 0.35), 9.0, ghost)
		draw_arc(Vector2(-8.0 + offset, -72.0 - offset * 0.35), 9.0, 0.0, TAU, 20, cyan, 1.0, true)
		draw_line(Vector2(-8.0 + offset, -60.0), Vector2(-17.0 + offset, -19.0), ghost, 8.0, true)
		draw_line(Vector2(-8.0 + offset, -60.0), Vector2(12.0 + offset, -20.0), ghost, 7.0, true)
		draw_line(Vector2(-15.0 + offset, -19.0), Vector2(-22.0 + offset, -5.0), ghost, 5.0, true)
		draw_line(Vector2(12.0 + offset, -20.0), Vector2(20.0 + offset, -5.0), ghost, 5.0, true)
		draw_line(Vector2(-8.0 + offset, -55.0), Vector2(-25.0 + offset, -40.0), ghost, 5.0, true)
		draw_line(Vector2(-8.0 + offset, -55.0), Vector2(10.0 + offset, -43.0), ghost, 5.0, true)
	draw_arc(Vector2(0.0, -43.0), 44.0 + pulse * 2.0, PI, TAU, 28, violet, 1.6, true)


func _draw_projected_reflection(ink: Color, violet: Color, cyan: Color, pulse: float) -> void:
	# The glass pane is a physical set prop; this after-image is the delayed reflected person.
	for index in range(2):
		var offset := float(index) * (8.0 + pulse * 2.0)
		var alpha := (0.22 + float(index) * 0.20) * _opacity
		var ghost := Color(violet.r, violet.g, violet.b, alpha)
		draw_arc(Vector2(offset, -66.0), 10.0, 0.0, TAU, 22, Color(cyan.r, cyan.g, cyan.b, alpha), 1.6, true)
		draw_line(Vector2(offset, -53.0), Vector2(offset - 8.0, -17.0), ghost, 5.5, true)
		draw_line(Vector2(offset, -53.0), Vector2(offset + 12.0, -18.0), ghost, 5.5, true)
		draw_line(Vector2(offset - 8.0, -17.0), Vector2(offset - 14.0, -3.0), ghost, 4.2, true)
		draw_line(Vector2(offset + 12.0, -18.0), Vector2(offset + 20.0, -3.0), ghost, 4.2, true)
		draw_line(Vector2(offset - 9.0, -50.0), Vector2(offset - 26.0, -35.0), ghost, 4.0, true)
		draw_line(Vector2(offset + 8.0, -50.0), Vector2(offset + 27.0, -39.0), ghost, 4.0, true)
	draw_arc(Vector2(0.0, -43.0), 42.0 + pulse * 2.0, -0.4, 0.4, 20, cyan, 1.6, true)

func _draw_projected_spider_copy(ink: Color, violet: Color, cyan: Color, pulse: float) -> void:
	# A human-shaped Spider-Man likeness made entirely of light.
	var ghost := Color(violet.r, violet.g, violet.b, 0.18 * _opacity)
	_poly(PackedVector2Array([
		Vector2(-12.0, -77.0), Vector2(-17.0, -65.0), Vector2(-20.0, -43.0),
		Vector2(-14.0, -37.0), Vector2(-17.0, -13.0), Vector2(-8.0, -8.0),
		Vector2(9.0, -8.0), Vector2(17.0, -13.0), Vector2(13.0, -38.0),
		Vector2(20.0, -44.0), Vector2(15.0, -66.0), Vector2(9.0, -77.0)
	]), ghost, violet, 2.4)
	draw_circle(Vector2(0.0, -91.0), 14.0, ghost)
	draw_arc(Vector2(0.0, -91.0), 14.0, 0.0, TAU, 32, cyan, 2.0, true)
	draw_line(Vector2(-9.0, -92.0), Vector2(-2.0, -94.0), Color(0.94, 0.98, 1.0, 0.70 * _opacity), 2.6, true)
	draw_line(Vector2(2.0, -94.0), Vector2(9.0, -92.0), Color(0.94, 0.98, 1.0, 0.70 * _opacity), 2.6, true)
	draw_line(Vector2(-13.0, -57.0), Vector2(13.0, -57.0), violet, 1.4, true)
	draw_line(Vector2(-8.0, -34.0), Vector2(9.0, -19.0), cyan, 1.2, true)
	draw_line(Vector2(8.0, -34.0), Vector2(-9.0, -19.0), cyan, 1.2, true)
	for scan in range(6):
		var y := -80.0 + float(scan) * 12.0
		draw_line(Vector2(-24.0, y), Vector2(24.0, y), Color(0.86, 0.80, 1.0, 0.16 * _opacity), 1.0, true)
	draw_arc(Vector2(0.0, -46.0), 35.0 + pulse * 2.0, PI, TAU, 30, violet, 1.5, true)


func _draw_projected_recording(ink: Color, violet: Color, cyan: Color, pulse: float) -> void:
	# The monitor/recorded subject is already drawn by the stage. This layer is
	# only the false timing/scan artifact, not a second copy of the monitor/person.
	for scan in range(7):
		var y := -76.0 + float(scan) * 21.0
		var drift := sin(_clock * 3.1 + float(scan) * 0.8) * (4.0 + pulse * 2.0)
		var alpha := 0.18 + 0.08 * float(scan % 2)
		draw_line(Vector2(-112.0 + drift, y), Vector2(-22.0 + drift, y), Color(cyan.r, cyan.g, cyan.b, alpha * _opacity), 1.3, true)
		draw_line(Vector2(8.0 - drift, y + 2.0), Vector2(112.0 - drift, y + 2.0), Color(violet.r, violet.g, violet.b, alpha * _opacity), 1.5, true)
	# A broken playback ruler reads as a corrupted timecode rather than new hardware.
	draw_rect(Rect2(-104.0, 6.0, 208.0, 4.0), Color(0.78, 0.88, 0.95, 0.34 * _opacity), true)
	draw_rect(Rect2(-104.0, 6.0, 74.0 + pulse * 30.0, 4.0), violet, true)
	for tick in range(8):
		var x := -98.0 + float(tick) * 28.0
		draw_line(Vector2(x, 13.0), Vector2(x, 19.0), cyan, 1.2, true)
	draw_circle(Vector2(-96.0, -84.0), 3.0, Color(1.0, 0.28, 0.24, _opacity))
	draw_circle(Vector2(96.0, -84.0), 3.0 + pulse, Color(1.0, 0.28, 0.24, 0.72 * _opacity))

func _draw_projected_repeating_trace(violet: Color, cyan: Color, pulse: float) -> void:
	# A repeated after-image trails the same subject in the recorded camera frame.
	for index in range(3):
		var shift := float(index) * (9.0 + pulse * 2.0)
		var alpha := (0.14 + float(index) * 0.10) * _opacity
		var tint := Color(violet.r, violet.g, violet.b, alpha)
		draw_arc(Vector2(-shift, -68.0), 10.0, 0.0, TAU, 20, Color(cyan.r, cyan.g, cyan.b, alpha), 1.5, true)
		draw_line(Vector2(-shift, -55.0), Vector2(-8.0 - shift, -17.0), tint, 6.0, true)
		draw_line(Vector2(-shift, -55.0), Vector2(10.0 - shift, -18.0), tint, 6.0, true)
		draw_line(Vector2(-8.0 - shift, -17.0), Vector2(-14.0 - shift, -3.0), tint, 4.0, true)
		draw_line(Vector2(10.0 - shift, -18.0), Vector2(17.0 - shift, -3.0), tint, 4.0, true)
	for scan in range(4):
		var y := -83.0 + float(scan) * 23.0
		draw_line(Vector2(-72.0, y), Vector2(72.0, y), Color(cyan.r, cyan.g, cyan.b, 0.12 * _opacity), 1.0, true)

func _draw_projected_repeated_frame(ink: Color, violet: Color, cyan: Color, pulse: float) -> void:
	# Three offset frame edges make the looping video fragment legible.
	for index in range(3):
		var shift := float(index) * 8.0
		var alpha := (0.22 + float(index) * 0.11) * _opacity
		draw_rect(Rect2(-42.0 + shift, -78.0 - shift, 84.0, 54.0), Color(violet.r, violet.g, violet.b, alpha * 0.18), false, 2.0)
		draw_line(Vector2(-35.0 + shift, -68.0 - shift), Vector2(35.0 + shift, -68.0 - shift), Color(cyan.r, cyan.g, cyan.b, alpha), 1.6, true)
		draw_line(Vector2(-35.0 + shift, -39.0 - shift), Vector2(35.0 + shift, -39.0 - shift), Color(violet.r, violet.g, violet.b, alpha), 1.4, true)
	draw_circle(Vector2(24.0, -66.0), 4.0 + pulse, Color(1.0, 0.28, 0.24, 0.75 * _opacity))


func _draw_mixed_camera(ink: Color, violet: Color, cyan: Color, amber: Color, pulse: float) -> void:
	# The camera and its bracket are real; the duplicate outline is only a projection.
	draw_line(Vector2(-4.0, -44.0), Vector2(-26.0, -15.0), ink, 8.0, true)
	draw_line(Vector2(-4.0, -44.0), Vector2(-26.0, -15.0), Color(0.52, 0.62, 0.70, _opacity), 3.0, true)
	_poly(PackedVector2Array([
		Vector2(-35.0, -65.0), Vector2(23.0, -65.0), Vector2(35.0, -51.0),
		Vector2(31.0, -26.0), Vector2(-35.0, -26.0)
	]), Color(0.12, 0.18, 0.26, _opacity), ink, 3.0)
	draw_circle(Vector2(19.0, -46.0), 15.0, ink)
	draw_circle(Vector2(19.0, -46.0), 10.0, amber if revealed else cyan)
	draw_circle(Vector2(19.0, -46.0), 4.0, Color(0.04, 0.08, 0.12, _opacity))
	draw_arc(Vector2(0.0, -47.0), 48.0 + pulse * 2.0, -0.5, 2.7, 32, violet, 2.0, true)
	draw_line(Vector2(-43.0, -72.0), Vector2(43.0, -72.0), Color(violet.r, violet.g, violet.b, 0.48 * _opacity), 1.4, true)
	if revealed:
		draw_line(Vector2(-43.0, -20.0), Vector2(43.0, -83.0), amber, 2.5, true)


func _draw_projected_fire(ink: Color, violet: Color, amber: Color, pulse: float) -> void:
	# A broad, high-contrast projected fire fills the real screen/facade behind it.
	var flames := [
		PackedVector2Array([Vector2(-128.0, 10.0), Vector2(-118.0, -44.0), Vector2(-99.0, -86.0), Vector2(-82.0, -43.0), Vector2(-72.0, 10.0)]),
		PackedVector2Array([Vector2(-80.0, 10.0), Vector2(-72.0, -76.0), Vector2(-50.0, -133.0), Vector2(-30.0, -66.0), Vector2(-24.0, 10.0)]),
		PackedVector2Array([Vector2(-34.0, 10.0), Vector2(-24.0, -84.0), Vector2(0.0, -168.0), Vector2(26.0, -78.0), Vector2(34.0, 10.0)]),
		PackedVector2Array([Vector2(22.0, 10.0), Vector2(36.0, -70.0), Vector2(57.0, -135.0), Vector2(78.0, -66.0), Vector2(84.0, 10.0)]),
		PackedVector2Array([Vector2(70.0, 10.0), Vector2(82.0, -45.0), Vector2(102.0, -90.0), Vector2(119.0, -48.0), Vector2(130.0, 10.0)])
	]
	for index in range(flames.size()):
		var alpha := (0.17 + 0.05 * pulse) * _opacity
		draw_colored_polygon(flames[index], Color(violet.r, violet.g, violet.b, alpha))
		var outline := PackedVector2Array(flames[index])
		outline.append(flames[index][0])
		draw_polyline(outline, Color(amber.r, amber.g, amber.b, 0.70 * _opacity), 2.4, true)
		var core_x := -100.0 + float(index) * 50.0
		draw_line(Vector2(core_x, 0.0), Vector2(core_x + 4.0, -60.0 - pulse * 18.0), Color(1.0, 0.76, 0.34, 0.76 * _opacity), 2.0, true)
	for scan in range(8):
		var y := -142.0 + float(scan) * 20.0
		draw_line(Vector2(-124.0, y), Vector2(124.0, y), Color(0.89, 0.69, 1.0, 0.10 * _opacity), 1.0, true)
	draw_arc(Vector2(0.0, -76.0), 138.0 + pulse * 3.0, PI, TAU, 48, violet, 1.8, true)

func _draw_projected_city(violet: Color, cyan: Color, pulse: float) -> void:
	# The theatre's large city image is painted into the scrim; this adds a subtle signal tear.
	for scan in range(9):
		var y := -88.0 + float(scan) * 20.0
		var drift := sin(_clock * 2.4 + float(scan) * 0.7) * (3.0 + pulse * 2.0)
		var alpha := 0.12 + 0.06 * pulse
		draw_line(Vector2(-138.0 + drift, y), Vector2(-25.0 + drift, y), Color(cyan.r, cyan.g, cyan.b, alpha * _opacity), 1.2, true)
		draw_line(Vector2(4.0 - drift, y + 2.0), Vector2(137.0 - drift, y + 2.0), Color(violet.r, violet.g, violet.b, alpha * _opacity), 1.5, true)
	for column in range(5):
		var x := -112.0 + float(column) * 55.0
		draw_line(Vector2(x, -92.0), Vector2(x + sin(_clock + float(column)) * 6.0, 74.0), Color(cyan.r, cyan.g, cyan.b, 0.12 * _opacity), 1.0, true)
	draw_arc(Vector2(0.0, -10.0), 138.0 + pulse * 3.0, -0.28, 0.28, 28, violet, 1.4, true)

func _draw_projected_exit(ink: Color, violet: Color, cyan: Color, pulse: float) -> void:
	# The doorway is tall enough to sit over the actual locked roller gate.
	var outer := PackedVector2Array([
		Vector2(-54.0, -8.0), Vector2(-42.0, -130.0),
		Vector2(42.0, -130.0), Vector2(54.0, -8.0)
	])
	draw_colored_polygon(outer, Color(violet.r, violet.g, violet.b, 0.12 * _opacity))
	draw_polyline(PackedVector2Array([outer[0], outer[1], outer[2], outer[3]]), Color(violet.r, violet.g, violet.b, 0.90 * _opacity), 3.2, true)
	var inner := PackedVector2Array([
		Vector2(-35.0, -13.0), Vector2(-28.0, -111.0),
		Vector2(28.0, -111.0), Vector2(35.0, -13.0)
	])
	draw_colored_polygon(inner, Color(0.06, 0.24, 0.36, 0.22 * _opacity))
	draw_polyline(PackedVector2Array([inner[0], inner[1], inner[2], inner[3]]), Color(cyan.r, cyan.g, cyan.b, 0.72 * _opacity), 1.8, true)
	for offset in [-1.0, 0.0, 1.0]:
		draw_line(Vector2(offset * 17.0, -104.0), Vector2(offset * 39.0, -15.0), Color(violet.r, violet.g, violet.b, 0.30 * _opacity), 1.2, true)
	draw_line(Vector2(-67.0, 9.0), Vector2(-35.0, -8.0), Color(violet.r, violet.g, violet.b, 0.55 * _opacity), 2.0, true)
	draw_line(Vector2(67.0, 9.0), Vector2(35.0, -8.0), Color(violet.r, violet.g, violet.b, 0.55 * _opacity), 2.0, true)
	draw_line(Vector2(-35.0, -10.0), Vector2(35.0, -10.0), Color(cyan.r, cyan.g, cyan.b, 0.45 * _opacity), 1.4 + pulse, true)
	for scan in range(8):
		var y := -119.0 + float(scan) * 14.0
		draw_line(Vector2(-25.0, y), Vector2(25.0, y), Color(0.80, 0.91, 1.0, 0.14 * _opacity), 1.0, true)
	draw_arc(Vector2(0.0, -130.0), 9.0 + pulse * 2.0, PI, TAU, 24, violet, 2.0, true)
	if revealed:
		draw_line(Vector2(-55.0, -8.0), Vector2(55.0, -130.0), Color(AMBER.r, AMBER.g, AMBER.b, _opacity), 2.5, true)

func _poly(points: PackedVector2Array, fill: Color, outline: Color, width: float) -> void:
	draw_colored_polygon(points, fill)
	var closed := PackedVector2Array(points)
	closed.append(points[0])
	draw_polyline(closed, outline, width, true)


func draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(24):
		var angle := float(i) * TAU / 24.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, color)
