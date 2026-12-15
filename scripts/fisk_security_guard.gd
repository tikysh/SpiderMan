extends CharacterBody2D

signal defeated(enemy: CharacterBody2D)

const GRAVITY := 1950.0
const ComicPopupScript := preload("res://scripts/comic_popup.gd")
const FiskProjectileScript := preload("res://scripts/fisk_security_projectile.gd")

enum State { APPROACH, WINDUP, ATTACK, HURT, WEBBED }

var role := "basic"
var max_hp := 84
var hp := 84
var score_value := 180
var is_dead := false
var target_player: CharacterBody2D = null
var protected_civilian: Node2D = null
var facing := -1
var _attack_target_civilian := false

var _state: State = State.APPROACH
var _state_timer := 0.0
var _web_timer := 0.0
var _attack_cooldown := 0.5
var _anim_time := 0.0
var _hit_flash := 0.0
var _attack_aim := Vector2.ZERO
var _blink_timer := 1.8
var _is_blinking := false
var _move_speed := 138.0
var _armor_strength := 1.0

func configure(kind: String, target: CharacterBody2D, civilian: Node2D = null) -> void:
	protected_civilian = civilian
	role = kind if kind in ["basic", "armored", "heavy", "ranged"] else "basic"
	target_player = target
	match role:
		"armored":
			max_hp = 132
			score_value = 240
			_move_speed = 116.0
			_armor_strength = 0.62
		"heavy":
			max_hp = 210
			score_value = 320
			_move_speed = 88.0
			_armor_strength = 0.76
		"ranged":
			max_hp = 72
			score_value = 230
			_move_speed = 106.0
			_armor_strength = 0.9
		_:
			max_hp = 84
			score_value = 180
			_move_speed = 138.0
			_armor_strength = 1.0
	hp = max_hp
	queue_redraw()

func _ready() -> void:
	z_index = 14
	add_to_group("enemies")
	add_to_group("fisk_security")
	_blink_timer = randf_range(1.0, 3.2)
	queue_redraw()

func is_webbed() -> bool:
	return _web_timer > 0.0

func is_winding_up() -> bool:
	return _state == State.WINDUP

func apply_web(duration: float, _symbiote: bool = false) -> void:
	if is_dead:
		return
	_web_timer = maxf(_web_timer, duration * (1.25 if role == "heavy" else 1.0))
	_state = State.WEBBED
	_state_timer = _web_timer
	queue_redraw()

func take_hit(amount: int, knockback: Vector2, heavy: bool = false) -> void:
	if is_dead:
		return
	var actual_damage := float(amount)
	if role == "armored" or role == "heavy":
		actual_damage *= 1.0 if heavy or is_webbed() else _armor_strength
	hp = maxi(0, hp - maxi(1, int(round(actual_damage))))
	_hit_flash = 0.16
	velocity = knockback * (0.95 if heavy else 0.65)
	_state = State.HURT
	_state_timer = 0.32 if heavy else 0.22
	if heavy and hp > 0:
		_spawn_popup(global_position + Vector2(0.0, -138.0), "ARMOR CRACK!", Color(1.0, 0.72, 0.28), false, 0.6)
	if hp <= 0:
		_die()
	queue_redraw()

func _die() -> void:
	if is_dead:
		return
	is_dead = true
	_state = State.HURT
	velocity = Vector2(0.0, -180.0)
	_spawn_popup(global_position + Vector2(0.0, -116.0), "FISK SECURITY DOWN", Color(0.54, 1.0, 0.76), false, 0.9)
	defeated.emit(self)
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.48)
	tween.tween_callback(queue_free)

func _physics_process(delta: float) -> void:
	_anim_time += delta
	_hit_flash = maxf(0.0, _hit_flash - delta)
	_blink_timer -= delta
	if _is_blinking:
		if _blink_timer <= 0.0:
			_is_blinking = false
			_blink_timer = randf_range(1.4, 3.8)
	elif _blink_timer <= 0.0:
		_is_blinking = true
		_blink_timer = 0.12

	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0.0

	if is_dead:
		velocity.x = move_toward(velocity.x, 0.0, 1000.0 * delta)
		move_and_slide()
		queue_redraw()
		return

	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_web_timer = maxf(0.0, _web_timer - delta)
	if _web_timer <= 0.0 and _state == State.WEBBED:
		_state = State.APPROACH

	match _state:
		State.WEBBED:
			velocity.x = move_toward(velocity.x, 0.0, 1400.0 * delta)
		State.HURT:
			_state_timer -= delta
			velocity.x = move_toward(velocity.x, 0.0, 950.0 * delta)
			if _state_timer <= 0.0:
				_state = State.WEBBED if _web_timer > 0.0 else State.APPROACH
		State.WINDUP:
			_state_timer -= delta
			velocity.x = move_toward(velocity.x, 0.0, 1600.0 * delta)
			if is_instance_valid(target_player):
				_attack_aim = target_player.global_position + Vector2(0.0, -42.0)
			if _state_timer <= 0.0:
				_resolve_attack()
		State.ATTACK:
			_state_timer -= delta
			velocity.x = move_toward(velocity.x, 0.0, 1300.0 * delta)
			if _state_timer <= 0.0:
				_state = State.APPROACH
		State.APPROACH:
			_update_approach(delta)

	move_and_slide()
	queue_redraw()

func _update_approach(delta: float) -> void:
	if is_instance_valid(protected_civilian) and protected_civilian.has_method("is_safe") and bool(protected_civilian.call("is_safe")):
		var civilian_dx := protected_civilian.global_position.x - global_position.x
		var civilian_dy := absf(protected_civilian.global_position.y - global_position.y)
		facing = 1 if civilian_dx >= 0.0 else -1
		_attack_target_civilian = false
		if absf(civilian_dx) <= 76.0 and civilian_dy <= 90.0 and _attack_cooldown <= 0.0:
			_state = State.WINDUP
			_state_timer = 0.72
			_attack_target_civilian = true
			return
		if absf(civilian_dx) > 62.0:
			velocity.x = move_toward(velocity.x, float(facing) * _move_speed, 1000.0 * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, 1000.0 * delta)
		return
	_attack_target_civilian = false
	if not is_instance_valid(target_player) or target_player.is_dead:
		velocity.x = move_toward(velocity.x, 0.0, 800.0 * delta)
		return
	var dx := target_player.global_position.x - global_position.x
	var dy := absf(target_player.global_position.y - global_position.y)
	facing = 1 if dx >= 0.0 else -1
	if role == "ranged":
		if absf(dx) < 280.0:
			velocity.x = move_toward(velocity.x, -float(facing) * _move_speed, 850.0 * delta)
		elif absf(dx) > 445.0:
			velocity.x = move_toward(velocity.x, float(facing) * _move_speed, 850.0 * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
		if absf(dx) < 560.0 and dy < 180.0 and _attack_cooldown <= 0.0:
			_state = State.WINDUP
			_state_timer = 0.82
			_attack_aim = target_player.global_position + Vector2(0.0, -42.0)
	else:
		if absf(dx) <= (76.0 if role != "heavy" else 92.0) and dy <= 72.0 and _attack_cooldown <= 0.0:
			_state = State.WINDUP
			_state_timer = 0.62 if role != "heavy" else 0.88
			return
		if absf(dx) > 62.0:
			velocity.x = move_toward(velocity.x, float(facing) * _move_speed, 1000.0 * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, 1000.0 * delta)

func _resolve_attack() -> void:
	if not is_instance_valid(target_player) or target_player.is_dead:
		_state = State.APPROACH
		return
	_attack_cooldown = 2.45 if role == "ranged" else (1.72 if role == "heavy" else 1.38)
	_state = State.ATTACK
	_state_timer = 0.28
	if _attack_target_civilian:
		_attack_target_civilian = false
		if is_instance_valid(protected_civilian) and protected_civilian.has_method("is_safe") and bool(protected_civilian.call("is_safe")):
			if absf(protected_civilian.global_position.x - global_position.x) <= 108.0:
				protected_civilian.call("take_damage", 1)
				_spawn_popup(protected_civilian.global_position + Vector2(0.0, -152.0), "CIVILIAN IN DANGER!", Color(1.0, 0.34, 0.24), false, 0.55)
		SoundFX.play_sfx("heavy" if role == "heavy" else "punch", 0.04)
		return
	if role == "ranged":
		var projectile := FiskProjectileScript.new()
		projectile.setup(global_position + Vector2(float(facing) * 22.0, -74.0), _attack_aim, target_player)
		get_parent().add_child(projectile)
		_spawn_popup(global_position + Vector2(0.0, -145.0), "FIRE!", Color(1.0, 0.54, 0.30), false, 0.48)
		SoundFX.play_sfx("thwip", 0.08)
		return
	var range_x := 94.0 if role != "heavy" else 112.0
	if absf(target_player.global_position.x - global_position.x) <= range_x and absf(target_player.global_position.y - global_position.y) <= 82.0:
		var damage := 12 if role == "basic" else (15 if role == "armored" else 22)
		var force := 330.0 if role != "heavy" else 470.0
		target_player.take_damage(damage, Vector2(float(facing) * force, -260.0 if role != "heavy" else -340.0))
	SoundFX.play_sfx("heavy" if role == "heavy" else "punch", 0.04)

func _spawn_popup(pos: Vector2, message: String, color: Color, speech: bool, duration: float) -> void:
	var popup := ComicPopupScript.new()
	popup.setup(pos, message, color, speech, duration)
	get_parent().add_child(popup)

func _draw() -> void:
	var walking := _state == State.APPROACH and absf(velocity.x) > 12.0
	var stride := sin(_anim_time * (8.5 if role != "heavy" else 6.2)) * (8.0 if walking else 0.0)
	var bob := -absf(stride) * 0.28
	var flash := _hit_flash > 0.0
	var ink := Color(0.008, 0.014, 0.024)
	var uniform := Color(0.075, 0.12, 0.16) if not flash else Color.WHITE
	var uniform_light := Color(0.16, 0.25, 0.29) if not flash else Color.WHITE
	var uniform_dark := Color(0.025, 0.052, 0.072)
	var pants := Color(0.045, 0.065, 0.085)
	var skin := Color(0.70, 0.47, 0.36)
	var scale_x := 1.28 if role == "heavy" else 1.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(scale_x * float(facing), 1.0))

	var hip := Vector2(0.0, -43.0 + bob)
	var knee_left := Vector2(-13.0 - stride, -23.0 + bob)
	var knee_right := Vector2(13.0 + stride, -22.0 + bob)
	var foot_left := Vector2(-16.0 - stride * 1.55, -1.0)
	var foot_right := Vector2(16.0 + stride * 1.55, -1.0)
	_draw_limb(hip + Vector2(-6.0, 0.0), knee_left, pants, ink, 12.5)
	_draw_limb(knee_left, foot_left, pants.lightened(0.11), ink, 10.0)
	_draw_limb(hip + Vector2(6.0, 0.0), knee_right, pants, ink, 12.5)
	_draw_limb(knee_right, foot_right, pants.lightened(0.11), ink, 10.0)
	_draw_boot(foot_left, ink)
	_draw_boot(foot_right, ink)

	var half := 19.0 if role != "heavy" else 27.0
	var shoulder_y := -97.0 + bob
	var torso := PackedVector2Array([
		Vector2(-half * 0.72, shoulder_y), Vector2(half * 0.72, shoulder_y),
		Vector2(half, -78.0 + bob), Vector2(half * 0.78, -46.0 + bob),
		Vector2(-half * 0.78, -46.0 + bob), Vector2(-half, -78.0 + bob)
	])
	draw_polygon(torso, PackedColorArray([uniform]))
	draw_polyline(PackedVector2Array([torso[0], torso[1], torso[2], torso[3], torso[4], torso[5], torso[0]]), ink, 4.0)
	draw_polygon(PackedVector2Array([
		Vector2(-half * 0.65, -91.0 + bob), Vector2(-3.0, -91.0 + bob),
		Vector2(-3.0, -54.0 + bob), Vector2(-half * 0.6, -52.0 + bob)
	]), PackedColorArray([uniform_dark]))
	draw_polygon(PackedVector2Array([
		Vector2(half * 0.55, -90.0 + bob), Vector2(6.0, -91.0 + bob),
		Vector2(8.0, -53.0 + bob), Vector2(half * 0.68, -55.0 + bob)
	]), PackedColorArray([uniform_light]))
	# Rigid chest harness and visible Fisk insignia.
	draw_line(Vector2(-half * 0.75, -89.0 + bob), Vector2(half * 0.72, -55.0 + bob), ink, 5.0)
	draw_line(Vector2(-half * 0.75, -89.0 + bob), Vector2(half * 0.72, -55.0 + bob), Color(0.62, 0.51, 0.33), 2.0)
	draw_rect(Rect2(-8.0, -82.0 + bob, 16.0, 13.0), Color(0.12, 0.20, 0.21), true)
	draw_rect(Rect2(-8.0, -82.0 + bob, 16.0, 13.0), ink, false, 1.8)
	draw_string(ThemeDB.fallback_font, Vector2(-6.5, -72.0 + bob), "F", HORIZONTAL_ALIGNMENT_LEFT, 13.0, 9, Color(0.92, 0.78, 0.55))

	var head := Vector2(0.0, -113.0 + bob)
	_draw_oval(head, 15.0, 18.0, skin, ink, 3.0)
	draw_arc(head + Vector2(0.0, -4.0), 15.0, PI, TAU, 18, Color(0.035, 0.055, 0.070), 6.0)
	if _blink_timer < 0.0 and _is_blinking:
		draw_line(head + Vector2(-8.0, 0.0), head + Vector2(-2.0, 0.0), ink, 2.0)
		draw_line(head + Vector2(2.0, 0.0), head + Vector2(8.0, 0.0), ink, 2.0)
	else:
		draw_circle(head + Vector2(-5.0, 0.0), 2.5, Color(0.94, 0.96, 0.92))
		draw_circle(head + Vector2(5.0, 0.0), 2.5, Color(0.94, 0.96, 0.92))
	draw_line(head + Vector2(-8.0, -5.0), head + Vector2(-2.0, -6.0), ink, 2.0)
	draw_line(head + Vector2(2.0, -6.0), head + Vector2(8.0, -5.0), ink, 2.0)
	draw_line(head + Vector2(-4.0, 9.0), head + Vector2(5.0, 9.0), Color(0.27, 0.11, 0.10), 1.8)

	# Distinct equipment silhouettes by security role.
	if role == "armored":
		draw_polygon(PackedVector2Array([Vector2(-28.0, -104.0), Vector2(-12.0, -118.0), Vector2(-4.0, -91.0), Vector2(-18.0, -72.0)]), PackedColorArray([Color(0.20, 0.27, 0.31)]))
		draw_polygon(PackedVector2Array([Vector2(28.0, -104.0), Vector2(12.0, -118.0), Vector2(4.0, -91.0), Vector2(18.0, -72.0)]), PackedColorArray([Color(0.20, 0.27, 0.31)]))
		draw_rect(Rect2(18.0, -101.0, 18.0, 48.0), Color(0.08, 0.13, 0.17), true)
		draw_rect(Rect2(18.0, -101.0, 18.0, 48.0), ink, false, 3.0)
		draw_line(Vector2(22.0, -94.0), Vector2(32.0, -62.0), Color(0.65, 0.72, 0.68), 2.0)
	elif role == "heavy":
		draw_rect(Rect2(-28.0, -105.0, 56.0, 25.0), Color(0.035, 0.055, 0.072), true)
		draw_rect(Rect2(-28.0, -105.0, 56.0, 25.0), ink, false, 3.0)
		draw_line(Vector2(-23.0, -101.0), Vector2(23.0, -101.0), Color(0.57, 0.13, 0.16), 5.0)
		draw_rect(Rect2(-9.0, -78.0, 18.0, 23.0), Color(0.12, 0.16, 0.18), true)
		draw_rect(Rect2(-9.0, -78.0, 18.0, 23.0), ink, false, 2.0)
	elif role == "ranged":
		draw_line(Vector2(20.0, -78.0), Vector2(57.0, -91.0), ink, 11.0)
		draw_line(Vector2(21.0, -78.0), Vector2(57.0, -91.0), Color(0.11, 0.15, 0.17), 7.0)
		draw_rect(Rect2(45.0, -96.0, 20.0, 7.0), Color(0.33, 0.40, 0.40), true)
		draw_line(Vector2(38.0, -85.0), Vector2(48.0, -75.0), ink, 5.0)

	var arm_front := Vector2(half * 0.85, -88.0 + bob)
	var elbow := arm_front + Vector2(8.0, 17.0)
	var hand := elbow + Vector2(4.0, 14.0)
	if _state == State.WINDUP:
		elbow = arm_front + Vector2(11.0, -12.0)
		hand = elbow + Vector2(14.0, -12.0)
	elif _state == State.ATTACK:
		elbow = arm_front + Vector2(19.0, 8.0)
		hand = elbow + Vector2(21.0, -2.0)
	_draw_limb(arm_front, elbow, uniform_light, ink, 11.0)
	_draw_limb(elbow, hand, uniform, ink, 9.0)
	draw_circle(hand, 6.0, ink)
	draw_circle(hand, 4.0, skin.darkened(0.10))

	if role == "heavy":
		draw_line(Vector2(-19.0, -44.0), Vector2(19.0, -44.0), Color(0.70, 0.14, 0.15), 4.0)
	if is_webbed():
		for strand in range(5):
			var sy := -96.0 + float(strand) * 11.0
			draw_line(Vector2(-half, sy), Vector2(half, sy + 7.0), Color.WHITE, 2.8)
	if _state == State.WINDUP:
		draw_circle(Vector2(0.0, -150.0), 8.0, Color(1.0, 0.31, 0.16, 0.85))
		draw_arc(Vector2(0.0, -150.0), 14.0, 0.0, TAU, 16, Color(1.0, 0.52, 0.28), 2.0)
	if not is_dead:
		var ratio := float(hp) / float(max_hp)
		draw_rect(Rect2(-25.0, -143.0, 50.0, 6.0), ink, true)
		draw_rect(Rect2(-23.0, -141.0, 46.0 * ratio, 2.0), Color(0.94, 0.23, 0.20), true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_limb(a: Vector2, b: Vector2, fill: Color, ink: Color, width: float) -> void:
	draw_line(a, b, ink, width + 4.0, true)
	draw_line(a + Vector2(-1.5, -1.5), b + Vector2(-1.5, -1.5), fill.lightened(0.12), width, true)
	draw_line(a, b, fill, width - 2.0, true)

func _draw_boot(foot: Vector2, ink: Color) -> void:
	var shape := PackedVector2Array([
		foot + Vector2(-12.0, -6.0), foot + Vector2(10.0, -7.0),
		foot + Vector2(17.0, 1.0), foot + Vector2(12.0, 7.0),
		foot + Vector2(-13.0, 7.0)
	])
	draw_polygon(shape, PackedColorArray([Color(0.055, 0.085, 0.11)]))
	draw_polyline(PackedVector2Array([shape[0], shape[1], shape[2], shape[3], shape[4], shape[0]]), ink, 3.0)
	draw_line(foot + Vector2(-7.0, -2.0), foot + Vector2(10.0, -2.0), Color(0.34, 0.43, 0.46), 2.0)

func _draw_oval(center: Vector2, radius_x: float, radius_y: float, fill: Color, outline: Color, outline_width: float) -> void:
	var points := PackedVector2Array()
	for i in range(20):
		var angle := float(i) * TAU / 20.0
		points.append(center + Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
	draw_polygon(points, PackedColorArray([fill]))
	points.append(points[0])
	draw_polyline(points, outline, outline_width)
