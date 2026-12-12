extends CharacterBody2D

signal health_changed(current_hp: int, maximum_hp: int)
signal defeated(boss: CharacterBody2D)

enum State {
	INTRO,
	APPROACH,
	TELEGRAPH_SWEEP,
	SWEEP,
	TELEGRAPH_SLAM,
	SLAM,
	TELEGRAPH_JAB,
	JAB,
	TELEGRAPH_BARRAGE,
	BARRAGE,
	RECOVERY,
	DEFEATED
}

const MAX_HP := 560
const GRAVITY := 1900.0
const WALK_SPEED := 132.0
const PHASE_TWO_SPEED := 172.0

var hp: int = MAX_HP
var max_hp: int = MAX_HP
var score_value: int = 1500
var is_dead: bool = false
var target_player: CharacterBody2D = null
var main_scene: Node = null
var state: State = State.INTRO
var facing: int = -1

var _state_timer: float = 1.65
var _attack_index: int = 0
var _attack_target_x: float = 0.0
var _barrage_centers: Array[float] = []
var _barrage_step: int = 0
var _barrage_timer: float = 0.0
var _web_timer: float = 0.0
var _exposed_timer: float = 0.0
var _anim_time: float = 0.0
var _hit_flash: float = 0.0
var _death_timer: float = 0.0
var _phase_two: bool = false

const ComicPopupScript := preload("res://scripts/comic_popup.gd")
const HitBurstScript := preload("res://scripts/hit_burst.gd")


func _ready() -> void:
	z_index = 18
	add_to_group("enemies")
	emit_signal("health_changed", hp, max_hp)
	queue_redraw()


func _process(delta: float) -> void:
	_anim_time += delta
	_web_timer = maxf(0.0, _web_timer - delta)
	_exposed_timer = maxf(0.0, _exposed_timer - delta)
	_hit_flash = maxf(0.0, _hit_flash - delta)
	if state == State.DEFEATED:
		_death_timer += delta
		modulate.a = clampf(1.0 - _death_timer / 3.0, 0.0, 1.0)
		if _death_timer >= 3.0:
			queue_free()
	queue_redraw()


func _physics_process(delta: float) -> void:
	if state == State.DEFEATED:
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
		if not is_on_floor():
			velocity.y += GRAVITY * delta
		move_and_slide()
		return

	if not is_instance_valid(target_player) or target_player.is_dead:
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
		if not is_on_floor():
			velocity.y += GRAVITY * delta
		move_and_slide()
		return

	var dx := target_player.global_position.x - global_position.x
	if absf(dx) > 8.0:
		facing = 1 if dx > 0.0 else -1

	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0.0

	match state:
		State.INTRO:
			velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = State.APPROACH
				_begin_next_attack()
		State.APPROACH:
			_move_toward_player(delta)
			if absf(dx) <= 215.0:
				_begin_next_attack()
		State.RECOVERY:
			velocity.x = move_toward(velocity.x, 0.0, 1400.0 * delta)
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = State.APPROACH
				_begin_next_attack()
		State.TELEGRAPH_SWEEP, State.TELEGRAPH_SLAM, State.TELEGRAPH_JAB:
			velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)
			_state_timer -= delta
			if _state_timer <= 0.0:
				_resolve_current_attack()
		State.SWEEP, State.SLAM, State.JAB:
			velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)
			_state_timer -= delta
			if _state_timer <= 0.0:
				_enter_recovery()
		State.TELEGRAPH_BARRAGE:
			velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = State.BARRAGE
				_barrage_step = 0
				_barrage_timer = 0.12
		State.BARRAGE:
			velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)
			_barrage_timer -= delta
			if _barrage_timer <= 0.0:
				if _barrage_step < _barrage_centers.size():
					_strike_ground_zone(_barrage_centers[_barrage_step], 78.0, 13)
				_barrage_step += 1
				if _barrage_step >= 3:
					_enter_recovery()
				else:
					_barrage_timer = 0.28

	move_and_slide()


func _move_toward_player(delta: float) -> void:
	var dx := target_player.global_position.x - global_position.x
	if absf(dx) > 215.0:
		var speed := PHASE_TWO_SPEED if _phase_two else WALK_SPEED
		if _web_timer > 0.0:
			speed *= 0.48
		velocity.x = move_toward(velocity.x, signf(dx) * speed, 720.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)
	global_position.x = clampf(global_position.x, 420.0, 1900.0)


func _begin_next_attack() -> void:
	if is_dead or not is_instance_valid(target_player):
		return
	_attack_target_x = target_player.global_position.x
	var choices: Array[int] = [
		State.TELEGRAPH_SWEEP,
		State.TELEGRAPH_SLAM,
		State.TELEGRAPH_JAB
	]
	if _phase_two:
		choices.append(State.TELEGRAPH_BARRAGE)
	state = choices[_attack_index % choices.size()]
	_attack_index += 1
	var telegraph := 0.78 if not _phase_two else 0.62
	if _web_timer > 0.0:
		telegraph += 0.18
	_state_timer = telegraph
	if state == State.TELEGRAPH_BARRAGE:
		_barrage_centers = [
			_attack_target_x - 112.0,
			_attack_target_x,
			_attack_target_x + 112.0
		]


func _resolve_current_attack() -> void:
	match state:
		State.TELEGRAPH_SWEEP:
			state = State.SWEEP
			_state_timer = 0.28
			_damage_sweep()
		State.TELEGRAPH_SLAM:
			state = State.SLAM
			_state_timer = 0.28
			_strike_ground_zone(_attack_target_x, 148.0, 22 if not _phase_two else 27)
		State.TELEGRAPH_JAB:
			state = State.JAB
			_state_timer = 0.24
			_damage_jab()


func _damage_sweep() -> void:
	if not _player_is_grounded():
		return
	var dx := target_player.global_position.x - global_position.x
	if absf(dx) <= 300.0:
		_damage_player(18 if not _phase_two else 23, Vector2(signf(dx) * 390.0, -310.0))


func _damage_jab() -> void:
	if not is_instance_valid(target_player):
		return
	var dx := (target_player.global_position.x - global_position.x) * float(facing)
	var dy := absf(target_player.global_position.y - global_position.y)
	if dx >= -25.0 and dx <= 405.0 and dy <= 138.0:
		_damage_player(17 if not _phase_two else 22, Vector2(float(facing) * 470.0, -190.0))


func _strike_ground_zone(center_x: float, radius: float, damage: int) -> void:
	if not _player_is_grounded():
		return
	if absf(target_player.global_position.x - center_x) <= radius:
		var push := signf(target_player.global_position.x - center_x)
		if is_zero_approx(push):
			push = float(facing)
		_damage_player(damage, Vector2(push * 340.0, -360.0))


func _player_is_grounded() -> bool:
	return is_instance_valid(target_player) and target_player.global_position.y >= global_position.y - 128.0


func _damage_player(amount: int, knockback: Vector2) -> void:
	if not is_instance_valid(target_player) or target_player.is_dead:
		return
	target_player.take_damage(amount, knockback)
	if is_instance_valid(main_scene) and main_scene.has_method("add_shake"):
		main_scene.add_shake(9.0 if amount >= 20 else 6.0)
	SoundFX.play_sfx("heavy" if amount >= 20 else "boom", 0.04)


func _enter_recovery() -> void:
	state = State.RECOVERY
	_state_timer = 1.18 if not _phase_two else 0.92
	_exposed_timer = _state_timer
	var popup := ComicPopupScript.new()
	popup.setup(global_position + Vector2(0, -190), "OPEN!", Color(0.45, 1.0, 0.75), false, 0.55)
	get_parent().add_child(popup)


func apply_web(duration: float) -> void:
	_web_timer = maxf(_web_timer, duration)
	_exposed_timer = maxf(_exposed_timer, duration * 0.9)
	if state == State.APPROACH:
		velocity.x *= 0.35
	SoundFX.play_sfx("thwip", 0.04)
	queue_redraw()


func is_webbed() -> bool:
	return _web_timer > 0.0


func is_winding_up() -> bool:
	return state in [
		State.TELEGRAPH_SWEEP,
		State.TELEGRAPH_SLAM,
		State.TELEGRAPH_JAB,
		State.TELEGRAPH_BARRAGE
	]


func take_hit(damage: int, knockback: Vector2, heavy: bool = false) -> void:
	if is_dead or damage <= 0:
		return
	var vulnerable := _exposed_timer > 0.0 or _web_timer > 0.0 or state == State.RECOVERY
	var multiplier := 1.42 if vulnerable else 0.62
	if heavy:
		multiplier *= 1.12
	var actual_damage := maxi(1, int(round(float(damage) * multiplier)))
	hp = maxi(0, hp - actual_damage)
	_hit_flash = 0.16
	velocity.x = knockback.x * 0.18
	emit_signal("health_changed", hp, max_hp)
	SoundFX.play_sfx("hurt", 0.04)
	var center := global_position + Vector2(0, -86)
	var burst := HitBurstScript.new()
	burst.setup(center, Color(0.38, 0.95, 1.0) if vulnerable else Color(1.0, 0.72, 0.24), 44.0 if heavy else 30.0)
	get_parent().add_child(burst)
	if hp <= 0:
		_defeat()
	elif not _phase_two and hp <= int(float(max_hp) * 0.5):
		_phase_two = true
		var popup := ComicPopupScript.new()
		popup.setup(global_position + Vector2(0, -190), "ENOUGH! NOW YOU'RE ANNOYING ME!", Color(1.0, 0.34, 0.22), true, 1.3)
		get_parent().add_child(popup)


func _defeat() -> void:
	if is_dead:
		return
	is_dead = true
	state = State.DEFEATED
	velocity = Vector2(0, -180)
	_death_timer = 0.0
	SoundFX.play_sfx("boom", 0.0)
	var popup := ComicPopupScript.new()
	popup.setup(global_position + Vector2(0, -220), "THAT'S A WRAP, OCTAVIUS!", Color(1.0, 0.88, 0.18), false, 1.2)
	get_parent().add_child(popup)
	emit_signal("health_changed", 0, max_hp)
	emit_signal("defeated", self)


func _draw() -> void:
	var ink := Color(0.045, 0.055, 0.075)
	var steel := Color(0.58, 0.66, 0.72)
	var steel_light := Color(0.82, 0.88, 0.92)
	var green := Color(0.27, 0.43, 0.25)
	var coat := Color(0.72, 0.76, 0.67)
	var skin := Color(0.76, 0.58, 0.43)
	var dark := Color(0.16, 0.19, 0.23)
	var f := float(facing)
	var bob := sin(_anim_time * 3.4) * 2.0
	var reach := 138.0 + sin(_anim_time * 4.2) * 15.0
	if is_winding_up():
		reach = 218.0
	if state in [State.SWEEP, State.BARRAGE]:
		reach = 268.0
	if state == State.JAB:
		reach = 342.0
	var arm_spread := 1.0
	if state == State.RECOVERY:
		arm_spread = 0.7

	# Attack telegraphs are drawn on the floor so both heroes can react.
	if state == State.TELEGRAPH_SWEEP:
		draw_rect(Rect2(-304.0, -11.0, 608.0, 17.0), Color(1.0, 0.16, 0.12, 0.22))
		draw_line(Vector2(-304.0, -11.0), Vector2(304.0, -11.0), Color(1.0, 0.28, 0.18, 0.9), 4.0)
		draw_line(Vector2(-304.0, 6.0), Vector2(304.0, 6.0), Color(1.0, 0.28, 0.18, 0.9), 3.0)
	elif state == State.TELEGRAPH_SLAM:
		var local_x := _attack_target_x - global_position.x
		draw_circle(Vector2(local_x, -3.0), 148.0, Color(1.0, 0.18, 0.12, 0.16))
		draw_arc(Vector2(local_x, -3.0), 148.0, 0.0, TAU, 42, Color(1.0, 0.28, 0.16, 0.95), 4.0)
		draw_circle(Vector2(local_x, -3.0), 12.0, Color(1.0, 0.35, 0.16, 0.65))
	elif state == State.TELEGRAPH_JAB:
		var local_x := _attack_target_x - global_position.x
		draw_line(Vector2(0.0, -90.0), Vector2(local_x, -90.0), Color(1.0, 0.18, 0.12, 0.28), 32.0)
		draw_line(Vector2(0.0, -90.0), Vector2(local_x, -90.0), Color(1.0, 0.33, 0.2, 0.95), 4.0)
	elif state == State.TELEGRAPH_BARRAGE:
		for center_x in _barrage_centers:
			var local_x := center_x - global_position.x
			draw_circle(Vector2(local_x, -2.0), 78.0, Color(1.0, 0.17, 0.1, 0.16))
			draw_arc(Vector2(local_x, -2.0), 78.0, 0.0, TAU, 28, Color(1.0, 0.3, 0.18, 0.95), 4.0)

	# Four segmented tentacles, each with articulated joints and pincers.
	var roots := [
		Vector2(-25.0, -112.0),
		Vector2(25.0, -112.0),
		Vector2(-23.0, -91.0),
		Vector2(23.0, -91.0)
	]
	for i in range(4):
		var side := -1.0 if i % 2 == 0 else 1.0
		var phase := _anim_time * (3.1 + float(i) * 0.22) + float(i) * 1.6
		var elbow := Vector2(f * (48.0 + float(i % 2) * 17.0), -112.0 + side * (18.0 + sin(phase) * 13.0))
		var tip := Vector2(f * (reach + float(i % 2) * 27.0), -26.0 + side * (46.0 * arm_spread + sin(phase) * 22.0))
		if i == 1 or i == 2:
			tip.y -= 25.0
		if state == State.RECOVERY:
			tip.y -= 52.0
		_draw_tentacle(roots[i] + Vector2(0, bob), elbow + Vector2(0, bob), tip + Vector2(0, bob), steel, steel_light, ink)

	# Boots and dark trousers.
	_draw_segment(Vector2(-13.0, -49.0 + bob), Vector2(-20.0, -12.0), dark, ink, 13.0)
	_draw_segment(Vector2(13.0, -49.0 + bob), Vector2(24.0, -12.0), dark, ink, 13.0)
	draw_rect(Rect2(-31.0, -10.0, 26.0, 8.0), ink, true)
	draw_rect(Rect2(8.0, -10.0, 28.0, 8.0), ink, true)

	# Lab coat, green vest and high collar.
	var torso := PackedVector2Array([
		Vector2(-31.0, -125.0 + bob),
		Vector2(31.0, -125.0 + bob),
		Vector2(39.0, -47.0 + bob),
		Vector2(-38.0, -47.0 + bob)
	])
	draw_polygon(torso, PackedColorArray([coat]))
	draw_polyline(PackedVector2Array([torso[0], torso[1], torso[2], torso[3], torso[0]]), ink, 3.5)
	draw_polygon(PackedVector2Array([
		Vector2(-12.0, -119.0 + bob),
		Vector2(13.0, -119.0 + bob),
		Vector2(19.0, -53.0 + bob),
		Vector2(-16.0, -53.0 + bob)
	]), PackedColorArray([green]))
	draw_line(Vector2(0.0, -116.0 + bob), Vector2(0.0, -52.0 + bob), Color(0.18, 0.23, 0.19), 2.0)
	draw_circle(Vector2(0.0, -83.0 + bob), 4.0, Color(0.9, 0.76, 0.34))
	draw_circle(Vector2(0.0, -101.0 + bob), 4.0, Color(0.9, 0.76, 0.34))

	# Neck, face and swept-back grey hair.
	draw_rect(Rect2(-8.0, -140.0 + bob, 16.0, 20.0), skin, true)
	draw_circle(Vector2(0.0, -158.0 + bob), 23.0, skin)
	draw_arc(Vector2(0.0, -158.0 + bob), 23.0, PI, TAU, 24, ink, 2.8)
	draw_polygon(PackedVector2Array([
		Vector2(-22.0, -164.0 + bob),
		Vector2(-16.0, -181.0 + bob),
		Vector2(-2.0, -178.0 + bob),
		Vector2(10.0, -183.0 + bob),
		Vector2(22.0, -167.0 + bob),
		Vector2(12.0, -170.0 + bob),
		Vector2(0.0, -174.0 + bob),
		Vector2(-12.0, -169.0 + bob)
	]), PackedColorArray([Color(0.66, 0.69, 0.72)]))
	draw_line(Vector2(-17.0, -157.0 + bob), Vector2(-4.0, -157.0 + bob), ink, 2.3)
	draw_line(Vector2(4.0, -157.0 + bob), Vector2(17.0, -157.0 + bob), ink, 2.3)
	draw_circle(Vector2(-10.0, -157.0 + bob), 6.8, Color(0.45, 0.86, 0.28))
	draw_circle(Vector2(10.0, -157.0 + bob), 6.8, Color(0.45, 0.86, 0.28))
	draw_circle(Vector2(-10.0, -157.0 + bob), 2.5, ink)
	draw_circle(Vector2(10.0, -157.0 + bob), 2.5, ink)
	draw_line(Vector2(-9.0, -142.0 + bob), Vector2(9.0, -142.0 + bob), ink, 2.0)

	if _hit_flash > 0.0:
		draw_circle(Vector2(0.0, -93.0 + bob), 54.0, Color(0.55, 0.95, 1.0, 0.22))
	if _web_timer > 0.0:
		for i in range(5):
			var y := -132.0 + float(i) * 24.0
			draw_line(Vector2(-48.0, y), Vector2(48.0, y + 12.0), Color.WHITE, 2.4)
			draw_line(Vector2(-48.0, y + 12.0), Vector2(48.0, y), Color.WHITE, 2.0)


func _draw_tentacle(root: Vector2, elbow: Vector2, tip: Vector2, metal: Color, highlight: Color, ink: Color) -> void:
	draw_line(root, elbow, ink, 21.0)
	draw_line(root, elbow, metal, 15.0)
	draw_line(root + Vector2(0, -2), elbow + Vector2(-2, -2), highlight, 3.0)
	draw_circle(elbow, 11.0, ink)
	draw_circle(elbow, 7.0, Color(0.28, 0.34, 0.4))
	draw_circle(elbow, 3.5, highlight)
	draw_line(elbow, tip, ink, 17.0)
	draw_line(elbow, tip, metal, 11.0)
	draw_line(elbow + Vector2(0, -2), tip + Vector2(0, -2), highlight, 2.4)
	draw_circle(tip, 10.0, ink)
	draw_circle(tip, 6.5, metal)
	draw_line(tip, tip + Vector2(15.0, -11.0), ink, 5.5)
	draw_line(tip, tip + Vector2(15.0, 11.0), ink, 5.5)
	draw_line(tip, tip + Vector2(15.0, -11.0), highlight, 2.3)
	draw_line(tip, tip + Vector2(15.0, 11.0), highlight, 2.3)


func _draw_segment(a: Vector2, b: Vector2, col: Color, ink: Color, width: float) -> void:
	draw_line(a, b, ink, width + 4.0)
	draw_line(a, b, col, width)
