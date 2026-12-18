extends Node2D
class_name MysterioStudio

const PedestrianScene := preload("res://scenes/pedestrian.tscn")
const StagePieceScript := preload("res://scripts/acts/act_nine/mysterio_stage_piece.gd")

const INK := Color(0.006, 0.009, 0.020, 1.0)
const STEEL := Color(0.12, 0.17, 0.25, 1.0)
const STEEL_LIGHT := Color(0.24, 0.32, 0.43, 1.0)
const VIOLET := Color(0.37, 0.20, 0.51, 1.0)
const CYAN := Color(0.25, 0.83, 0.97, 1.0)
const AMBER := Color(1.0, 0.62, 0.19, 1.0)

const STAGE_NAMES: Array[String] = [
	"УЛИЦЫ ПОСЛЕ ПАДЕНИЯ ФИСКА",
	"ЦЕНТРАЛЬНАЯ ПЛОЩАДЬ / ТРЕВОГА",
	"СТРОИТЕЛЬНАЯ ЗОНА / СПАСЕНИЕ",
	"РЕДАКЦИЯ DAILY BUGLE / СТУДИЯ",
	"ПЕРЕКРЁСТОК / СПАСАТЕЛЬНЫЙ МАРШРУТ",
	"ЦЕНТРАЛЬНАЯ ПЛОЩАДЬ / ТОЛПА",
	"ПЕРЕУЛОК / ВИТРИНА",
	"АВАРИЙНЫЙ УЧАСТОК / ОБЛОМКИ",
	"СТАНЦИЯ / МОНИТОР НАБЛЮДЕНИЯ",
	"DAILY BUGLE / МОНТАЖНАЯ",
	"СТАРЫЙ ТЕАТР / ТЕХНИЧЕСКАЯ ЗОНА",
	"DAILY BUGLE / НОВОСТНОЙ ЗАЛ",
	"ПЛОЩАДЬ / ПОЖАРНАЯ ТРЕВОГА",
	"ЦЕНТР CCTV / ДВЕ КАМЕРЫ",
	"DAILY BUGLE / ПРЕСС-ЗОНА",
	"ЗАБРОШЕННЫЙ ТЕАТР / СЦЕНА",
	"ЗАБРОШЕННЫЙ ТЕАТР / ЗА КУЛИСАМИ",
	"DAILY BUGLE / ПРЯМОЙ ЭФИР",
	"ЦЕНТРАЛЬНАЯ ПЛОЩАДЬ / ОБРУШЕНИЕ",
	"ЦЕНТРАЛЬНАЯ ПЛОЩАДЬ / ПРАЗДНИК"
]

# Focus each episode's defining set-piece inside the 1280px gameplay camera.
# Keeping the player near the action means the story is readable without prior explanation.
const EPISODE_CAMERA_FOCUS_X: Array[float] = [
	1000.0, 800.0, 1050.0, 900.0, 1000.0,
	1000.0, 850.0, 1100.0, 850.0, 1100.0,
	1000.0, 1000.0, 1000.0, 1050.0, 1000.0,
	1000.0, 1000.0, 900.0, 1100.0, 1000.0
]

var _clock := 0.0
var _episode_index := -1
var _stage_name := "ГОРОД"
var _pedestrians: Array[Pedestrian] = []
var _pieces: Array[Node2D] = []
var _mysterio: Node2D
var _beam: Node2D
var _action_started := false
var _arrival_active := false
var _arrival_target_x := 0.0
var _arrival_finish_performance := "idle"
var _spotlight_phase := 0.0
var _screen_flicker := 0.0


func _ready() -> void:
	name = "MysterioAbandonedStudio"
	z_index = -6
	_build_floor()
	queue_redraw()


func configure_episode(index: int, player: CharacterBody2D, mysterio: Node2D = null) -> void:
	_clear_stage_actors()
	_episode_index = clampi(index, 0, STAGE_NAMES.size() - 1)
	_stage_name = STAGE_NAMES[_episode_index]
	_action_started = false
	_arrival_active = false
	_clock = 0.0
	_spotlight_phase = 0.0
	_screen_flicker = 0.0
	_mysterio = mysterio

	_spawn_crowd_for_episode()
	_configure_mysterio_entrance()
	_configure_physical_set_pieces()

	if is_instance_valid(player):
		var spawn_x := EPISODE_CAMERA_FOCUS_X[_episode_index]
		player.global_position = Vector2(global_position.x + spawn_x, global_position.y + 580.0)
		player.velocity = Vector2.ZERO
		var camera := get_parent().get_node_or_null("Camera2D") as Camera2D
		if is_instance_valid(camera):
			camera.global_position = player.global_position + Vector2(0.0, -112.0)
			camera.reset_smoothing()
	queue_redraw()


func begin_action(index: int) -> void:
	if index != _episode_index:
		return
	_action_started = true
	if is_instance_valid(_beam) and _beam.has_method("release"):
		_beam.call("release", Vector2(24.0, 12.0))
	for pedestrian in _pedestrians:
		if not is_instance_valid(pedestrian):
			continue
		if index in [1, 2, 7, 12, 18]:
			pedestrian.behaviour = Pedestrian.Behaviour.PANIC
		elif index in [5, 19]:
			pedestrian.behaviour = Pedestrian.Behaviour.WAVE if int(pedestrian.appearance_seed) % 2 == 0 else Pedestrian.Behaviour.PHOTO
	if is_instance_valid(_mysterio):
		if index in [2, 7, 12, 18]:
			_mysterio.call("set_performance", "rescue")
		elif index in [3, 17]:
			_mysterio.call("set_performance", "walk")
		else:
			_mysterio.call("set_performance", "gesture")
	queue_redraw()


func finish_action(index: int) -> void:
	if index != _episode_index:
		return
	if is_instance_valid(_beam) and _beam.has_method("apply_web") and index in [2, 7, 12, 16, 18]:
		_beam.call("apply_web")
	if is_instance_valid(_mysterio):
		_mysterio.call("set_performance", "gesture")


func get_geometry_probe() -> Dictionary:
	return {
		"open_stage_width": 2800.0,
		"floor_collision_width": 2800.0,
		"has_open_play_space": true,
		"has_low_stage_lip": true
	}

func get_illusion_target_position(index: int, label: String, ordinal: int = 0) -> Vector2:
	# Target positions are authored against the visible world set, not arranged
	# in a generic row beside the player.
	var local_position := Vector2(900.0 + float(ordinal) * 150.0, 450.0)
	match index:
		1:
			local_position = Vector2(790.0, 280.0) if label.contains("КОЛЛАПС") else Vector2(1110.0, 470.0)
		2:
			local_position = Vector2(1050.0, 390.0)
		3:
			local_position = Vector2(485.0, 408.0) if label.contains("КАМЕРА") else Vector2(1440.0, 300.0)
		4:
			local_position = Vector2(1230.0, 345.0) if label.contains("ДРОН") else Vector2(1415.0, 550.0)
		6:
			local_position = Vector2(915.0, 395.0) if label.contains("ТЕНЬ") else Vector2(690.0, 232.0)
		7:
			local_position = Vector2(1050.0, 390.0) if label.contains("БАЛКА") else Vector2(1510.0, 402.0)
		8:
			local_position = Vector2(850.0, 377.0) if label.contains("ПАУКА") else Vector2(1080.0, 476.0)
		9:
			local_position = Vector2(830.0, 354.0) if label.contains("СЛЕД") else Vector2(1370.0, 535.0)
		10:
			local_position = Vector2(690.0, 498.0) if label.contains("ПРОЕКТОР") else Vector2(1505.0, 312.0)
		11:
			local_position = Vector2(1510.0, 300.0) if label.contains("ЗАПИСЬ") else Vector2(1070.0, 520.0)
		12:
			local_position = Vector2(760.0, 340.0) if label.contains("ПЛАМЯ") else Vector2(1370.0, 407.0)
		13:
			local_position = Vector2(620.0, 280.0) if label.contains("ПОВТОР") else Vector2(1280.0, 535.0)
		14:
			local_position = Vector2(1270.0, 405.0) if label.contains("ОТРАЖ") else Vector2(1510.0, 408.0)
		15:
			local_position = Vector2(1300.0, 280.0) if label.contains("ГОРОДА") else Vector2(1450.0, 505.0)
		16:
			local_position = Vector2(1200.0, 330.0) if label.contains("КОРИДОРА") else Vector2(1505.0, 312.0)
		17:
			local_position = Vector2(1170.0, 455.0) if label.contains("ПОЖАР") else Vector2(1460.0, 455.0)
		18:
			local_position = Vector2(1050.0, 390.0) if label.contains("КОНСТРУКЦИЯ") else Vector2(1320.0, 392.0)
	return global_position + local_position


func try_web_physical_piece(actor: CharacterBody2D) -> bool:
	if not is_instance_valid(actor) or not is_instance_valid(_beam) or not _beam.has_method("get_piece_probe"):
		return false
	var piece_probe: Dictionary = _beam.call("get_piece_probe")
	if bool(piece_probe.get("webbed", false)):
		return false
	if actor.global_position.distance_to(_beam.global_position) > 178.0:
		return false
	if not _beam.has_method("apply_web"):
		return false
	_beam.call("apply_web")
	if is_instance_valid(_mysterio):
		_mysterio.call("set_performance", "rescue")
	queue_redraw()
	return true




func get_stage_probe() -> Dictionary:
	var has_bugle := _episode_index in [3, 9, 11, 14, 17]
	var has_theatre := _episode_index in [10, 15, 16]
	var has_hologram := _episode_index == 1
	var has_beam := is_instance_valid(_beam)
	var focus_x := EPISODE_CAMERA_FOCUS_X[clampi(_episode_index, 0, EPISODE_CAMERA_FOCUS_X.size() - 1)]
	var event_focus := global_position + Vector2(focus_x, 360.0)
	var camera_view := Rect2()
	var event_focus_in_view := false
	var caption_in_view := false
	var camera := get_viewport().get_camera_2d() as Camera2D
	if is_instance_valid(camera):
		var zoom := camera.zoom
		var view_size := Vector2(
			get_viewport_rect().size.x / maxf(absf(zoom.x), 0.001),
			get_viewport_rect().size.y / maxf(absf(zoom.y), 0.001)
		)
		camera_view = Rect2(camera.global_position - view_size * 0.5, view_size)
		event_focus_in_view = camera_view.has_point(event_focus)
		var caption_rect := Rect2(camera_view.position + Vector2(24.0, 22.0), Vector2(670.0, 44.0))
		caption_in_view = camera_view.encloses(caption_rect)
	return {
		"episode": _episode_index,
		"location": _stage_name,
		"has_visible_event": _episode_index >= 0,
		"has_stage_label": not _stage_name.is_empty(),
		"has_bugle_set": has_bugle,
		"has_theatre_set": has_theatre,
		"has_hologram_building": has_hologram,
		"has_physical_beam": has_beam,
		"beam_probe": _beam.call("get_piece_probe") if has_beam and _beam.has_method("get_piece_probe") else {},
		"beam_global_position": _beam.global_position if has_beam else Vector2.ZERO,
		"crowd_count": _pedestrians.size(),
		"mysterio_visible": is_instance_valid(_mysterio) and _mysterio.visible,
		"mysterio_arriving": _arrival_active,
		"event_focus_global": event_focus,
		"camera_view_rect": camera_view,
		"event_focus_in_view": event_focus_in_view,
		"caption_in_view": caption_in_view,
		"action_started": _action_started
	}


func _build_floor() -> void:
	var floor_body := StaticBody2D.new()
	floor_body.name = "OpenStageFloor"
	floor_body.position = Vector2(1400.0, 623.0)
	floor_body.collision_layer = 1
	floor_body.collision_mask = 0
	var floor_shape := CollisionShape2D.new()
	floor_shape.name = "StageFloorCollision"
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(2800.0, 72.0)
	floor_shape.shape = rectangle
	floor_body.add_child(floor_shape)
	add_child(floor_body)

	var stage_lip := StaticBody2D.new()
	stage_lip.name = "LowStageLip"
	stage_lip.position = Vector2(2100.0, 535.0)
	stage_lip.collision_layer = 1
	stage_lip.collision_mask = 0
	var lip_shape := CollisionShape2D.new()
	var lip_rect := RectangleShape2D.new()
	lip_rect.size = Vector2(760.0, 20.0)
	lip_shape.shape = lip_rect
	stage_lip.add_child(lip_shape)
	add_child(stage_lip)


func _clear_stage_actors() -> void:
	for pedestrian in _pedestrians:
		if is_instance_valid(pedestrian):
			pedestrian.free()
	_pedestrians.clear()
	for piece in _pieces:
		if is_instance_valid(piece):
			piece.free()
	_pieces.clear()
	_beam = null
	_mysterio = null


func _spawn_crowd_for_episode() -> void:
	var positions: Array[float] = []
	var behaviour := Pedestrian.Behaviour.WALK
	match _episode_index:
		1, 2, 7, 12, 18:
			positions = [650.0, 820.0, 1110.0, 1280.0, 1460.0]
			behaviour = Pedestrian.Behaviour.PANIC
		5, 19:
			positions = [600.0, 770.0, 930.0, 1140.0, 1310.0, 1480.0]
			behaviour = Pedestrian.Behaviour.WAVE
		3, 11, 14, 17:
			positions = [570.0, 720.0, 1370.0]
			behaviour = Pedestrian.Behaviour.PHOTO
		4:
			positions = [700.0, 900.0, 1120.0, 1320.0]
			behaviour = Pedestrian.Behaviour.HIDE
		6, 8, 9, 10, 13, 15, 16:
			positions = [740.0, 1030.0, 1290.0]
			behaviour = Pedestrian.Behaviour.IDLE
		_:
			positions = [750.0, 1080.0, 1380.0]
			behaviour = Pedestrian.Behaviour.WALK

	for index in range(positions.size()):
		var pedestrian := PedestrianScene.instantiate() as Pedestrian
		pedestrian.name = "MysterioWitness_%02d" % (index + 1)
		add_child(pedestrian)
		var x := positions[index]
		pedestrian.configure(9100 + _episode_index * 113 + index * 17, Vector2(global_position.x + x, global_position.y + 580.0), Vector2(global_position.x + x - 105.0, global_position.x + x + 105.0))
		pedestrian.behaviour = behaviour
		if _episode_index in [5, 19]:
			pedestrian.facing_toward(global_position.x + 820.0)
		_pedestrians.append(pedestrian)


func _configure_mysterio_entrance() -> void:
	if not is_instance_valid(_mysterio):
		return
	var start_x := 780.0
	var finish_x := 780.0
	var finish_pose := "gesture"
	if _episode_index == 2:
		start_x = 1190.0
		finish_x = 820.0
		finish_pose = "rescue"
	elif _episode_index in [3, 17]:
		# The live interview guest enters from the visible left wing, not off-camera.
		start_x = 560.0
		finish_x = 850.0
		finish_pose = "gesture"
	elif _episode_index in [4, 7, 12, 18]:
		start_x = 1120.0
		finish_x = 800.0
		finish_pose = "rescue"
	elif _episode_index in [5, 11, 14, 19]:
		start_x = 790.0
		finish_x = 790.0
		finish_pose = "gesture"
	elif _episode_index == 8:
		start_x = 790.0
		finish_x = 790.0
		finish_pose = "idle"
	_mysterio.global_position = Vector2(global_position.x + start_x, global_position.y + 580.0)
	_mysterio.visible = true
	if _episode_index in [2, 3, 4, 7, 12, 17, 18]:
		_arrival_active = true
		_arrival_target_x = global_position.x + finish_x
		_arrival_finish_performance = finish_pose
		_mysterio.call("set_facing", -1.0 if finish_x < start_x else 1.0)
		_mysterio.call("set_performance", "walk")
	else:
		_mysterio.call("set_facing", -1.0)
		_mysterio.call("set_performance", finish_pose)


func _configure_physical_set_pieces() -> void:
	if _episode_index in [2, 7, 12, 16, 18]:
		var kind := "beam"
		var dimensions := Vector2(390.0, 38.0)
		if _episode_index == 12:
			kind = "debris"
			dimensions = Vector2(290.0, 54.0)
		elif _episode_index == 16:
			kind = "rig"
			dimensions = Vector2(340.0, 32.0)
		var piece := StagePieceScript.new() as RigidBody2D
		piece.name = "MysterioPhysicalBeam" if kind == "beam" else "MysterioPhysicalSetPiece"
		piece.call("configure", kind, dimensions, 10)
		# Physical set pieces are children of this stage, so position them in
		# stage-local coordinates. Assigning global_position before add_child()
		# would apply the 10,000px stage origin a second time on reparent.
		piece.position = Vector2(1050.0, 390.0)
		add_child(piece)
		_pieces.append(piece)
		_beam = piece


func _process(delta: float) -> void:
	_clock += delta
	_spotlight_phase += delta
	_screen_flicker = 0.88 + 0.12 * sin(_clock * 15.0)
	if _arrival_active and is_instance_valid(_mysterio):
		_mysterio.global_position.x = move_toward(_mysterio.global_position.x, _arrival_target_x, delta * 210.0)
		if absf(_mysterio.global_position.x - _arrival_target_x) <= 4.0:
			_arrival_active = false
			_mysterio.call("set_performance", _arrival_finish_performance)
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(-80.0, -150.0, 2960.0, 820.0), Color(0.025, 0.035, 0.066, 1.0), true)
	if _episode_index in [3, 9, 11, 14, 17]:
		_draw_bugle_set()
	elif _episode_index in [10, 15, 16]:
		_draw_theatre_set()
	else:
		_draw_city_set()

	draw_rect(Rect2(-80.0, 548.0, 2960.0, 78.0), Color(0.11, 0.13, 0.18), true)
	draw_line(Vector2(-80.0, 548.0), Vector2(2880.0, 548.0), STEEL_LIGHT, 3.0, true)
	for x in range(0, 2800, 140):
		draw_line(Vector2(float(x), 554.0), Vector2(float(x) + 48.0, 554.0), AMBER, 2.2, true)
	draw_line(Vector2(-80.0, 608.0), Vector2(2880.0, 608.0), INK, 5.0, true)
	draw_rect(Rect2(0.0, 566.0, 2800.0, 8.0), Color(0.22, 0.74, 0.91, 0.35), true)
	_draw_episode_event()
	_draw_location_caption()


func _draw_city_set() -> void:
	var night := _episode_index in [6, 8, 10, 13, 15, 16]
	var sky := Color(0.045, 0.075, 0.13) if night else Color(0.13, 0.20, 0.29)
	draw_rect(Rect2(-80.0, -150.0, 2960.0, 720.0), sky, true)
	draw_circle(Vector2(2260.0, 110.0), 52.0, Color(0.92, 0.74, 0.48, 0.18) if night else Color(0.95, 0.79, 0.53, 0.42))
	for index in range(8):
		var x := float(index) * 365.0 - 30.0
		var height := 230.0 + float((index * 73) % 170)
		var tint := Color(0.075, 0.11, 0.18) if night else Color(0.23, 0.31, 0.40)
		_draw_building(x, 535.0 - height, 305.0, height, tint)
	draw_rect(Rect2(-80.0, 502.0, 2960.0, 54.0), Color(0.21, 0.24, 0.29), true)
	draw_line(Vector2(-80.0, 501.0), Vector2(2880.0, 501.0), Color(0.61, 0.64, 0.67), 3.0, true)
	draw_rect(Rect2(-80.0, 556.0, 2960.0, 70.0), Color(0.065, 0.075, 0.10), true)
	for x in range(0, 2800, 260):
		draw_line(Vector2(float(x), 590.0), Vector2(float(x) + 92.0, 590.0), Color(0.83, 0.77, 0.58, 0.55), 3.0, true)
	for x in [120.0, 520.0, 1670.0, 2140.0]:
		draw_rect(Rect2(x, 455.0, 90.0, 48.0), Color(0.15, 0.18, 0.22), true)
		draw_rect(Rect2(x, 455.0, 90.0, 48.0), INK, false, 3.0)
		draw_line(Vector2(x + 8.0, 463.0), Vector2(x + 80.0, 463.0), Color(0.85, 0.23, 0.20), 4.0, true)
	_draw_building(2500.0, 250.0, 310.0, 285.0, Color(0.10, 0.16, 0.23))


func _draw_building(x: float, y: float, width: float, height: float, color: Color) -> void:
	draw_rect(Rect2(x, y, width, height), color, true)
	draw_rect(Rect2(x, y, width, height), INK, false, 5.0)
	draw_rect(Rect2(x + 12.0, y + 12.0, width - 24.0, 12.0), color.lightened(0.18), true)
	var columns := maxi(2, int(width / 48.0))
	var rows := maxi(2, int(height / 58.0))
	for row in range(rows):
		for column in range(columns):
			var wx := x + 22.0 + float(column) * ((width - 44.0) / float(columns))
			var wy := y + 38.0 + float(row) * 48.0
			if wy < y + height - 20.0:
				draw_rect(Rect2(wx, wy, 16.0, 23.0), Color(0.80, 0.67, 0.43, 0.60) if (row + column) % 3 == 0 else Color(0.20, 0.49, 0.63, 0.45), true)


func _draw_bugle_set() -> void:
	draw_rect(Rect2(-80.0, -150.0, 2960.0, 700.0), Color(0.055, 0.035, 0.055), true)
	draw_rect(Rect2(0.0, 10.0, 2800.0, 420.0), Color(0.11, 0.08, 0.12), true)
	for x in range(0, 2800, 350):
		draw_rect(Rect2(float(x) + 20.0, 42.0, 270.0, 330.0), Color(0.09, 0.10, 0.14), true)
		draw_rect(Rect2(float(x) + 20.0, 42.0, 270.0, 330.0), Color(0.30, 0.20, 0.23), false, 3.0)
	draw_rect(Rect2(450.0, 58.0, 900.0, 95.0), Color(0.50, 0.055, 0.08), true)
	draw_rect(Rect2(450.0, 58.0, 900.0, 95.0), INK, false, 4.0)
	draw_string(ThemeDB.fallback_font, Vector2(518.0, 124.0), "DAILY BUGLE", HORIZONTAL_ALIGNMENT_LEFT, 780.0, 48, Color(1.0, 0.93, 0.83))
	draw_string(ThemeDB.fallback_font, Vector2(742.0, 184.0), "LIVE NEWS  •  NEW YORK", HORIZONTAL_ALIGNMENT_LEFT, 450.0, 16, Color(0.54, 0.85, 0.95))
	_draw_camera_rig(485.0, 470.0)
	_draw_camera_rig(1510.0, 470.0)
	_draw_camera_rig(1880.0, 470.0)
	# Jameson is physically present behind the editor's desk, not just a dialogue nameplate.
	draw_rect(Rect2(1100.0, 407.0, 74.0, 136.0), Color(0.12, 0.16, 0.23), true)
	draw_rect(Rect2(1100.0, 407.0, 74.0, 136.0), INK, false, 4.0)
	draw_circle(Vector2(1137.0, 372.0), 27.0, Color(0.70, 0.49, 0.39))
	draw_circle(Vector2(1137.0, 354.0), 27.0, Color(0.70, 0.72, 0.72))
	draw_arc(Vector2(1137.0, 370.0), 26.0, PI, TAU, 24, Color(0.84, 0.86, 0.85), 6.0, true)
	draw_line(Vector2(1112.0, 425.0), Vector2(1060.0, 462.0), Color(0.12, 0.16, 0.23), 15.0, true)
	draw_line(Vector2(1160.0, 425.0), Vector2(1215.0, 454.0), Color(0.12, 0.16, 0.23), 15.0, true)
	draw_rect(Rect2(955.0, 493.0, 365.0, 29.0), Color(0.36, 0.18, 0.15), true)
	draw_rect(Rect2(955.0, 493.0, 365.0, 29.0), INK, false, 4.0)
	draw_string(ThemeDB.fallback_font, Vector2(1012.0, 394.0), "ДЖ. ДЖОНА ДЖЕЙМСОН", HORIZONTAL_ALIGNMENT_LEFT, 420.0, 16, Color(1.0, 0.78, 0.45))
	draw_circle(Vector2(1138.0, 470.0), 10.0, Color(0.22, 0.78, 0.95, _screen_flicker))
	draw_string(ThemeDB.fallback_font, Vector2(1470.0, 245.0), "ON AIR", HORIZONTAL_ALIGNMENT_LEFT, 160.0, 32, Color(1.0, 0.22, 0.20, _screen_flicker))


func _draw_camera_rig(x: float, y: float) -> void:
	draw_line(Vector2(x, y - 95.0), Vector2(x - 42.0, y), STEEL_LIGHT, 6.0, true)
	draw_line(Vector2(x, y - 95.0), Vector2(x + 42.0, y), STEEL_LIGHT, 6.0, true)
	draw_line(Vector2(x, y - 95.0), Vector2(x, y), INK, 4.0, true)
	draw_rect(Rect2(x - 36.0, y - 124.0, 72.0, 40.0), STEEL, true)
	draw_rect(Rect2(x - 36.0, y - 124.0, 72.0, 40.0), INK, false, 3.0)
	draw_circle(Vector2(x + 39.0, y - 104.0), 12.0, CYAN)
	draw_line(Vector2(x - 23.0, y - 117.0), Vector2(x + 20.0, y - 117.0), Color(0.73, 0.83, 0.90), 2.0, true)


func _draw_theatre_set() -> void:
	draw_rect(Rect2(-80.0, -150.0, 2960.0, 700.0), Color(0.025, 0.030, 0.055), true)
	for index in range(9):
		var x := float(index) * 330.0
		draw_rect(Rect2(x, 72.0, 265.0, 472.0), Color(0.07, 0.095, 0.14), true)
		draw_rect(Rect2(x + 16.0, 86.0, 232.0, 440.0), Color(0.035, 0.045, 0.075), false, 4.0)
		for row in range(7):
			var y := 114.0 + float(row) * 58.0
			draw_line(Vector2(x + 25.0, y), Vector2(x + 236.0, y), Color(0.24, 0.27, 0.38, 0.58), 2.0, true)
	draw_rect(Rect2(-20.0, 15.0, 2860.0, 18.0), STEEL, true)
	for x in range(0, 2800, 170):
		draw_line(Vector2(float(x), 34.0), Vector2(float(x) + 52.0, 94.0), STEEL_LIGHT, 5.0, true)
		draw_line(Vector2(float(x) + 52.0, 94.0), Vector2(float(x) + 104.0, 34.0), STEEL_LIGHT, 5.0, true)
	for index in range(7):
		var x := 170.0 + float(index) * 390.0
		var flicker := 0.75 + 0.25 * sin(_clock * 2.0 + float(index) * 1.7)
		draw_line(Vector2(x, 36.0), Vector2(x, 137.0), STEEL_LIGHT, 3.0, true)
		draw_circle(Vector2(x, 150.0), 22.0, INK)
		draw_circle(Vector2(x, 150.0), 10.0, Color(CYAN.r, CYAN.g, CYAN.b, 0.45 * flicker))
		draw_polygon(PackedVector2Array([
			Vector2(x - 17.0, 158.0), Vector2(x + 17.0, 158.0),
			Vector2(x + 132.0, 375.0), Vector2(x - 132.0, 375.0)
		]), PackedColorArray([Color(0.18, 0.70, 0.96, 0.045 * flicker)]))
	var curtain := PackedVector2Array([
		Vector2(80.0, 90.0), Vector2(430.0, 90.0), Vector2(390.0, 415.0),
		Vector2(345.0, 445.0), Vector2(290.0, 421.0), Vector2(245.0, 468.0),
		Vector2(195.0, 437.0), Vector2(145.0, 455.0), Vector2(95.0, 420.0)
	])
	draw_colored_polygon(curtain, Color(0.22, 0.035, 0.09, 0.94))
	var closed := curtain.duplicate()
	closed.append(curtain[0])
	draw_polyline(closed, INK, 4.0, true)
	for index in range(5):
		var x := 120.0 + float(index) * 58.0
		draw_line(Vector2(x, 105.0), Vector2(x - 18.0, 405.0), Color(0.58, 0.11, 0.21, 0.65), 3.0, true)
	for index in range(3):
		var x := 1450.0 + float(index) * 360.0
		draw_rect(Rect2(x - 36.0, 439.0, 72.0, 54.0), STEEL, true)
		draw_rect(Rect2(x - 36.0, 439.0, 72.0, 54.0), INK, false, 3.0)
		draw_circle(Vector2(x, 465.0), 9.0, CYAN if index != 1 else AMBER)
	draw_string(ThemeDB.fallback_font, Vector2(640.0, 220.0), "ЗАБРОШЕННАЯ СЦЕНА", HORIZONTAL_ALIGNMENT_LEFT, 600.0, 30, Color(0.80, 0.87, 0.95))
	draw_string(ThemeDB.fallback_font, Vector2(640.0, 253.0), "ПРОЕКТОРЫ  •  КАБЕЛИ  •  ПОДВЕСНЫЕ ФЕРМЫ", HORIZONTAL_ALIGNMENT_LEFT, 850.0, 16, Color(0.40, 0.78, 0.91))


func _draw_episode_event() -> void:
	match _episode_index:
		0:
			_draw_barricades()
			draw_string(ThemeDB.fallback_font, Vector2(165.0, 250.0), "ГОРОД ВОССТАНАВЛИВАЕТСЯ", HORIZONTAL_ALIGNMENT_LEFT, 650.0, 27, Color(0.96, 0.82, 0.55))
			draw_rect(Rect2(1120.0, 365.0, 250.0, 95.0), Color(0.10, 0.16, 0.22), true)
			draw_string(ThemeDB.fallback_font, Vector2(1140.0, 420.0), "УБОРКА ГОРОДА", HORIZONTAL_ALIGNMENT_LEFT, 210.0, 22, Color(0.85, 0.90, 0.95))
		1:
			_draw_projected_building()
			_draw_barricades()
			_draw_rubble(1110.0, 486.0)
			draw_string(ThemeDB.fallback_font, Vector2(610.0, 115.0), "ЭКРАН ТРАНСЛЯЦИИ", HORIZONTAL_ALIGNMENT_LEFT, 450.0, 20, Color(1.0, 0.38, 0.33))
		2:
			_draw_scaffold(650.0, 160.0)
			_draw_caution_tape(600.0, 505.0, 1420.0)
			draw_string(ThemeDB.fallback_font, Vector2(770.0, 190.0), "ОПАСНОСТЬ: НЕУСТОЙЧИВАЯ БАЛКА", HORIZONTAL_ALIGNMENT_LEFT, 620.0, 20, Color(1.0, 0.70, 0.36))
			_draw_rescue_marker(970.0, 480.0)
		3:
			draw_string(ThemeDB.fallback_font, Vector2(600.0, 215.0), "ПРОВЕРКА ЗАПИСЕЙ ПЕРЕД ИНТЕРВЬЮ", HORIZONTAL_ALIGNMENT_LEFT, 650.0, 20, Color(0.96, 0.84, 0.57))
			_draw_small_recording_screen(1300.0, 220.0, "КАДР БЕЗ ИСТОЧНИКА")
		4:
			_draw_barricades()
			_draw_route_decoy_street()
			_draw_rescue_marker(970.0, 480.0)
			draw_string(ThemeDB.fallback_font, Vector2(600.0, 190.0), "СЕВЕРНЫЙ ВЫХОД / УЛИЦА ПЕРЕКРЫТА", HORIZONTAL_ALIGNMENT_LEFT, 680.0, 20, Color(0.38, 0.91, 0.80))
		5:
			draw_string(ThemeDB.fallback_font, Vector2(650.0, 210.0), "ЖИТЕЛИ БЛАГОДАРЯТ НОВОГО ГЕРОЯ", HORIZONTAL_ALIGNMENT_LEFT, 700.0, 22, Color(0.97, 0.84, 0.55))
			_draw_rescue_marker(900.0, 480.0)
		6:
			_draw_shop_window(670.0, 205.0)
			_draw_wall_spotlight(690.0, 190.0)
			draw_string(ThemeDB.fallback_font, Vector2(610.0, 170.0), "ОТРАЖЕНИЕ НЕ СОВПАДАЕТ", HORIZONTAL_ALIGNMENT_LEFT, 570.0, 19, Color(0.80, 0.66, 1.0))
		7:
			_draw_scaffold(720.0, 150.0)
			_draw_rubble(1030.0, 484.0)
			_draw_winch(1510.0, 360.0)
			_draw_rescue_marker(1260.0, 480.0)
		8:
			_draw_surveillance_screen(620.0, 190.0, "НЕИЗВЕСТНЫЙ ЧЕЛОВЕК-ПАУК")
			draw_string(ThemeDB.fallback_font, Vector2(680.0, 450.0), "КАМЕРА 04  •  ФАЙЛ НЕ ПРОВЕРЕН", HORIZONTAL_ALIGNMENT_LEFT, 550.0, 18, Color(0.98, 0.72, 0.40))
		9:
			_draw_surveillance_screen(590.0, 190.0, "ИСТОЧНИК ВИДЕО НЕИЗВЕСТЕН")
			# Camera and local recorder are separate physical parts of the station.
			_draw_camera_rig(1460.0, 470.0)
			_draw_cctv_console(1370.0, 493.0)
			draw_string(ThemeDB.fallback_font, Vector2(620.0, 470.0), "ОРИГИНАЛ НЕ ПОЛУЧЕН", HORIZONTAL_ALIGNMENT_LEFT, 470.0, 19, Color(1.0, 0.54, 0.43))
		10:
			_draw_projectors_and_drones()
		11:
			draw_string(ThemeDB.fallback_font, Vector2(580.0, 220.0), "DAILY BUGLE В ПРЯМОМ ЭФИРЕ", HORIZONTAL_ALIGNMENT_LEFT, 700.0, 24, Color(1.0, 0.82, 0.54))
			_draw_small_recording_screen(1350.0, 220.0, "ИСХОДНАЯ ЗАПИСЬ")
		12:
			# The projection target itself draws the fire; the set only grounds it in the street.
			_draw_rubble(1080.0, 486.0)
			_draw_winch(1370.0, 365.0)
			draw_string(ThemeDB.fallback_font, Vector2(600.0, 140.0), "ВНИМАНИЕ: ЧАСТЬ ПОЖАРА — ПРОЕКЦИЯ", HORIZONTAL_ALIGNMENT_LEFT, 720.0, 19, Color(1.0, 0.48, 0.34))
		13:
			_draw_surveillance_screen(450.0, 190.0, "КАМЕРА A / МЕСТО 01")
			_draw_surveillance_screen(1160.0, 190.0, "КАМЕРА B / МЕСТО 02")
			_draw_cctv_console(1280.0, 493.0)
			draw_string(ThemeDB.fallback_font, Vector2(690.0, 475.0), "ОДИН КОСТЮМ  •  ДВЕ КООРДИНАТЫ", HORIZONTAL_ALIGNMENT_LEFT, 700.0, 20, Color(0.86, 0.78, 1.0))
		14:
			draw_string(ThemeDB.fallback_font, Vector2(590.0, 220.0), "ЗАЯВЛЕНИЕ МИСТЕРИО ДЛЯ ПРЕССЫ", HORIZONTAL_ALIGNMENT_LEFT, 760.0, 21, Color(0.96, 0.83, 0.56))
			draw_rect(Rect2(820.0, 445.0, 260.0, 70.0), Color(0.32, 0.09, 0.11), true)
			draw_string(ThemeDB.fallback_font, Vector2(865.0, 492.0), "ПРЕССА", HORIZONTAL_ALIGNMENT_LEFT, 180.0, 26, Color(1.0, 0.91, 0.82))
			_draw_reflection_panel(1270.0, 405.0)
			# The mixed camera node is the camera itself; don't paint a second camera over it.
		15:
			draw_string(ThemeDB.fallback_font, Vector2(620.0, 490.0), "ИССЛЕДУЙ ПЛОЩАДКУ И ОБОРУДОВАНИЕ", HORIZONTAL_ALIGNMENT_LEFT, 740.0, 18, Color(0.76, 0.84, 0.92))
			_draw_city_rehearsal_projection()
			_draw_optical_projector(1450.0, 212.0)
			_draw_caution_tape(700.0, 505.0, 1740.0)
		16:
			_draw_projectors_and_drones()
			_draw_lift_drive(1050.0, 390.0)
			draw_string(ThemeDB.fallback_font, Vector2(630.0, 185.0), "ЛОЖНЫЙ ПРОХОД  •  НАСТОЯЩИЙ ПРИВОД", HORIZONTAL_ALIGNMENT_LEFT, 800.0, 19, Color(1.0, 0.71, 0.37))
			_draw_rescue_marker(1180.0, 480.0)
		17:
			draw_string(ThemeDB.fallback_font, Vector2(585.0, 215.0), "ПРЯМОЙ ЭФИР / ДЕМОНСТРАЦИЯ ЭВАКУАЦИИ", HORIZONTAL_ALIGNMENT_LEFT, 800.0, 22, Color(1.0, 0.35, 0.30))
			# The two inspection targets draw the projected fire and real beacon; this screen frames them.
			draw_rect(Rect2(1000.0, 245.0, 360.0, 225.0), Color(0.012, 0.025, 0.045), true)
			draw_rect(Rect2(1000.0, 245.0, 360.0, 225.0), CYAN, false, 4.0)
			draw_string(ThemeDB.fallback_font, Vector2(1030.0, 280.0), "УЧЕБНАЯ ПРОЕКЦИЯ", HORIZONTAL_ALIGNMENT_LEFT, 300.0, 16, Color(0.97, 0.72, 0.54))
			draw_string(ThemeDB.fallback_font, Vector2(1395.0, 530.0), "РЕАЛЬНЫЙ МАЯК", HORIZONTAL_ALIGNMENT_LEFT, 240.0, 16, Color(0.62, 0.90, 0.98))
		18:
			_draw_scaffold(660.0, 150.0)
			_draw_rubble(1060.0, 484.0)
			_draw_winch(1320.0, 350.0)
			_draw_caution_tape(590.0, 505.0, 1480.0)
		19:
			draw_string(ThemeDB.fallback_font, Vector2(600.0, 210.0), "СПАСИБО, МИСТЕРИО!", HORIZONTAL_ALIGNMENT_LEFT, 700.0, 30, Color(1.0, 0.84, 0.52))
			_draw_rescue_marker(970.0, 480.0)
			for index in range(5):
				var x := 690.0 + float(index) * 130.0
				draw_arc(Vector2(x, 395.0), 24.0 + sin(_clock * 3.0 + float(index)) * 5.0, PI, TAU, 20, Color(1.0, 0.78, 0.36, 0.80), 3.0, true)


func _draw_location_caption() -> void:
	# Keep the scene label attached to the viewport, not to stage coordinates
	# that sit above the camera's actual framing.
	var caption_position := Vector2(24.0, 22.0)
	var camera := get_viewport().get_camera_2d() as Camera2D
	if is_instance_valid(camera):
		var zoom := camera.zoom
		var view_size := Vector2(
			get_viewport_rect().size.x / maxf(absf(zoom.x), 0.001),
			get_viewport_rect().size.y / maxf(absf(zoom.y), 0.001)
		)
		var camera_top_left_local := camera.global_position - global_position - view_size * 0.5
		caption_position = camera_top_left_local + Vector2(24.0, 22.0)
	draw_rect(Rect2(caption_position, Vector2(670.0, 44.0)), Color(0.008, 0.018, 0.035, 0.91), true)
	draw_rect(Rect2(caption_position, Vector2(670.0, 44.0)), Color(0.22, 0.73, 0.91, 0.90), false, 2.0)
	draw_string(ThemeDB.fallback_font, caption_position + Vector2(18.0, 29.0), "МЕСТО: " + _stage_name, HORIZONTAL_ALIGNMENT_LEFT, 630.0, 17, Color(0.92, 0.96, 1.0))


func _draw_barricades() -> void:
	for x in [560.0, 760.0, 1260.0, 1450.0]:
		draw_rect(Rect2(x, 474.0, 112.0, 31.0), Color(0.78, 0.33, 0.12), true)
		draw_rect(Rect2(x, 474.0, 112.0, 31.0), INK, false, 3.0)
		for mark in range(3):
			draw_line(Vector2(x + 12.0 + float(mark) * 37.0, 476.0), Vector2(x + 31.0 + float(mark) * 37.0, 502.0), Color(1.0, 0.85, 0.62), 5.0, true)


func _draw_projected_building() -> void:
	var pulse := 0.55 + 0.45 * sin(_clock * 2.8)
	var collapse := 0.5 + 0.5 * sin(_clock * 1.65)
	var lean := collapse * 42.0
	# The plaza screen shows an enormous holographic tower that visibly buckles
	# and shears sideways; it is not just a dialogue line about a collapse.
	draw_rect(Rect2(620.0, 78.0, 366.0, 414.0), Color(0.008, 0.018, 0.034, 0.98), true)
	draw_rect(Rect2(620.0, 78.0, 366.0, 414.0), Color(0.30, 0.79, 0.97, 0.94), false, 5.0)
	draw_rect(Rect2(636.0, 94.0, 334.0, 382.0), Color(0.035, 0.11, 0.18, 0.94), true)
	var tower := PackedVector2Array([
		Vector2(665.0, 465.0), Vector2(690.0 + lean * 0.12, 175.0),
		Vector2(780.0 + lean * 0.55, 115.0 + collapse * 28.0),
		Vector2(892.0 + lean, 178.0 + collapse * 42.0),
		Vector2(918.0, 465.0)
	])
	draw_colored_polygon(tower, Color(0.16, 0.39, 0.61, 0.34 + pulse * 0.12))
	var closed := tower.duplicate()
	closed.append(tower[0])
	draw_polyline(closed, Color(0.25, 0.83, 0.97, 0.90), 4.0, true)
	for row in range(7):
		var y := 210.0 + float(row) * 34.0
		var shear := lean * (float(row) / 7.0)
		draw_line(Vector2(700.0 + shear * 0.15, y), Vector2(882.0 + shear, y + collapse * 4.0), Color(0.60, 0.91, 1.0, 0.58), 2.0, true)
	for column in range(4):
		var x := 720.0 + float(column) * 42.0
		draw_line(Vector2(x + lean * 0.22, 194.0), Vector2(x - 7.0 + lean, 450.0), Color(0.60, 0.91, 1.0, 0.48), 2.0, true)
	var crack_y := 220.0 + collapse * 140.0
	draw_line(Vector2(688.0, crack_y), Vector2(905.0, 405.0 + collapse * 24.0), Color(0.84, 0.46, 1.0, 0.90), 6.0, true)
	draw_line(Vector2(905.0, 220.0 + collapse * 30.0), Vector2(700.0, 405.0), Color(0.84, 0.46, 1.0, 0.90), 6.0, true)
	for fragment in range(3):
		var fragment_x := 720.0 + float(fragment) * 78.0 + lean * (0.35 + float(fragment) * 0.12)
		var fall := fposmod(_clock * 88.0 + float(fragment) * 91.0, 230.0)
		draw_colored_polygon(PackedVector2Array([
			Vector2(fragment_x, 184.0 + fall), Vector2(fragment_x + 34.0, 194.0 + fall),
			Vector2(fragment_x + 22.0, 214.0 + fall), Vector2(fragment_x - 8.0, 205.0 + fall)
		]), Color(0.31, 0.74, 0.94, 0.65))
	for scan in range(11):
		var y := 112.0 + float(scan) * 32.0
		draw_line(Vector2(640.0, y), Vector2(954.0, y), Color(0.60, 0.94, 1.0, 0.09 * pulse), 1.0, true)
	draw_string(ThemeDB.fallback_font, Vector2(650.0, 119.0), "LIVE FEED  •  ОБРУШЕНИЕ", HORIZONTAL_ALIGNMENT_LEFT, 310.0, 15, Color(1.0, 0.45, 0.34))
	draw_circle(Vector2(790.0, 305.0), 105.0, Color(0.38, 0.18, 0.62, 0.045 + pulse * 0.04))


func _draw_city_rehearsal_projection() -> void:
	# The theatre's front scrim carries a controlled cityscape test image.
	var pulse := 0.52 + 0.12 * sin(_clock * 2.2)
	draw_rect(Rect2(850.0, 120.0, 920.0, 350.0), Color(0.008, 0.022, 0.042, 0.96), true)
	draw_rect(Rect2(850.0, 120.0, 920.0, 350.0), Color(CYAN.r, CYAN.g, CYAN.b, 0.78), false, 4.0)
	for index in range(8):
		var x := 890.0 + float(index) * 108.0
		var width := 74.0 + float(index % 3) * 10.0
		var height := 112.0 + float((index * 47) % 112)
		var y := 432.0 - height
		var glow := Color(0.20, 0.72, 0.92, pulse)
		draw_rect(Rect2(x, y, width, height), Color(0.07, 0.30, 0.48, 0.34))
		draw_rect(Rect2(x, y, width, height), glow, false, 2.0)
		for row in range(4):
			for column in range(2):
				var wx := x + 13.0 + float(column) * 30.0
				var wy := y + 18.0 + float(row) * 23.0
				if wy < 420.0:
					draw_rect(Rect2(wx, wy, 12.0, 10.0), Color(0.40, 0.91, 1.0, 0.40 * pulse), true)
	for scan in range(10):
		var y := 142.0 + float(scan) * 30.0
		draw_line(Vector2(866.0, y), Vector2(1753.0, y), Color(0.56, 0.90, 1.0, 0.10), 1.0, true)
	draw_string(ThemeDB.fallback_font, Vector2(890.0, 154.0), "ПРОЕКЦИЯ ГОРОДСКОГО МАКЕТА", HORIZONTAL_ALIGNMENT_LEFT, 520.0, 17, Color(0.75, 0.94, 1.0))


func _draw_route_decoy_street() -> void:
	# The false exit is projected onto a real, visibly sealed service alley.
	# The nearby drone is the only new moving source of the duplicate route signal.
	var wall := Rect2(1300.0, 330.0, 270.0, 220.0)
	draw_rect(wall, Color(0.18, 0.22, 0.28), true)
	draw_rect(wall, INK, false, 5.0)
	for row in range(5):
		var y := 350.0 + float(row) * 38.0
		draw_line(Vector2(1310.0, y), Vector2(1560.0, y), Color(0.34, 0.40, 0.48), 2.0, true)
	for column in range(5):
		var x := 1320.0 + float(column) * 48.0
		draw_line(Vector2(x, 340.0), Vector2(x - 10.0, 545.0), Color(0.13, 0.17, 0.22), 2.0, true)
	# Locked roller gate: the projected doorway will sit exactly over this panel.
	draw_rect(Rect2(1360.0, 415.0, 145.0, 135.0), Color(0.07, 0.10, 0.15), true)
	draw_rect(Rect2(1360.0, 415.0, 145.0, 135.0), STEEL_LIGHT, false, 4.0)
	for stripe in range(8):
		var x := 1370.0 + float(stripe) * 18.0
		draw_line(Vector2(x, 421.0), Vector2(x, 545.0), STEEL, 3.0, true)
	draw_rect(Rect2(1403.0, 438.0, 58.0, 28.0), Color(0.54, 0.10, 0.09), true)
	draw_rect(Rect2(1403.0, 438.0, 58.0, 28.0), INK, false, 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(1410.0, 458.0), "ЗАКРЫТО", HORIZONTAL_ALIGNMENT_LEFT, 48.0, 10, Color(1.0, 0.91, 0.83))
	# The genuine evacuation route is on the opposite side and clearly marked.
	for index in range(3):
		var x := 810.0 + float(index) * 78.0
		draw_line(Vector2(x, 444.0), Vector2(x + 36.0, 444.0), Color(0.27, 0.94, 0.77, 0.70), 4.0, true)
		draw_line(Vector2(x + 26.0, 435.0), Vector2(x + 36.0, 444.0), Color(0.27, 0.94, 0.77, 0.70), 4.0, true)
		draw_line(Vector2(x + 26.0, 453.0), Vector2(x + 36.0, 444.0), Color(0.27, 0.94, 0.77, 0.70), 4.0, true)


func _draw_scaffold(x: float, y: float) -> void:
	for offset in [0.0, 250.0, 500.0, 750.0]:
		draw_line(Vector2(x + offset, y), Vector2(x + offset, 520.0), STEEL_LIGHT, 8.0, true)
	for row in [0.0, 150.0, 300.0]:
		draw_line(Vector2(x, y + row), Vector2(x + 750.0, y + row), STEEL_LIGHT, 7.0, true)
	for offset in [0.0, 250.0, 500.0]:
		draw_line(Vector2(x + offset, y + 150.0), Vector2(x + offset + 250.0, y + 300.0), Color(0.30, 0.39, 0.49), 5.0, true)
	draw_rect(Rect2(x + 90.0, y + 290.0, 580.0, 18.0), Color(0.78, 0.49, 0.20), true)
	draw_line(Vector2(x + 90.0, y + 290.0), Vector2(x + 670.0, y + 290.0), Color(1.0, 0.79, 0.45), 3.0, true)


func _draw_caution_tape(x: float, y: float, width: float) -> void:
	draw_rect(Rect2(x, y, width, 10.0), Color(0.90, 0.68, 0.23), true)
	for offset in range(0, int(width), 44):
		draw_line(Vector2(x + float(offset), y), Vector2(x + float(offset) + 14.0, y + 10.0), INK, 4.0, true)


func _draw_rescue_marker(x: float, y: float) -> void:
	var pulse := 0.5 + 0.5 * sin(_clock * 4.0)
	draw_circle(Vector2(x, y - 15.0), 30.0 + pulse * 5.0, Color(0.20, 0.91, 0.73, 0.10))
	draw_arc(Vector2(x, y - 15.0), 26.0 + pulse * 5.0, 0.0, TAU, 32, Color(0.36, 1.0, 0.80, 0.85), 3.0, true)
	draw_string(ThemeDB.fallback_font, Vector2(x - 78.0, y - 48.0), "СПАСЕНИЕ", HORIZONTAL_ALIGNMENT_CENTER, 156.0, 14, Color(0.60, 1.0, 0.83))


func _draw_rubble(x: float, y: float) -> void:
	draw_colored_polygon(PackedVector2Array([
		Vector2(x - 120.0, y), Vector2(x - 74.0, y - 45.0),
		Vector2(x - 30.0, y - 15.0), Vector2(x + 18.0, y - 60.0),
		Vector2(x + 83.0, y - 23.0), Vector2(x + 124.0, y)
	]), Color(0.36, 0.39, 0.42))
	draw_polyline(PackedVector2Array([
		Vector2(x - 120.0, y), Vector2(x - 74.0, y - 45.0),
		Vector2(x - 30.0, y - 15.0), Vector2(x + 18.0, y - 60.0),
		Vector2(x + 83.0, y - 23.0), Vector2(x + 124.0, y)
	]), INK, 4.0, true)


func _draw_shop_window(x: float, y: float) -> void:
	draw_rect(Rect2(x, y, 260.0, 260.0), Color(0.07, 0.18, 0.27), true)
	draw_rect(Rect2(x, y, 260.0, 260.0), Color(0.66, 0.80, 0.87), false, 5.0)
	draw_line(Vector2(x + 130.0, y), Vector2(x + 130.0, y + 260.0), Color(0.56, 0.71, 0.82), 4.0, true)
	draw_line(Vector2(x, y + 130.0), Vector2(x + 260.0, y + 130.0), Color(0.56, 0.71, 0.82), 4.0, true)
	draw_circle(Vector2(x + 80.0, y + 100.0), 42.0, Color(0.28, 0.79, 0.95, 0.18))
	draw_circle(Vector2(x + 205.0, y + 106.0), 42.0, Color(0.31, 0.23, 0.45, 0.25))


func _draw_reflection_panel(x: float, y: float) -> void:
	# Real glass pane. The delayed reflected figure is drawn by the illusion target.
	draw_rect(Rect2(x - 58.0, y - 92.0, 116.0, 184.0), Color(0.08, 0.18, 0.27, 0.62), true)
	draw_rect(Rect2(x - 58.0, y - 92.0, 116.0, 184.0), Color(0.60, 0.82, 0.90, 0.92), false, 3.0)
	draw_line(Vector2(x - 42.0, y - 82.0), Vector2(x - 18.0, y + 78.0), Color(0.86, 0.95, 1.0, 0.34), 2.0, true)
	draw_line(Vector2(x + 34.0, y - 84.0), Vector2(x + 49.0, y + 66.0), Color(0.86, 0.95, 1.0, 0.24), 1.5, true)
	draw_line(Vector2(x - 54.0, y + 25.0), Vector2(x + 54.0, y + 25.0), Color(0.38, 0.62, 0.76, 0.34), 1.2, true)


func _draw_optical_projector(x: float, y: float) -> void:
	# The city scrim is fed by a real, truss-mounted projector that the player can inspect.
	draw_line(Vector2(x - 17.0, y - 56.0), Vector2(x - 17.0, y - 92.0), INK, 7.0, true)
	draw_line(Vector2(x - 17.0, y - 56.0), Vector2(x - 17.0, y - 92.0), STEEL_LIGHT, 3.0, true)
	draw_line(Vector2(x - 17.0, y - 92.0), Vector2(x + 18.0, y - 92.0), INK, 7.0, true)
	draw_line(Vector2(x - 17.0, y - 92.0), Vector2(x + 18.0, y - 92.0), STEEL_LIGHT, 3.0, true)
	draw_rect(Rect2(x - 34.0, y - 60.0, 68.0, 44.0), STEEL, true)
	draw_rect(Rect2(x - 34.0, y - 60.0, 68.0, 44.0), INK, false, 3.0)
	draw_circle(Vector2(x + 31.0, y - 38.0), 13.0, INK)
	draw_circle(Vector2(x + 31.0, y - 38.0), 8.0, CYAN)
	draw_circle(Vector2(x + 31.0, y - 38.0), 3.0, Color(0.03, 0.08, 0.13))
	draw_rect(Rect2(x - 23.0, y - 51.0, 27.0, 5.0), STEEL_LIGHT, true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(x + 40.0, y - 48.0), Vector2(x + 40.0, y - 28.0),
		Vector2(x - 190.0, y + 178.0), Vector2(x - 260.0, y + 178.0)
	]), Color(0.32, 0.83, 1.0, 0.085))
	draw_arc(Vector2(x + 31.0, y - 38.0), 21.0, -0.55, 0.55, 20, CYAN, 1.4, true)


func _draw_lift_drive(x: float, y: float) -> void:
	# Overhead hoist motor connected to the actual rigid-body stage bar.
	draw_line(Vector2(x - 170.0, y - 146.0), Vector2(x + 170.0, y - 146.0), INK, 12.0, true)
	draw_line(Vector2(x - 170.0, y - 146.0), Vector2(x + 170.0, y - 146.0), STEEL_LIGHT, 7.0, true)
	draw_rect(Rect2(x - 58.0, y - 132.0, 116.0, 64.0), STEEL, true)
	draw_rect(Rect2(x - 58.0, y - 132.0, 116.0, 64.0), INK, false, 4.0)
	draw_circle(Vector2(x, y - 100.0), 23.0, Color(0.06, 0.11, 0.17))
	draw_circle(Vector2(x, y - 100.0), 15.0, AMBER)
	draw_circle(Vector2(x, y - 100.0), 5.0, INK)
	draw_line(Vector2(x - 34.0, y - 68.0), Vector2(x - 34.0, y - 8.0), Color(0.75, 0.80, 0.86), 3.0, true)
	draw_line(Vector2(x + 34.0, y - 68.0), Vector2(x + 34.0, y - 8.0), Color(0.75, 0.80, 0.86), 3.0, true)
	draw_circle(Vector2(x - 46.0, y - 119.0), 3.0, CYAN)
	draw_circle(Vector2(x + 46.0, y - 119.0), 3.0, CYAN)


func _draw_wall_spotlight(x: float, y: float) -> void:
	# A real wall-mounted lamp explains the displaced shadow and glass reflection.
	draw_line(Vector2(x - 25.0, y - 18.0), Vector2(x - 25.0, y + 18.0), INK, 7.0, true)
	draw_line(Vector2(x - 25.0, y - 18.0), Vector2(x - 25.0, y + 18.0), STEEL_LIGHT, 3.0, true)
	draw_rect(Rect2(x - 17.0, y - 15.0, 46.0, 30.0), STEEL, true)
	draw_rect(Rect2(x - 17.0, y - 15.0, 46.0, 30.0), INK, false, 3.0)
	draw_circle(Vector2(x + 28.0, y), 11.0, INK)
	draw_circle(Vector2(x + 28.0, y), 7.0, Color(0.55, 0.90, 1.0, 0.95))
	draw_colored_polygon(PackedVector2Array([
		Vector2(x + 34.0, y - 8.0), Vector2(x + 34.0, y + 8.0),
		Vector2(x + 255.0, y + 230.0), Vector2(x + 190.0, y + 230.0)
	]), Color(0.30, 0.76, 0.98, 0.055))


func _draw_wrong_shadow(x: float, y: float) -> void:
	var pulse := 0.5 + 0.5 * sin(_clock * 2.0)
	draw_colored_polygon(PackedVector2Array([
		Vector2(x, y), Vector2(x - 64.0, y - 170.0),
		Vector2(x + 10.0, y - 205.0), Vector2(x + 72.0, y - 110.0),
		Vector2(x + 60.0, y)
	]), Color(0.49, 0.26, 0.78, 0.25 + pulse * 0.13))
	draw_line(Vector2(x - 22.0, y - 110.0), Vector2(x + 35.0, y - 105.0), VIOLET, 4.0, true)


func _draw_cctv_console(x: float, y: float) -> void:
	# The local recorder has a believable home below the two CCTV screens.
	draw_rect(Rect2(x - 112.0, y, 224.0, 14.0), STEEL, true)
	draw_rect(Rect2(x - 112.0, y, 224.0, 14.0), INK, false, 3.0)
	draw_line(Vector2(x - 98.0, y + 14.0), Vector2(x - 98.0, y + 56.0), STEEL_LIGHT, 6.0, true)
	draw_line(Vector2(x + 98.0, y + 14.0), Vector2(x + 98.0, y + 56.0), STEEL_LIGHT, 6.0, true)
	draw_rect(Rect2(x - 84.0, y + 23.0, 168.0, 30.0), Color(0.08, 0.12, 0.18), true)
	draw_rect(Rect2(x - 84.0, y + 23.0, 168.0, 30.0), INK, false, 2.0)
	for index in range(6):
		draw_circle(Vector2(x - 65.0 + float(index) * 25.0, y + 38.0), 2.5, CYAN if index % 2 == 0 else AMBER)


func _draw_small_recording_screen(x: float, y: float, caption: String) -> void:
	# A compact monitor that fits the Bugle interview camera framing.
	draw_rect(Rect2(x, y, 300.0, 174.0), Color(0.012, 0.022, 0.038), true)
	draw_rect(Rect2(x, y, 300.0, 174.0), STEEL_LIGHT, false, 5.0)
	draw_rect(Rect2(x + 10.0, y + 10.0, 280.0, 145.0), Color(0.045, 0.12, 0.17), true)
	for row in range(5):
		var line_y := y + 34.0 + float(row) * 23.0
		draw_line(Vector2(x + 18.0, line_y), Vector2(x + 282.0, line_y), Color(0.35, 0.75, 0.80, 0.17), 1.0, true)
	draw_circle(Vector2(x + 150.0, y + 62.0), 17.0, Color(0.65, 0.14, 0.17, 0.86))
	draw_rect(Rect2(x + 128.0, y + 80.0, 44.0, 52.0), Color(0.60, 0.10, 0.15, 0.84), true)
	draw_line(Vector2(x + 139.0, y + 91.0), Vector2(x + 117.0, y + 143.0), Color(0.18, 0.34, 0.68), 10.0, true)
	draw_line(Vector2(x + 161.0, y + 91.0), Vector2(x + 183.0, y + 143.0), Color(0.18, 0.34, 0.68), 10.0, true)
	draw_string(ThemeDB.fallback_font, Vector2(x + 18.0, y + 29.0), "REC", HORIZONTAL_ALIGNMENT_LEFT, 70.0, 12, Color(1.0, 0.34, 0.29))
	draw_string(ThemeDB.fallback_font, Vector2(x + 17.0, y + 168.0), caption, HORIZONTAL_ALIGNMENT_LEFT, 260.0, 13, Color(0.82, 0.93, 0.96))


func _draw_surveillance_screen(x: float, y: float, caption: String) -> void:
	draw_rect(Rect2(x, y, 480.0, 265.0), Color(0.015, 0.025, 0.040), true)
	draw_rect(Rect2(x, y, 480.0, 265.0), STEEL_LIGHT, false, 7.0)
	draw_rect(Rect2(x + 12.0, y + 12.0, 456.0, 228.0), Color(0.05, 0.13, 0.17), true)
	for line in range(7):
		var line_y := y + 38.0 + float(line) * 26.0
		draw_line(Vector2(x + 20.0, line_y), Vector2(x + 460.0, line_y), Color(0.34, 0.73, 0.75, 0.20), 1.0, true)
	# A clearly visible red-and-blue masked silhouette appears inside the suspect footage.
	draw_circle(Vector2(x + 238.0, y + 96.0), 25.0, Color(0.73, 0.15, 0.17, 0.9))
	draw_rect(Rect2(x + 207.0, y + 119.0, 62.0, 75.0), Color(0.64, 0.10, 0.14, 0.9), true)
	draw_line(Vector2(x + 217.0, y + 135.0), Vector2(x + 190.0, y + 205.0), Color(0.16, 0.31, 0.68), 15.0, true)
	draw_line(Vector2(x + 257.0, y + 135.0), Vector2(x + 284.0, y + 205.0), Color(0.16, 0.31, 0.68), 15.0, true)
	draw_line(Vector2(x + 238.0, y + 120.0), Vector2(x + 238.0, y + 194.0), Color(0.91, 0.91, 0.95), 2.0, true)
	draw_string(ThemeDB.fallback_font, Vector2(x + 22.0, y + 30.0), "REC  •  00:04:17", HORIZONTAL_ALIGNMENT_LEFT, 250.0, 13, Color(1.0, 0.31, 0.27))
	draw_string(ThemeDB.fallback_font, Vector2(x + 22.0, y + 258.0), caption, HORIZONTAL_ALIGNMENT_LEFT, 430.0, 15, Color(0.78, 0.91, 0.94))


func _draw_projectors_and_drones() -> void:
	for index in range(3):
		var x := 690.0 + float(index) * 360.0
		draw_rect(Rect2(x - 34.0, 430.0, 68.0, 52.0), STEEL, true)
		draw_rect(Rect2(x - 34.0, 430.0, 68.0, 52.0), INK, false, 3.0)
		draw_circle(Vector2(x, 455.0), 12.0, CYAN if index != 1 else AMBER)
		draw_polygon(PackedVector2Array([
			Vector2(x - 12.0, 440.0), Vector2(x + 12.0, 440.0),
			Vector2(x + 115.0, 170.0), Vector2(x - 115.0, 170.0)
		]), PackedColorArray([Color(0.22, 0.74, 0.96, 0.055)]))
		var drone_y := 270.0 + sin(_clock * 2.4 + float(index)) * 18.0
		_draw_service_drone(x + 95.0, drone_y, float(index))
	draw_string(ThemeDB.fallback_font, Vector2(630.0, 205.0), "ПРОЕКТОРЫ И ДРОНЫ", HORIZONTAL_ALIGNMENT_LEFT, 550.0, 21, Color(0.65, 0.84, 0.97))


func _draw_service_drone(x: float, y: float, phase: float) -> void:
	# Four-rotor service drone with an actual camera gimbal, drawn in the same ink language as the hero.
	var rotors := [
		Vector2(x - 28.0, y - 23.0), Vector2(x + 28.0, y - 23.0),
		Vector2(x - 28.0, y + 23.0), Vector2(x + 28.0, y + 23.0)
	]
	for rotor_index in range(rotors.size()):
		var rotor: Vector2 = rotors[rotor_index]
		draw_line(Vector2(x, y), rotor, INK, 6.0, true)
		draw_line(Vector2(x, y), rotor, STEEL_LIGHT, 2.4, true)
		draw_arc(rotor, 9.5 + sin(_clock * 12.0 + phase + float(rotor_index)) * 1.2, _clock * 7.0, _clock * 7.0 + 4.8, 24, CYAN, 1.8, true)
		draw_circle(rotor, 3.2, AMBER if rotor_index == 1 else CYAN)
	draw_rect(Rect2(x - 19.0, y - 13.0, 38.0, 26.0), Color(0.12, 0.17, 0.24), true)
	draw_rect(Rect2(x - 19.0, y - 13.0, 38.0, 26.0), INK, false, 2.5)
	draw_circle(Vector2(x, y), 7.0, Color(0.045, 0.085, 0.13))
	draw_circle(Vector2(x, y), 4.0, CYAN)
	draw_line(Vector2(x, y + 13.0), Vector2(x, y + 27.0), INK, 4.0, true)
	draw_circle(Vector2(x, y + 31.0), 5.0, Color(0.08, 0.12, 0.18))
	draw_circle(Vector2(x, y + 31.0), 3.0, AMBER)


func _draw_fake_fire(x: float, y: float) -> void:
	var wave := sin(_clock * 6.0) * 12.0
	for index in range(5):
		var offset := float(index) * 46.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(x + offset, y), Vector2(x + offset - 14.0, y - 76.0 - wave),
			Vector2(x + offset + 16.0, y - 152.0 + wave),
			Vector2(x + offset + 34.0, y - 74.0), Vector2(x + offset + 54.0, y)
		]), Color(0.82, 0.25, 0.12, 0.34))
		draw_line(Vector2(x + offset + 17.0, y - 10.0), Vector2(x + offset + 18.0, y - 100.0), Color(1.0, 0.67, 0.29, 0.85), 4.0, true)
	draw_arc(Vector2(x + 110.0, y - 80.0), 195.0, PI, TAU, 48, Color(0.86, 0.33, 0.86, 0.55), 3.0, true)


func _draw_winch(x: float, y: float) -> void:
	draw_rect(Rect2(x - 58.0, y - 40.0, 116.0, 78.0), STEEL, true)
	draw_rect(Rect2(x - 58.0, y - 40.0, 116.0, 78.0), INK, false, 4.0)
	draw_circle(Vector2(x, y), 25.0, Color(0.07, 0.12, 0.18))
	draw_circle(Vector2(x, y), 16.0, AMBER)
	draw_line(Vector2(x, y - 40.0), Vector2(x + 20.0, y - 180.0), Color(0.75, 0.77, 0.83), 4.0, true)
	draw_line(Vector2(x + 20.0, y - 180.0), Vector2(x + 70.0, y - 180.0), Color(0.75, 0.77, 0.83), 4.0, true)
