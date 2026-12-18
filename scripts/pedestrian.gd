extends Node2D
class_name Pedestrian

enum Behaviour {
	WALK,
	IDLE,
	PHONE,
	TALK,
	LOOK_UP,
	WAVE,
	PHOTO,
	WATCH_BUGLE,
	PANIC,
	HIDE,
	THANKS
}

const INK := Color(0.008, 0.012, 0.024)
const SKIN_PALETTE := [
	Color(0.93, 0.73, 0.59),
	Color(0.79, 0.53, 0.40),
	Color(0.65, 0.40, 0.30),
	Color(0.48, 0.29, 0.23),
	Color(0.35, 0.22, 0.19),
	Color(0.86, 0.63, 0.49),
]
const ADULT_HAIR_PALETTE := [
	Color(0.075, 0.050, 0.043), # deep brunette
	Color(0.16, 0.095, 0.070), # dark brown
	Color(0.29, 0.15, 0.090), # chestnut
	Color(0.42, 0.23, 0.13), # warm brown
	Color(0.48, 0.20, 0.12), # auburn
	Color(0.69, 0.55, 0.32), # honey blonde
]
const ELDER_HAIR_PALETTE := [
	Color(0.62, 0.64, 0.67),
	Color(0.76, 0.77, 0.75),
	Color(0.88, 0.85, 0.77),
	Color(0.43, 0.45, 0.49),
]
const TOP_PALETTE := [
	Color(0.11, 0.25, 0.39),
	Color(0.66, 0.17, 0.20),
	Color(0.10, 0.39, 0.38),
	Color(0.82, 0.48, 0.16),
	Color(0.32, 0.22, 0.42),
	Color(0.72, 0.69, 0.58),
	Color(0.16, 0.32, 0.60),
	Color(0.43, 0.48, 0.24),
	Color(0.68, 0.31, 0.39),
	Color(0.18, 0.19, 0.23),
	Color(0.82, 0.77, 0.66),
	Color(0.25, 0.43, 0.62),
]
const PANTS_PALETTE := [
	Color(0.10, 0.13, 0.20),
	Color(0.16, 0.22, 0.30),
	Color(0.31, 0.24, 0.19),
	Color(0.29, 0.34, 0.30),
	Color(0.45, 0.39, 0.31),
	Color(0.12, 0.20, 0.34),
	Color(0.36, 0.19, 0.22),
]
const ACCENT_PALETTE := [
	Color(0.87, 0.72, 0.43),
	Color(0.19, 0.49, 0.66),
	Color(0.72, 0.27, 0.20),
	Color(0.78, 0.78, 0.72),
	Color(0.31, 0.47, 0.35),
]

var behaviour: Behaviour = Behaviour.WALK
var appearance_gender: String = "male"
var appearance_age: String = "adult"
var hair_style: String = "short"
var hair_color: Color = Color(0.16, 0.095, 0.070)
var outfit_color: Color = Color(0.11, 0.25, 0.39)
var appearance_seed: int = 0

var _rng := RandomNumberGenerator.new()
var _skin_color: Color = Color(0.79, 0.53, 0.40)
var _skin_shadow: Color = Color(0.56, 0.33, 0.27)
var _pants_color: Color = Color(0.10, 0.13, 0.20)
var _accent_color: Color = Color(0.87, 0.72, 0.43)
var _shoe_color: Color = Color(0.08, 0.09, 0.12)
var _shirt_color: Color = Color(0.88, 0.84, 0.72)
var _hair_shadow: Color = Color(0.06, 0.04, 0.035)
var _patrol_left: float = 100.0
var _patrol_right: float = 2100.0
var _direction: float = 1.0
var _walk_speed: float = 48.0
var _clock: float = 0.0
var _phase: float = 0.0
var _redraw_timer := 0.0
var _state_timer: float = 1.4
var _reaction_cooldown: float = 0.0
var _threat_active: bool = false
var _hair_palette_index: int = 0
var _outfit_index: int = 0
var _skin_index: int = 0
var _accessory: int = 0
var _glasses: bool = false
var _has_scarf: bool = false
var _has_tie: bool = false
var _has_bag: bool = false
var _has_phone: bool = false
var _dress_style: bool = false
var _body_scale: float = 1.0
var _bugle_watch_target := Vector2.ZERO


func _ready() -> void:
	z_index = 12
	add_to_group("pedestrians")
	queue_redraw()


func configure(seed_value: int, spawn_position: Vector2, patrol_bounds: Vector2) -> void:
	_rng.seed = maxi(1, seed_value)
	appearance_seed = seed_value
	appearance_gender = "female" if _rng.randi_range(0, 1) == 0 else "male"
	appearance_age = "elder" if _rng.randf() < 0.17 else "adult"
	_skin_index = _rng.randi_range(0, SKIN_PALETTE.size() - 1)
	_skin_color = SKIN_PALETTE[_skin_index]
	_skin_shadow = _skin_color.darkened(0.25)

	if appearance_age == "elder":
		_hair_palette_index = _rng.randi_range(0, ELDER_HAIR_PALETTE.size() - 1)
		hair_color = ELDER_HAIR_PALETTE[_hair_palette_index]
	else:
		_hair_palette_index = _rng.randi_range(0, ADULT_HAIR_PALETTE.size() - 1)
		hair_color = ADULT_HAIR_PALETTE[_hair_palette_index]
	_hair_shadow = hair_color.darkened(0.30)

	var top_index := _rng.randi_range(0, TOP_PALETTE.size() - 1)
	_outfit_index = top_index
	outfit_color = TOP_PALETTE[top_index]
	_pants_color = PANTS_PALETTE[_rng.randi_range(0, PANTS_PALETTE.size() - 1)]
	_accent_color = ACCENT_PALETTE[_rng.randi_range(0, ACCENT_PALETTE.size() - 1)]
	_shirt_color = Color(0.91, 0.87, 0.77) if _rng.randf() < 0.72 else TOP_PALETTE[_rng.randi_range(0, TOP_PALETTE.size() - 1)].lightened(0.25)
	_shoe_color = Color(0.07, 0.08, 0.10) if _rng.randf() < 0.75 else Color(0.38, 0.23, 0.16)
	_dress_style = appearance_gender == "female" and _rng.randf() < 0.22
	_has_tie = appearance_gender == "male" and _rng.randf() < 0.16
	_has_scarf = _rng.randf() < (0.25 if appearance_age == "elder" else 0.12)
	_glasses = _rng.randf() < (0.32 if appearance_age == "elder" else 0.12)
	_accessory = _rng.randi_range(0, 5)
	_has_bag = _accessory == 2 or _accessory == 3
	_has_phone = _accessory == 4 or _rng.randf() < 0.18

	if appearance_gender == "female":
		var female_styles := ["bob", "long", "bun", "wavy", "crop"]
		hair_style = female_styles[_rng.randi_range(0, female_styles.size() - 1)]
	else:
		var male_styles := ["short", "textured", "side_part", "buzz", "bald"]
		hair_style = male_styles[_rng.randi_range(0, male_styles.size() - 1)]
	if appearance_age == "elder" and appearance_gender == "female" and _rng.randf() < 0.45:
		hair_style = "bun"
	if appearance_age == "elder" and appearance_gender == "male" and _rng.randf() < 0.35:
		hair_style = "side_part"

	_body_scale = _rng.randf_range(0.94, 1.045)
	if appearance_age == "elder":
		_body_scale *= 0.94
	_walk_speed = _rng.randf_range(36.0, 61.0) * (0.82 if appearance_age == "elder" else 1.0)
	_patrol_left = minf(patrol_bounds.x, patrol_bounds.y)
	_patrol_right = maxf(patrol_bounds.x, patrol_bounds.y)
	global_position = spawn_position
	_direction = -1.0 if _rng.randi_range(0, 1) == 0 else 1.0
	_clock = _rng.randf_range(0.0, TAU)
	_phase = _rng.randf_range(0.0, TAU)
	_state_timer = _rng.randf_range(0.7, 2.4)
	_reaction_cooldown = _rng.randf_range(0.5, 2.2)
	_threat_active = false
	_redraw_timer = 0.0
	behaviour = Behaviour.WALK if _rng.randf() < 0.68 else _random_idle_behaviour()
	visible = true
	set_process(true)
	modulate = Color.WHITE
	queue_redraw()

func configure_named_character(identity: String) -> void:
	if identity != "lina_ortiz":
		return
	appearance_gender = "female"
	appearance_age = "adult"
	hair_style = "wavy"
	hair_color = Color(0.19, 0.105, 0.072)
	_hair_shadow = hair_color.darkened(0.30)
	_skin_color = Color(0.79, 0.54, 0.43)
	_skin_shadow = _skin_color.darkened(0.25)
	outfit_color = Color(0.12, 0.27, 0.39)
	_pants_color = Color(0.13, 0.17, 0.23)
	_accent_color = Color(0.76, 0.43, 0.22)
	_shirt_color = Color(0.91, 0.86, 0.76)
	_shoe_color = Color(0.075, 0.085, 0.11)
	_dress_style = false
	_has_tie = false
	_has_scarf = false
	_glasses = true
	_has_bag = true
	_has_phone = false
	_accessory = 3
	_body_scale = 1.0
	_direction = 1.0
	behaviour = Behaviour.IDLE
	_state_timer = 100000.0
	_reaction_cooldown = 0.0
	_threat_active = false
	_redraw_timer = 0.0
	queue_redraw()


func set_patrol_bounds(bounds: Vector2) -> void:
	_patrol_left = minf(bounds.x, bounds.y)
	_patrol_right = maxf(bounds.x, bounds.y)
	global_position.x = clampf(global_position.x, _patrol_left, _patrol_right)


func set_population_active(enabled: bool) -> void:
	visible = enabled
	set_process(enabled)
	if not enabled:
		_threat_active = false


func react_to_danger(source: Node2D) -> void:
	if not is_instance_valid(source):
		return
	if not _threat_active:
		_threat_active = true
		var away := global_position.x - source.global_position.x
		if absf(away) < 3.0:
			away = -_direction
		_direction = signf(away)
		behaviour = Behaviour.PANIC
		_state_timer = _rng.randf_range(2.5, 4.2)
		_reaction_cooldown = 2.0
		queue_redraw()


func clear_danger(hero_position: Vector2) -> void:
	if not _threat_active:
		return
	_threat_active = false
	if behaviour == Behaviour.PANIC or behaviour == Behaviour.HIDE:
		if global_position.distance_to(hero_position) <= 390.0:
			behaviour = Behaviour.THANKS
			_state_timer = _rng.randf_range(1.25, 2.1)
		else:
			behaviour = Behaviour.WALK
			_state_timer = _rng.randf_range(0.35, 1.0)
		queue_redraw()


func react_to_hero(hero_position: Vector2, airborne: bool) -> void:
	if _threat_active or _reaction_cooldown > 0.0:
		return
	if behaviour in [Behaviour.PANIC, Behaviour.HIDE, Behaviour.THANKS, Behaviour.WAVE, Behaviour.LOOK_UP, Behaviour.WATCH_BUGLE]:
		return
	var dx := hero_position.x - global_position.x
	var dy := hero_position.y - global_position.y
	if airborne:
		if absf(dx) > 410.0 or dy > -12.0:
			return
		behaviour = Behaviour.LOOK_UP
		_state_timer = _rng.randf_range(1.0, 1.8)
		_reaction_cooldown = _rng.randf_range(4.0, 6.5)
	else:
		if absf(dx) > 155.0 or absf(dy) > 90.0:
			return
		behaviour = Behaviour.WAVE if _rng.randf() < 0.72 else Behaviour.PHONE
		_state_timer = _rng.randf_range(1.0, 1.8)
		_reaction_cooldown = _rng.randf_range(4.5, 7.0)
	facing_toward(hero_position.x)
	queue_redraw()


func react_to_hero_stunt(hero_position: Vector2, speed: float) -> bool:
	if _threat_active or _reaction_cooldown > 0.0:
		return false
	if speed < 700.0 or absf(hero_position.x - global_position.x) > 500.0 or hero_position.y > 552.0:
		return false
	if behaviour in [Behaviour.PANIC, Behaviour.HIDE, Behaviour.THANKS, Behaviour.WAVE, Behaviour.PHOTO, Behaviour.WATCH_BUGLE]:
		return false
	behaviour = Behaviour.PHOTO
	_state_timer = _rng.randf_range(1.65, 2.6)
	_reaction_cooldown = _rng.randf_range(8.0, 11.0)
	facing_toward(hero_position.x)
	queue_redraw()
	return true


func facing_toward(world_x: float) -> void:
	if absf(world_x - global_position.x) > 2.0:
		_direction = signf(world_x - global_position.x)


func watch_daily_bugle(target: Vector2, duration: float = 18.0) -> void:
	_bugle_watch_target = target
	facing_toward(target.x)
	if behaviour != Behaviour.WATCH_BUGLE:
		behaviour = Behaviour.WATCH_BUGLE
		_state_timer = maxf(2.0, duration)
		_reaction_cooldown = maxf(_reaction_cooldown, 1.0)
		queue_redraw()
	else:
		_state_timer = maxf(_state_timer, duration)


func stop_watching_daily_bugle() -> void:
	if behaviour != Behaviour.WATCH_BUGLE:
		return
	behaviour = Behaviour.WALK
	_state_timer = 0.65
	queue_redraw()


func is_watching_daily_bugle() -> bool:
	return behaviour == Behaviour.WATCH_BUGLE


func get_appearance_signature() -> String:
	return "%s:%s:%s:%d:%d:%d" % [
		appearance_gender,
		appearance_age,
		hair_style,
		_hair_palette_index,
		_outfit_index,
		_skin_index
	]


func get_appearance_data() -> Dictionary:
	return {
		"gender": appearance_gender,
		"age": appearance_age,
		"hair_style": hair_style,
		"hair_color": hair_color,
		"outfit_color": outfit_color,
		"skin_color": _skin_color,
	}


func get_behaviour_name() -> String:
	match behaviour:
		Behaviour.PANIC:
			return "PANIC"
		Behaviour.HIDE:
			return "HIDE"
		Behaviour.THANKS:
			return "THANKS"
		Behaviour.WAVE:
			return "WAVE"
		Behaviour.LOOK_UP:
			return "LOOK_UP"
		Behaviour.PHOTO:
			return "PHOTO"
		Behaviour.WATCH_BUGLE:
			return "WATCH_BUGLE"
		Behaviour.PHONE:
			return "PHONE"
		Behaviour.TALK:
			return "TALK"
		Behaviour.IDLE:
			return "IDLE"
		_:
			return "WALK"


func _random_idle_behaviour() -> Behaviour:
	var options := [Behaviour.IDLE, Behaviour.PHONE, Behaviour.TALK]
	return options[_rng.randi_range(0, options.size() - 1)]


func _process(delta: float) -> void:
	_clock += delta
	_reaction_cooldown = maxf(0.0, _reaction_cooldown - delta)
	_state_timer -= delta
	var walking := behaviour == Behaviour.WALK or behaviour == Behaviour.PANIC

	match behaviour:
		Behaviour.WALK:
			_move_along_sidewalk(_walk_speed, delta)
			if _state_timer <= 0.0:
				behaviour = _random_idle_behaviour() if _rng.randf() < 0.50 else Behaviour.WALK
				_state_timer = _rng.randf_range(1.0, 3.1)
		Behaviour.WATCH_BUGLE:
			facing_toward(_bugle_watch_target.x)
			if _state_timer <= 0.0:
				behaviour = Behaviour.WALK
				_state_timer = _rng.randf_range(1.0, 2.0)
		Behaviour.IDLE, Behaviour.PHONE, Behaviour.PHOTO, Behaviour.TALK, Behaviour.LOOK_UP, Behaviour.WAVE, Behaviour.THANKS:
			if behaviour == Behaviour.LOOK_UP or behaviour == Behaviour.WAVE or behaviour == Behaviour.THANKS:
				# Small posture changes keep reactions alive without turning them into looping emotes.
				pass
			if _state_timer <= 0.0:
				behaviour = Behaviour.WALK
				if _rng.randf() < 0.26:
					_direction *= -1.0
				_state_timer = _rng.randf_range(2.0, 5.0)
		Behaviour.PANIC:
			_move_along_sidewalk(_walk_speed * 1.75, delta)
			if _state_timer <= 0.0:
				behaviour = Behaviour.HIDE if _threat_active else Behaviour.WALK
				_state_timer = 1.2 if _threat_active else 0.5
		Behaviour.HIDE:
			if not _threat_active:
				behaviour = Behaviour.WALK
				_state_timer = 0.35
	_redraw_timer -= delta
	if _redraw_timer <= 0.0:
		_redraw_timer = 1.0 / 30.0
		queue_redraw()


func _move_along_sidewalk(speed: float, delta: float) -> void:
	if _direction == 0.0:
		_direction = 1.0
	var next_x := global_position.x + _direction * speed * delta
	if next_x < _patrol_left:
		next_x = _patrol_left
		_direction = 1.0
		if behaviour == Behaviour.PANIC:
			behaviour = Behaviour.HIDE
	elif next_x > _patrol_right:
		next_x = _patrol_right
		_direction = -1.0
		if behaviour == Behaviour.PANIC:
			behaviour = Behaviour.HIDE
	global_position.x = next_x


func _draw() -> void:
	var walking := behaviour == Behaviour.WALK or behaviour == Behaviour.PANIC
	var phase := _clock * (10.0 if behaviour == Behaviour.PANIC else 8.6) + _phase
	var stride := sin(phase) * (8.5 if walking else 0.9)
	var bob := -absf(sin(phase)) * (2.1 if walking else 0.5)
	var lean := -0.10 * _direction if behaviour == Behaviour.PANIC else (0.025 * sin(_clock * 2.1 + _phase))
	if behaviour == Behaviour.HIDE:
		bob += 4.5
	var crouch := 7.0 if behaviour == Behaviour.HIDE else 0.0
	var shoulder_half := 13.5 if appearance_gender == "male" else 12.2
	var hip_half := 10.0 if appearance_gender == "male" else 12.0
	var head := Vector2(0.0, -99.0 + crouch * 0.25)

	# Mirror the entire inked character so face, hair part, arms, bag and shoes
	# all point in the actual walking direction.
	draw_set_transform(Vector2(0.0, bob), lean, Vector2(_body_scale * _direction, _body_scale))
	_draw_back_accessory()
	_draw_legs(stride, crouch, hip_half)
	_draw_back_arm(shoulder_half, stride)
	_draw_hair_back(head)
	_draw_torso(shoulder_half, hip_half, crouch)
	_draw_head(head)
	_draw_front_arm(shoulder_half, stride)
	_draw_hair_front(head)
	_draw_accessory_in_hand()
	_draw_reaction_icon()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_back_accessory() -> void:
	if _has_bag and _accessory == 3:
		draw_polygon(PackedVector2Array([
			Vector2(-21.0, -89.0), Vector2(-7.0, -91.0), Vector2(-5.0, -47.0),
			Vector2(-19.0, -45.0), Vector2(-24.0, -68.0)
		]), PackedColorArray([Color(0.10, 0.13, 0.19)]))
		draw_polyline(PackedVector2Array([
			Vector2(-21.0, -89.0), Vector2(-7.0, -91.0), Vector2(-5.0, -47.0),
			Vector2(-19.0, -45.0), Vector2(-24.0, -68.0), Vector2(-21.0, -89.0)
		]), INK, 2.4)
		draw_line(Vector2(-19.0, -76.0), Vector2(-8.0, -76.0), Color(0.42, 0.51, 0.61), 1.5)
	elif _has_bag and _accessory == 2:
		draw_line(Vector2(-17.0, -73.0), Vector2(-27.0, -42.0), INK, 3.5)
		draw_line(Vector2(-17.0, -73.0), Vector2(-27.0, -42.0), _accent_color, 2.0)
		draw_polygon(PackedVector2Array([
			Vector2(-34.0, -46.0), Vector2(-18.0, -46.0), Vector2(-15.0, -25.0),
			Vector2(-32.0, -25.0)
		]), PackedColorArray([_accent_color]))
		draw_polyline(PackedVector2Array([
			Vector2(-34.0, -46.0), Vector2(-18.0, -46.0), Vector2(-15.0, -25.0),
			Vector2(-32.0, -25.0), Vector2(-34.0, -46.0)
		]), INK, 2.0)


func _draw_legs(stride: float, crouch: float, hip_half: float) -> void:
	var hip := Vector2(0.0, -40.0 + crouch)
	var back_knee := Vector2(-7.0 - stride * 0.48, -21.0 + crouch * 0.45)
	var back_foot := Vector2(-11.0 - stride * 0.85, -1.0 + crouch * 0.2)
	var front_knee := Vector2(7.0 + stride * 0.48, -20.0 + crouch * 0.45)
	var front_foot := Vector2(11.0 + stride * 0.85, -1.0 + crouch * 0.2)
	_draw_limb(hip + Vector2(-hip_half * 0.48, 0.0), back_knee, _pants_color.darkened(0.13), 9.0)
	_draw_limb(back_knee, back_foot, _pants_color, 7.3)
	_draw_shoe(back_foot, -1.0)
	_draw_limb(hip + Vector2(hip_half * 0.48, 0.0), front_knee, _pants_color, 9.2)
	_draw_limb(front_knee, front_foot, _pants_color.lightened(0.07), 7.4)
	_draw_shoe(front_foot, 1.0)


func _draw_torso(shoulder_half: float, hip_half: float, crouch: float) -> void:
	var shoulder_y := -84.0 + crouch * 0.35
	var waist_y := -42.0 + crouch
	var body_points := PackedVector2Array([
		Vector2(-shoulder_half, shoulder_y),
		Vector2(shoulder_half, shoulder_y),
		Vector2(shoulder_half + 4.0, -69.0 + crouch * 0.4),
		Vector2(hip_half + 1.5, waist_y),
		Vector2(-hip_half - 1.5, waist_y),
		Vector2(-shoulder_half - 4.0, -69.0 + crouch * 0.4),
	])
	if _dress_style:
		body_points = PackedVector2Array([
			Vector2(-shoulder_half, shoulder_y),
			Vector2(shoulder_half, shoulder_y),
			Vector2(shoulder_half + 3.0, -66.0 + crouch * 0.35),
			Vector2(18.0, -40.0 + crouch),
			Vector2(-18.0, -40.0 + crouch),
			Vector2(-shoulder_half - 3.0, -66.0 + crouch * 0.35),
		])
	draw_colored_polygon(body_points, outfit_color)
	var closed_body := body_points.duplicate()
	closed_body.append(body_points[0])
	draw_polyline(closed_body, INK, 2.8)
	# A simple four-corner shadow plane avoids a nearly pinched five-point
	# polygon at the waist while preserving the same cel-shaded light direction.
	var shadow_points := PackedVector2Array([
		Vector2(-shoulder_half + 1.5, shoulder_y + 3.0),
		Vector2(-shoulder_half + 7.0, shoulder_y + 4.0),
		Vector2(-hip_half - 6.0, waist_y - 1.0),
		Vector2(-shoulder_half - 3.0, -69.0 + crouch * 0.4),
	])
	draw_colored_polygon(shadow_points, outfit_color.darkened(0.23))

	# Shirt inset, collar and seams make every outfit read as clothing rather than a flat block.
	var shirt := PackedVector2Array([
		Vector2(-5.0, -82.0 + crouch * 0.25),
		Vector2(5.0, -82.0 + crouch * 0.25),
		Vector2(4.0, -48.0 + crouch),
		Vector2(-4.0, -48.0 + crouch),
	])
	draw_colored_polygon(shirt, _shirt_color)
	draw_polyline(PackedVector2Array([
		Vector2(-5.0, -82.0), Vector2(0.0, -75.0), Vector2(5.0, -82.0)
	]), INK, 1.8)
	draw_line(Vector2(-shoulder_half + 2.0, -72.0), Vector2(-hip_half - 1.0, -47.0), outfit_color.lightened(0.20), 1.6)
	draw_line(Vector2(shoulder_half - 2.0, -72.0), Vector2(hip_half + 1.0, -47.0), outfit_color.darkened(0.30), 1.4)
	if _has_tie:
		draw_colored_polygon(PackedVector2Array([
			Vector2(-2.2, -78.0), Vector2(2.2, -78.0), Vector2(3.0, -55.0),
			Vector2(0.0, -49.0), Vector2(-3.0, -55.0)
		]), _accent_color)
		draw_polyline(PackedVector2Array([
			Vector2(-2.2, -78.0), Vector2(2.2, -78.0), Vector2(3.0, -55.0),
			Vector2(0.0, -49.0), Vector2(-3.0, -55.0), Vector2(-2.2, -78.0)
		]), INK, 1.1)
	if _has_scarf:
		draw_rect(Rect2(-13.0, -85.0, 26.0, 7.0), _accent_color, true)
		draw_rect(Rect2(-13.0, -85.0, 26.0, 7.0), INK, false, 1.6)
		draw_colored_polygon(PackedVector2Array([
			Vector2(7.0, -80.0), Vector2(13.0, -80.0), Vector2(17.0, -58.0),
			Vector2(10.0, -55.0)
		]), _accent_color)
	if appearance_age == "elder":
		draw_line(Vector2(-8.0, -53.0), Vector2(8.0, -53.0), outfit_color.lightened(0.25), 1.5)


func _draw_back_arm(shoulder_half: float, stride: float) -> void:
	var shoulder := Vector2(-shoulder_half + 1.0, -78.0)
	var elbow := shoulder + Vector2(-7.0 - stride * 0.20, 17.0)
	var hand := elbow + Vector2(-2.0 + stride * 0.18, 15.0)
	_draw_limb(shoulder, elbow, outfit_color.darkened(0.18), 7.3)
	_draw_limb(elbow, hand, outfit_color.darkened(0.06), 5.8)
	_draw_hand(hand)


func _draw_front_arm(shoulder_half: float, stride: float) -> void:
	var shoulder := Vector2(shoulder_half - 1.0, -78.0)
	var elbow := shoulder + Vector2(7.0 + stride * 0.20, 16.0)
	var hand := elbow + Vector2(2.0 + stride * 0.20, 15.0)
	if behaviour == Behaviour.WAVE or behaviour == Behaviour.THANKS:
		elbow = shoulder + Vector2(10.0, -8.0)
		hand = elbow + Vector2(10.0, -16.0 + sin(_clock * 8.0) * 2.0)
	elif behaviour == Behaviour.PHONE:
		elbow = shoulder + Vector2(8.0, -16.0)
		hand = elbow + Vector2(6.0, -10.0)
	elif behaviour == Behaviour.PHOTO:
		elbow = shoulder + Vector2(10.0, -22.0)
		hand = elbow + Vector2(14.0, -18.0 + sin(_clock * 6.0) * 1.2)
	elif behaviour == Behaviour.LOOK_UP:
		elbow = shoulder + Vector2(2.0, -13.0)
		hand = elbow + Vector2(0.0, -7.0)
	_draw_limb(shoulder, elbow, outfit_color.lightened(0.06), 7.3)
	_draw_limb(elbow, hand, outfit_color, 5.8)
	_draw_hand(hand)


func _draw_head(head: Vector2) -> void:
	# Neck sits inside the collar and tucks underneath the jaw.
	draw_rect(Rect2(-4.0, -89.0, 8.0, 11.0), _skin_shadow, true)
	draw_line(Vector2(-4.0, -90.0), Vector2(4.0, -90.0), INK, 1.2)
	_draw_oval(head, 11.6, 14.2, _skin_color, INK, 2.3)
	# Local +X is the face-forward side; the whole drawing is mirrored by _draw().
	var eye_direction := 1.0
	var eye_y := head.y - 1.8
	draw_line(Vector2(-5.4, eye_y), Vector2(-2.0, eye_y - 0.6), INK, 1.45)
	draw_line(Vector2(2.0, eye_y - 0.6), Vector2(5.6, eye_y), INK, 1.45)
	draw_line(Vector2(eye_direction * 5.0, head.y + 1.0), Vector2(eye_direction * 7.0, head.y + 2.0), _skin_shadow.darkened(0.2), 1.2)
	draw_line(Vector2(-2.0, head.y + 7.0), Vector2(2.8, head.y + 7.0), Color(0.34, 0.13, 0.12), 1.3)
	if appearance_age == "elder":
		draw_line(Vector2(-6.0, head.y + 4.0), Vector2(-2.0, head.y + 4.8), _skin_shadow, 0.9)
		draw_line(Vector2(3.0, head.y + 4.8), Vector2(7.0, head.y + 4.0), _skin_shadow, 0.9)
		draw_line(Vector2(-3.0, head.y + 10.0), Vector2(3.5, head.y + 10.0), _skin_shadow, 0.85)
	if _glasses:
		for side in [-1.0, 1.0]:
			draw_arc(head + Vector2(side * 4.0, -1.0), 4.4, 0.0, TAU, 18, INK, 1.2)
		draw_line(head + Vector2(-0.2, -1.0), head + Vector2(0.2, -1.0), INK, 1.2)


func _draw_hair_back(head: Vector2) -> void:
	if hair_style == "long":
		var long_hair := PackedVector2Array([
			head + Vector2(-10.0, -3.0), head + Vector2(-13.0, -14.0),
			head + Vector2(-8.0, -18.0), head + Vector2(9.0, -17.0),
			head + Vector2(13.0, -7.0), head + Vector2(13.0, 17.0),
			head + Vector2(6.0, 21.0), head + Vector2(5.0, 1.0),
			head + Vector2(-8.0, 3.0), head + Vector2(-7.0, 20.0),
			head + Vector2(-15.0, 18.0),
		])
		draw_colored_polygon(long_hair, hair_color)
		var outline := long_hair.duplicate()
		outline.append(long_hair[0])
		draw_polyline(outline, INK, 2.2)
	elif hair_style == "bob" or hair_style == "wavy":
		var side_hair := PackedVector2Array([
			head + Vector2(-10.0, -2.0), head + Vector2(-13.0, -12.0),
			head + Vector2(-7.0, -18.0), head + Vector2(10.0, -14.0),
			head + Vector2(13.0, -4.0), head + Vector2(14.0, 11.0),
			head + Vector2(8.0, 17.0), head + Vector2(5.0, 0.0),
			head + Vector2(-8.0, 0.0), head + Vector2(-10.0, 15.0),
		])
		draw_colored_polygon(side_hair, hair_color.darkened(0.08))
		var outline := side_hair.duplicate()
		outline.append(side_hair[0])
		draw_polyline(outline, INK, 2.0)
	elif hair_style == "bun":
		draw_circle(head + Vector2(-9.0, -9.0), 7.0, INK)
		draw_circle(head + Vector2(-9.0, -9.0), 5.4, hair_color)
		draw_line(head + Vector2(-12.0, -12.0), head + Vector2(-7.0, -14.0), hair_color.lightened(0.25), 1.1)


func _draw_hair_front(head: Vector2) -> void:
	if hair_style == "bald":
		if appearance_age == "elder":
			draw_line(head + Vector2(-8.0, -10.0), head + Vector2(-4.0, -13.0), hair_color, 1.8)
			draw_line(head + Vector2(4.0, -13.0), head + Vector2(8.0, -10.0), hair_color, 1.8)
		return
	var points := PackedVector2Array()
	match hair_style:
		"short", "buzz", "crop":
			points = PackedVector2Array([
				head + Vector2(-12.0, -1.0), head + Vector2(-12.0, -11.0),
				head + Vector2(-7.0, -17.0), head + Vector2(-1.0, -14.0),
				head + Vector2(4.0, -18.0), head + Vector2(10.0, -12.0),
				head + Vector2(12.0, -3.0), head + Vector2(6.0, -7.0),
				head + Vector2(-1.0, -6.0), head + Vector2(-7.0, -4.0),
			])
		"textured":
			points = PackedVector2Array([
				head + Vector2(-12.0, -1.0), head + Vector2(-13.0, -10.0),
				head + Vector2(-8.0, -16.0), head + Vector2(-5.0, -21.0),
				head + Vector2(0.0, -15.0), head + Vector2(5.0, -21.0),
				head + Vector2(8.0, -14.0), head + Vector2(13.0, -9.0),
				head + Vector2(11.0, -1.0), head + Vector2(5.0, -6.0),
				head + Vector2(-2.0, -6.0),
			])
		"side_part":
			points = PackedVector2Array([
				head + Vector2(-12.0, -1.0), head + Vector2(-12.0, -11.0),
				head + Vector2(-7.0, -17.0), head + Vector2(1.0, -16.0),
				head + Vector2(8.0, -19.0), head + Vector2(13.0, -10.0),
				head + Vector2(10.0, -3.0), head + Vector2(5.0, -7.0),
				head + Vector2(-3.0, -7.0), head + Vector2(-8.0, -4.0),
			])
		"bob", "wavy":
			points = PackedVector2Array([
				head + Vector2(-12.0, 0.0), head + Vector2(-13.0, -11.0),
				head + Vector2(-8.0, -18.0), head + Vector2(-2.0, -16.0),
				head + Vector2(3.0, -19.0), head + Vector2(10.0, -14.0),
				head + Vector2(13.0, -6.0), head + Vector2(7.0, -8.0),
				head + Vector2(0.0, -7.0), head + Vector2(-6.0, -5.0),
			])
		"bun":
			points = PackedVector2Array([
				head + Vector2(-12.0, -1.0), head + Vector2(-13.0, -10.0),
				head + Vector2(-8.0, -17.0), head + Vector2(0.0, -16.0),
				head + Vector2(8.0, -18.0), head + Vector2(13.0, -9.0),
				head + Vector2(10.0, -2.0), head + Vector2(5.0, -7.0),
				head + Vector2(-2.0, -6.0), head + Vector2(-8.0, -5.0),
			])
		_:
			return
	draw_colored_polygon(points, hair_color)
	var outline := points.duplicate()
	outline.append(points[0])
	draw_polyline(outline, INK, 2.2)
	if hair_style == "side_part" or hair_style == "textured" or hair_style == "wavy":
		draw_line(head + Vector2(-5.0, -14.0), head + Vector2(3.0, -16.0), hair_color.lightened(0.24), 1.4)
		draw_line(head + Vector2(2.0, -10.0), head + Vector2(8.0, -13.0), hair_color.darkened(0.16), 1.0)


func _draw_accessory_in_hand() -> void:
	if behaviour == Behaviour.PHONE or behaviour == Behaviour.PHOTO or _has_phone and behaviour == Behaviour.IDLE:
		var phone_pos := Vector2(15.0, -99.0)
		draw_rect(Rect2(phone_pos.x - 3.0, phone_pos.y - 7.0, 6.0, 11.0), INK, true)
		draw_rect(Rect2(phone_pos.x - 2.0, phone_pos.y - 6.0, 4.0, 8.0), Color(0.32, 0.72, 0.87), true)
		draw_circle(phone_pos + Vector2(0.0, 3.5), 0.65, Color.WHITE)


func _draw_reaction_icon() -> void:
	if behaviour == Behaviour.PHOTO:
		var flash := 0.35 + 0.65 * absf(sin(_clock * 15.0))
		var camera_glint := Vector2(20.0, -137.0 + sin(_clock * 7.0) * 1.2)
		draw_circle(camera_glint, 5.2 * flash, Color(0.72, 0.95, 1.0, 0.48 * flash))
		draw_line(camera_glint + Vector2(-9.0, 0.0), camera_glint + Vector2(9.0, 0.0), Color(0.78, 0.96, 1.0, 0.78 * flash), 1.8)
		draw_line(camera_glint + Vector2(0.0, -9.0), camera_glint + Vector2(0.0, 9.0), Color(0.78, 0.96, 1.0, 0.78 * flash), 1.8)
	elif behaviour == Behaviour.TALK:
		var bubble := Vector2(-18.0, -132.0 + sin(_clock * 3.0) * 1.5)
		draw_circle(bubble, 9.0, Color(0.96, 0.98, 1.0))
		draw_circle(bubble + Vector2(-7.0, 7.0), 2.5, Color(0.96, 0.98, 1.0))
		for i in range(3):
			draw_circle(bubble + Vector2(-3.5 + float(i) * 3.5, 0.0), 0.8, Color(0.12, 0.19, 0.25))
	elif behaviour == Behaviour.PANIC or behaviour == Behaviour.HIDE:
		var sweat := Vector2(15.0, -126.0 + sin(_clock * 10.0) * 2.0)
		draw_circle(sweat, 2.8, Color(0.30, 0.78, 0.96))
		draw_line(sweat + Vector2(0, 2), sweat + Vector2(1, 6), Color(0.12, 0.48, 0.72), 1.1)
	elif behaviour == Behaviour.THANKS:
		var spark := Vector2(18.0, -132.0 + sin(_clock * 4.0) * 2.0)
		draw_circle(spark, 3.0, Color(1.0, 0.82, 0.26))
		draw_line(spark + Vector2(-6, 0), spark + Vector2(6, 0), Color(1.0, 0.82, 0.26), 1.3)
		draw_line(spark + Vector2(0, -6), spark + Vector2(0, 6), Color(1.0, 0.82, 0.26), 1.3)


func _draw_hand(position: Vector2) -> void:
	draw_circle(position, 3.5, INK)
	draw_circle(position, 2.4, _skin_color)


func _draw_shoe(ankle: Vector2, direction: float) -> void:
	var foot_direction := -1.0 if direction < 0.0 else 1.0
	var points := PackedVector2Array([
		ankle + Vector2(-6.0 * foot_direction, -5.0),
		ankle + Vector2(4.0 * foot_direction, -5.0),
		ankle + Vector2(11.0 * foot_direction, -1.0),
		ankle + Vector2(9.0 * foot_direction, 2.0),
		ankle + Vector2(-7.0 * foot_direction, 2.0),
	])
	draw_colored_polygon(points, _shoe_color)
	var outline := points.duplicate()
	outline.append(points[0])
	draw_polyline(outline, INK, 2.0)
	draw_line(ankle + Vector2(-5.0 * foot_direction, 0.0), ankle + Vector2(8.0 * foot_direction, 0.0), Color(0.84, 0.84, 0.80), 1.2)


func _draw_limb(start: Vector2, finish: Vector2, fill: Color, width: float) -> void:
	draw_line(start, finish, INK, width + 2.7, true)
	draw_line(start, finish, fill, width, true)
	draw_circle(finish, width * 0.49, INK)
	draw_circle(finish, width * 0.34, fill)


func _draw_oval(center: Vector2, radius_x: float, radius_y: float, fill: Color, outline: Color, outline_width: float) -> void:
	var points := PackedVector2Array()
	for i in range(24):
		var angle := TAU * float(i) / 24.0
		points.append(center + Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
	draw_colored_polygon(points, fill)
	var outline_points := points.duplicate()
	outline_points.append(points[0])
	draw_polyline(outline_points, outline, outline_width)
