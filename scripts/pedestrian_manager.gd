extends Node2D

const PedestrianScene := preload("res://scenes/pedestrian.tscn")
const MAX_POPULATION := 18
const MANAGER_TICK_INTERVAL := 0.12
const SPAWN_RADIUS := 920.0
const RECYCLE_RADIUS := 1320.0
const BUGLE_AUDIENCE_SLOTS := [760.0, 820.0, 940.0, 1000.0]
const BUGLE_WORLD_POSITION := Vector2(880.0, 261.625)
const BUGLE_AUDIENCE_RADIUS := 760.0
const BLOCKED_SPOTS := [
	Vector2(880.0, 122.0),
	Vector2(1460.0, 94.0),
	Vector2(2700.0, 122.0),
	Vector2(3300.0, 94.0),
	Vector2(4540.0, 122.0),
	Vector2(5140.0, 94.0),
	Vector2(6380.0, 122.0),
	Vector2(6980.0, 94.0),
]

var _main_scene: Node = null
var _player: Node2D = null
var _pedestrians: Array[Pedestrian] = []
var _rng := RandomNumberGenerator.new()
var _spawn_timer := 0.0
var _reaction_timer := 0.0
var _manager_timer := 0.0
var _previous_player_x := 400.0
var _population_enabled := false
var _last_world_right := 2200.0


func _ready() -> void:
	z_index = 0
	_rng.randomize()
	set_process(true)


func setup(main_scene: Node) -> void:
	_main_scene = main_scene


func get_population_count() -> int:
	var count := 0
	for pedestrian in _pedestrians:
		if is_instance_valid(pedestrian):
			count += 1
	return count


func get_population_visible() -> bool:
	return _population_enabled


func get_active_pedestrians() -> Array[Pedestrian]:
	var result: Array[Pedestrian] = []
	for pedestrian in _pedestrians:
		if is_instance_valid(pedestrian):
			result.append(pedestrian)
	return result


func get_max_population() -> int:
	return MAX_POPULATION


func get_billboard_audience_count() -> int:
	var count := 0
	for pedestrian in _pedestrians:
		if is_instance_valid(pedestrian) and pedestrian.is_watching_daily_bugle():
			count += 1
	return count


func _process(delta: float) -> void:
	if not is_instance_valid(_main_scene):
		_set_population_enabled(false)
		return
	_sync_player()
	# Suppression is checked every frame so boss/story transitions stay immediate;
	# expensive population maintenance and neighbour scans are staggered below.
	if not _is_city_context_allowed() or not is_instance_valid(_player):
		_set_population_enabled(false)
		_manager_timer = 0.0
		return
	_set_population_enabled(true)
	_manager_timer += delta
	if _manager_timer < MANAGER_TICK_INTERVAL:
		return
	var tick_delta := _manager_timer
	_manager_timer = 0.0

	var world_right := 7100.0 if _main_scene.get("_open_world_active") == true else 2200.0
	if not is_equal_approx(world_right, _last_world_right):
		_last_world_right = world_right
		_recycle_all_to_near_player(world_right)

	var density := clampi(int(GameProgress.settings.get("crowd_density", 1)), 0, 2)
	var base_counts := [5, 10, 14]
	var open_counts := [7, 12, 16]
	var target_count := int(open_counts[density]) if world_right > 2200.0 else int(base_counts[density])
	if _main_scene != null and _main_scene.get("city_reputation") != null:
		target_count = mini(MAX_POPULATION, target_count + clampi(int(_main_scene.get("city_reputation")) / 35, 0, 2))
	_spawn_timer -= tick_delta
	_maintain_population(target_count, world_right)
	_update_billboard_audience()
	_reaction_timer -= tick_delta
	if _reaction_timer <= 0.0:
		_reaction_timer = 0.22
		_update_neighbourhood_reactions()


func _is_city_context_allowed() -> bool:
	if not is_instance_valid(_main_scene):
		return false
	if not _main_scene.get("_game_started") == true:
		return false
	var current_player := _main_scene.get("player") as Node2D
	if not is_instance_valid(current_player):
		return false
	if current_player.get("is_dead") != null and current_player.get("is_dead") == true:
		return false

	if (
		_main_scene.get("_academy_active") == true
		or _main_scene.get("_debug_story_preview") == true
		or _main_scene.get("_debug_boss_preview") == true
		or _main_scene.get("_boss_active") == true
		or _main_scene.get("_venom_boss_active") == true
		or _main_scene.get("_shocker_boss_active") == true
		or _main_scene.get("_scorpion_boss_active") == true
		or _main_scene.get("_scorpion_hunt_active") == true
		or _main_scene.get("_act_two_segment_active") == true
		or _main_scene.get("_act_three_segment_active") == true
		or _main_scene.get("_act_four_segment_active") == true
		or _main_scene.get("_act_five_segment_active") == true
		or _main_scene.get("_act_six_segment_active") == true
		or _main_scene.get("_act_six_world_scene_active") == true
		or _main_scene.get("_act_seven_story_active") == true
		or _main_scene.get("_act_seven_infiltration_active") == true
		or _main_scene.get("_act_eight_world_active") == true
		or _main_scene.get("_act_nine_world_active") == true
	):
		return false
	var story_node := _main_scene.get("_street_story") as CanvasItem
	if is_instance_valid(story_node) and story_node.visible:
		return false
	return true


func _sync_player() -> void:
	var current_player := _main_scene.get("player") as Node2D
	if current_player == _player:
		return
	_player = current_player
	if is_instance_valid(_player):
		_previous_player_x = _player.global_position.x


func _set_population_enabled(enabled: bool) -> void:
	if _population_enabled == enabled:
		return
	_population_enabled = enabled
	if not enabled:
		for pedestrian in _pedestrians:
			if is_instance_valid(pedestrian):
				pedestrian.stop_watching_daily_bugle()
	for pedestrian in _pedestrians:
		if is_instance_valid(pedestrian):
			pedestrian.set_population_active(enabled)
	if enabled and is_instance_valid(_player):
		_recycle_all_to_near_player(7100.0 if _main_scene.get("_open_world_active") == true else 2200.0)


func _update_billboard_audience() -> void:
	if not is_instance_valid(_player):
		return
	var within_view := absf(_player.global_position.x - BUGLE_WORLD_POSITION.x) <= BUGLE_AUDIENCE_RADIUS
	if not within_view or _player.global_position.y >= 640.0:
		for pedestrian in _pedestrians:
			if is_instance_valid(pedestrian):
				pedestrian.stop_watching_daily_bugle()
		return

	var audience: Array[Pedestrian] = []
	for pedestrian in _pedestrians:
		if is_instance_valid(pedestrian) and pedestrian.is_watching_daily_bugle():
			audience.append(pedestrian)
	while audience.size() > BUGLE_AUDIENCE_SLOTS.size():
		audience.pop_back().stop_watching_daily_bugle()

	for slot_index in range(BUGLE_AUDIENCE_SLOTS.size()):
		var watcher: Pedestrian = audience[slot_index] if slot_index < audience.size() else null
		if not is_instance_valid(watcher):
			var best_distance := 420.0
			for candidate in _pedestrians:
				if not is_instance_valid(candidate) or candidate.is_watching_daily_bugle():
					continue
				var distance := absf(candidate.global_position.x - BUGLE_AUDIENCE_SLOTS[slot_index])
				if distance < best_distance:
					best_distance = distance
					watcher = candidate
		if not is_instance_valid(watcher) and _pedestrians.size() < MAX_POPULATION:
			watcher = PedestrianScene.instantiate() as Pedestrian
			if is_instance_valid(watcher):
				add_child(watcher)
				watcher.configure(_rng.randi(), Vector2(BUGLE_AUDIENCE_SLOTS[slot_index], 574.0), Vector2(960.0, 1320.0))
				_pedestrians.append(watcher)
		if not is_instance_valid(watcher):
			continue
		watcher.global_position = Vector2(BUGLE_AUDIENCE_SLOTS[slot_index], 574.0)
		watcher.z_index = 13
		watcher.watch_daily_bugle(BUGLE_WORLD_POSITION, 18.0)


func _maintain_population(target_count: int, world_right: float) -> void:
	for i in range(_pedestrians.size() - 1, -1, -1):
		if not is_instance_valid(_pedestrians[i]):
			_pedestrians.remove_at(i)

	while _pedestrians.size() > target_count:
		var removable_index := -1
		for candidate_index in range(_pedestrians.size() - 1, -1, -1):
			if is_instance_valid(_pedestrians[candidate_index]) and not _pedestrians[candidate_index].is_watching_daily_bugle():
				removable_index = candidate_index
				break
		if removable_index < 0:
			break
		var extra: Pedestrian = _pedestrians.pop_at(removable_index)
		if is_instance_valid(extra):
			extra.queue_free()

	for pedestrian in _pedestrians:
		if not is_instance_valid(pedestrian):
			continue
		if pedestrian.is_watching_daily_bugle():
			continue
		if absf(pedestrian.global_position.x - _player.global_position.x) > RECYCLE_RADIUS:
			_reposition_pedestrian(pedestrian, world_right)

	if _pedestrians.size() < target_count and _spawn_timer <= 0.0:
		if _spawn_one(world_right):
			_spawn_timer = 0.075
		else:
			_spawn_timer = 0.20


func _spawn_one(world_right: float) -> bool:
	var player_x := _player.global_position.x
	var movement := signf(player_x - _previous_player_x)
	var min_x := 90.0
	var max_x := world_right - 90.0
	for attempt in range(24):
		var spawn_x: float
		if _pedestrians.is_empty():
			spawn_x = clampf(player_x + _rng.randf_range(-SPAWN_RADIUS, SPAWN_RADIUS), min_x, max_x)
		elif movement != 0.0 and attempt < 16:
			spawn_x = clampf(player_x + movement * _rng.randf_range(760.0, 1120.0), min_x, max_x)
		else:
			spawn_x = clampf(player_x + _rng.randf_range(-SPAWN_RADIUS, SPAWN_RADIUS), min_x, max_x)
		spawn_x = _resolve_blocked_x(spawn_x, min_x, max_x)
		var bounds := _patrol_bounds(spawn_x, world_right)
		if bounds.y - bounds.x < 190.0:
			continue
		if not _is_spawn_x_free(spawn_x):
			continue
		var spawn_y := _rng.randf_range(568.0, 580.0)
		var pedestrian: Pedestrian = PedestrianScene.instantiate() as Pedestrian
		if not is_instance_valid(pedestrian):
			return false
		add_child(pedestrian)
		pedestrian.configure(_rng.randi(), Vector2(spawn_x, spawn_y), bounds)
		pedestrian.z_index = 10 + clampi(int(round((spawn_y - 574.0) / 2.0)), -2, 3)
		_pedestrians.append(pedestrian)
		return true
	return false


func _reposition_pedestrian(pedestrian: Pedestrian, world_right: float) -> void:
	var min_x := 90.0
	var max_x := world_right - 90.0
	var spawn_x := clampf(_player.global_position.x + _rng.randf_range(-SPAWN_RADIUS, SPAWN_RADIUS), min_x, max_x)
	spawn_x = _resolve_blocked_x(spawn_x, min_x, max_x)
	var bounds := _patrol_bounds(spawn_x, world_right)
	if bounds.y - bounds.x < 190.0:
		return
	if not _is_spawn_x_free(spawn_x, pedestrian):
		return
	var spawn_y := _rng.randf_range(568.0, 580.0)
	pedestrian.configure(_rng.randi(), Vector2(spawn_x, spawn_y), bounds)
	pedestrian.z_index = 10 + clampi(int(round((spawn_y - 574.0) / 2.0)), -2, 3)


func _resolve_blocked_x(value: float, min_x: float, max_x: float) -> float:
	var result := value
	for spot in BLOCKED_SPOTS:
		var center: float = spot.x
		var radius: float = spot.y
		if absf(result - center) < radius:
			var left_candidate := center - radius - 18.0
			var right_candidate := center + radius + 18.0
			if absf(result - left_candidate) <= absf(result - right_candidate):
				result = clampf(left_candidate, min_x, max_x)
			else:
				result = clampf(right_candidate, min_x, max_x)
	return result


func _patrol_bounds(spawn_x: float, world_right: float) -> Vector2:
	var left := 72.0
	var right := world_right - 72.0
	for spot in BLOCKED_SPOTS:
		var left_edge: float = spot.x + spot.y + 12.0
		var right_edge: float = spot.x - spot.y - 12.0
		if left_edge < spawn_x:
			left = maxf(left, left_edge)
		elif right_edge > spawn_x:
			right = minf(right, right_edge)
			break
	return Vector2(left, right)


func _is_spawn_x_free(spawn_x: float, ignore: Pedestrian = null) -> bool:
	for spot in BLOCKED_SPOTS:
		if absf(spawn_x - spot.x) < spot.y:
			return false
	for pedestrian in _pedestrians:
		if not is_instance_valid(pedestrian) or pedestrian == ignore:
			continue
		if absf(pedestrian.global_position.x - spawn_x) < 66.0:
			return false
	for prop in get_tree().get_nodes_in_group("props"):
		if is_instance_valid(prop) and absf(prop.global_position.x - spawn_x) < 78.0:
			return false
	return true


func _recycle_all_to_near_player(world_right: float) -> void:
	for pedestrian in _pedestrians:
		if is_instance_valid(pedestrian):
			_reposition_pedestrian(pedestrian, world_right)


func _update_neighbourhood_reactions() -> void:
	if not is_instance_valid(_player):
		return
	var hero_airborne := _player.global_position.y < 540.0
	var hero_position := _player.global_position
	var hero_velocity := Vector2.ZERO
	var velocity_value: Variant = _player.get("velocity")
	if velocity_value is Vector2:
		hero_velocity = velocity_value
	var hero_speed := hero_velocity.length()
	var nearby_enemies := get_tree().get_nodes_in_group("enemies")
	for pedestrian in _pedestrians:
		if not is_instance_valid(pedestrian):
			continue
		var nearest_threat: Node2D = null
		var nearest_distance := 340.0
		for enemy in nearby_enemies:
			if not is_instance_valid(enemy) or enemy.is_queued_for_deletion():
				continue
			var enemy_node := enemy as Node2D
			if not is_instance_valid(enemy_node):
				continue
			if enemy_node.get("is_dead") != null and enemy_node.get("is_dead") == true:
				continue
			var distance: float = pedestrian.global_position.distance_to(enemy_node.global_position)
			if distance < nearest_distance:
				nearest_distance = distance
				nearest_threat = enemy_node
		if is_instance_valid(nearest_threat):
			pedestrian.react_to_danger(nearest_threat)
		else:
			pedestrian.clear_danger(hero_position)
			var horizontal_distance := absf(hero_position.x - pedestrian.global_position.x)
			if hero_airborne and horizontal_distance <= 520.0 and hero_speed >= 700.0:
				if pedestrian.react_to_hero_stunt(hero_position, hero_speed):
					continue
			if hero_airborne and horizontal_distance <= 410.0:
				pedestrian.react_to_hero(hero_position, true)
			elif not hero_airborne and horizontal_distance <= 155.0:
				pedestrian.react_to_hero(hero_position, false)
	_previous_player_x = hero_position.x
