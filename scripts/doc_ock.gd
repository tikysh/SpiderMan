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

const MAX_HP := 640
const TENTACLE_ROOTS := [
	Vector2(-27.0, -126.0),
	Vector2(-28.0, -101.0),
	Vector2(27.0, -126.0),
	Vector2(28.0, -101.0)
]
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
var _attack_tentacle: int = 2
var _attack_has_blade: bool = false
var _attack_motion: float = 0.0
var _blade_deploy: float = 0.0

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

	var winding_up := _is_telegraph_state()
	var striking := _is_active_attack_state()
	var motion_target := -1.0 if winding_up else (1.0 if striking else 0.0)
	var motion_speed := 4.8 if winding_up else (8.5 if striking else 4.0)
	_attack_motion = move_toward(_attack_motion, motion_target, motion_speed * delta)

	var blade_target := 1.0 if _attack_has_blade and (winding_up or striking) else 0.0
	var blade_speed := 9.0 if blade_target > _blade_deploy else 7.0
	_blade_deploy = move_toward(_blade_deploy, blade_target, blade_speed * delta)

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
		State.APPROACH:
			_move_toward_player(delta)
			if absf(dx) <= 215.0:
				_begin_next_attack()
		State.RECOVERY:
			velocity.x = move_toward(velocity.x, 0.0, 1400.0 * delta)
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = State.APPROACH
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

	var side_base := 2 if facing > 0 else 0
	var pair_index := 1 if state == State.TELEGRAPH_SLAM else randi_range(0, 1)
	_attack_tentacle = side_base + pair_index
	_attack_has_blade = randf() < (0.48 if _phase_two else 0.40)
	_attack_motion = -0.9

	var telegraph := 0.82 if not _phase_two else 0.68
	if _web_timer > 0.0:
		telegraph += 0.18
	_state_timer = telegraph
	if state == State.TELEGRAPH_BARRAGE:
		_barrage_centers = [
			_attack_target_x - 112.0,
			_attack_target_x,
			_attack_target_x + 112.0
		]
	if _attack_has_blade:
		var blade_popup := ComicPopupScript.new()
		blade_popup.setup(global_position + Vector2(0.0, -226.0), "BLADE OUT!", Color(1.0, 0.66, 0.18), false, 0.58)
		get_parent().add_child(blade_popup)

func _resolve_current_attack() -> void:
	_attack_motion = -0.35
	match state:
		State.TELEGRAPH_SWEEP:
			state = State.SWEEP
			_state_timer = 0.30
			_damage_sweep()
		State.TELEGRAPH_SLAM:
			state = State.SLAM
			_state_timer = 0.30
			_strike_ground_zone(_attack_target_x, 148.0, 22 if not _phase_two else 27)
		State.TELEGRAPH_JAB:
			state = State.JAB
			_state_timer = 0.26
			_damage_jab()

func _damage_sweep() -> void:
	if not _player_is_grounded():
		return
	var dx := target_player.global_position.x - global_position.x
	if absf(dx) <= 330.0:
		var base_damage := 18 if not _phase_two else 22
		_damage_player(_attack_damage(base_damage), Vector2(signf(dx) * 410.0, -315.0))

func _damage_jab() -> void:
	if not is_instance_valid(target_player):
		return
	var dx := (target_player.global_position.x - global_position.x) * float(facing)
	var dy := absf(target_player.global_position.y - global_position.y)
	if dx >= -25.0 and dx <= 420.0 and dy <= 150.0:
		var base_damage := 18 if not _phase_two else 22
		_damage_player(_attack_damage(base_damage), Vector2(float(facing) * 500.0, -205.0))

func _strike_ground_zone(center_x: float, radius: float, damage: int) -> void:
	if not _player_is_grounded():
		return
	if absf(target_player.global_position.x - center_x) <= radius:
		var push := signf(target_player.global_position.x - center_x)
		if is_zero_approx(push):
			push = float(facing)
		_damage_player(_attack_damage(damage), Vector2(push * 360.0, -370.0))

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
	_state_timer = 1.22 if not _phase_two else 0.98
	_exposed_timer = _state_timer
	_attack_has_blade = false
	_attack_motion = 0.0
	var popup := ComicPopupScript.new()
	popup.setup(global_position + Vector2(0, -214), "OPEN!", Color(0.45, 1.0, 0.75), false, 0.62)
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
	var ink := Color(0.018, 0.022, 0.035)
	var steel_dark := Color(0.20, 0.24, 0.29)
	var steel := Color(0.49, 0.56, 0.63)
	var steel_light := Color(0.82, 0.88, 0.92)
	var leather := Color(0.22, 0.105, 0.055)
	var leather_mid := Color(0.38, 0.19, 0.105)
	var leather_light := Color(0.58, 0.33, 0.19)
	var shirt := Color(0.075, 0.085, 0.105)
	var skin := Color(0.78, 0.57, 0.43)
	var hair := Color(0.62, 0.65, 0.66)
	var body_bob := sin(_anim_time * 6.8) * 3.0 if state == State.APPROACH and absf(velocity.x) > 8.0 else sin(_anim_time * 2.5) * 1.2

	# Red comic telegraphs stay on the floor, separate from the mechanical limbs.
	if state == State.TELEGRAPH_SWEEP:
		draw_rect(Rect2(-326.0, -11.0, 652.0, 17.0), Color(1.0, 0.16, 0.12, 0.20))
		draw_line(Vector2(-326.0, -11.0), Vector2(326.0, -11.0), Color(1.0, 0.28, 0.18, 0.9), 4.0)
		draw_line(Vector2(-326.0, 6.0), Vector2(326.0, 6.0), Color(1.0, 0.28, 0.18, 0.9), 3.0)
	elif state == State.TELEGRAPH_SLAM:
		var local_x := _attack_target_x - global_position.x
		draw_circle(Vector2(local_x, -3.0), 148.0, Color(1.0, 0.18, 0.12, 0.16))
		draw_arc(Vector2(local_x, -3.0), 148.0, 0.0, TAU, 42, Color(1.0, 0.28, 0.16, 0.95), 4.0)
		draw_circle(Vector2(local_x, -3.0), 12.0, Color(1.0, 0.35, 0.16, 0.65))
	elif state == State.TELEGRAPH_JAB:
		var local_x := _attack_target_x - global_position.x
		draw_line(Vector2(0.0, -84.0), Vector2(local_x, -84.0), Color(1.0, 0.18, 0.12, 0.26), 30.0)
		draw_line(Vector2(0.0, -84.0), Vector2(local_x, -84.0), Color(1.0, 0.33, 0.2, 0.95), 4.0)
	elif state == State.TELEGRAPH_BARRAGE:
		for center_x in _barrage_centers:
			var local_x := center_x - global_position.x
			draw_circle(Vector2(local_x, -2.0), 78.0, Color(1.0, 0.17, 0.1, 0.16))
			draw_arc(Vector2(local_x, -2.0), 78.0, 0.0, TAU, 28, Color(1.0, 0.3, 0.18, 0.95), 4.0)

	# Fixed bilateral layout: two segmented arms on the left and two on the right.
	# Their attachments never mirror when Octavius turns toward the hero.
	var active_tentacle := _current_attack_tentacle()
	for i in range(TENTACLE_ROOTS.size()):
		var side := float(_tentacle_side(i))
		var pair_index := i % 2
		var phase := _anim_time * 4.7 + float(pair_index) * PI + (0.0 if side < 0.0 else 1.05)
		var gait := sin(phase)
		var root := TENTACLE_ROOTS[i] + Vector2(0.0, body_bob * 0.55)
		var elbow_a: Vector2
		var elbow_b: Vector2
		var tip: Vector2

		if pair_index == 0:
			# Upper arm: lifted and arched outward behind the shoulders.
			elbow_a = Vector2(side * (76.0 + cos(phase) * 10.0), -166.0 + gait * 9.0 + body_bob * 0.45)
			elbow_b = Vector2(side * (139.0 + sin(phase * 0.72) * 13.0), -147.0 + cos(phase) * 15.0)
			tip = Vector2(side * (190.0 + cos(phase * 0.85) * 17.0), -103.0 + gait * 16.0)
		else:
			# Lower arm alternates its ground contact, making the boss crawl on the tentacles.
			var foot_lift := maxf(0.0, gait) * 25.0
			elbow_a = Vector2(side * (78.0 + cos(phase) * 12.0), -93.0 + gait * 12.0 + body_bob * 0.4)
			elbow_b = Vector2(side * (146.0 + sin(phase * 0.8) * 15.0), -43.0 + cos(phase) * 12.0)
			tip = Vector2(side * (199.0 + cos(phase) * 20.0), -7.0 - foot_lift)

		var blade_amount := 0.0
		if i == active_tentacle:
			var extend := maxf(0.0, _attack_motion)
			var recoil := maxf(0.0, -_attack_motion)
			var player_distance := clampf(absf(_attack_target_x - global_position.x), 132.0, 410.0)
			var strike_y := -50.0
			if state in [State.SLAM, State.BARRAGE]:
				strike_y = -7.0
			elif state == State.JAB:
				strike_y = -80.0
			elbow_a.x = side * (absf(elbow_a.x) + extend * 24.0 - recoil * 8.0)
			elbow_b.x = side * lerpf(absf(elbow_b.x) + recoil * 10.0, maxf(72.0, player_distance - 58.0), extend)
			tip.x = side * lerpf(absf(tip.x) + recoil * 40.0, player_distance, extend)
			tip.y = lerpf(tip.y - recoil * 18.0, strike_y, extend)
			blade_amount = _blade_deploy

		_draw_tentacle(root, elbow_a, elbow_b, tip, side, steel_dark, steel, steel_light, ink, blade_amount)

	# Human figure suspended above the roof by the lower mechanical supports.
	var leg_left := Vector2(-13.0, -70.0 + body_bob)
	var leg_right := Vector2(13.0, -70.0 + body_bob)
	_draw_segment(Vector2(-12.0, -91.0 + body_bob), leg_left + Vector2(-4.0, 17.0), shirt, ink, 12.0)
	_draw_segment(leg_left + Vector2(-4.0, 17.0), leg_left + Vector2(-9.0, 36.0), leather, ink, 10.0)
	_draw_segment(Vector2(12.0, -91.0 + body_bob), leg_right + Vector2(4.0, 17.0), shirt, ink, 12.0)
	_draw_segment(leg_right + Vector2(4.0, 17.0), leg_right + Vector2(10.0, 36.0), leather, ink, 10.0)
	draw_rect(Rect2(-26.0, -37.0 + body_bob, 23.0, 8.0), ink, true)
	draw_rect(Rect2(4.0, -37.0 + body_bob, 23.0, 8.0), ink, true)

	# Long dark-brown leather trench coat, angular lapels and inked seams.
	var coat := PackedVector2Array([
		Vector2(-25.0, -158.0 + body_bob),
		Vector2(-17.0, -168.0 + body_bob),
		Vector2(17.0, -168.0 + body_bob),
		Vector2(27.0, -158.0 + body_bob),
		Vector2(39.0, -82.0 + body_bob),
		Vector2(53.0, -49.0 + body_bob),
		Vector2(23.0, -45.0 + body_bob),
		Vector2(4.0, -57.0 + body_bob),
		Vector2(-5.0, -57.0 + body_bob),
		Vector2(-24.0, -45.0 + body_bob),
		Vector2(-54.0, -49.0 + body_bob),
		Vector2(-38.0, -82.0 + body_bob)
	])
	draw_polygon(coat, PackedColorArray([leather]))
	draw_polyline(PackedVector2Array([coat[0], coat[1], coat[2], coat[3], coat[4], coat[5], coat[6], coat[7], coat[8], coat[9], coat[10], coat[11], coat[0]]), ink, 4.2)
	draw_polygon(PackedVector2Array([
		Vector2(-8.0, -157.0 + body_bob), Vector2(8.0, -157.0 + body_bob),
		Vector2(17.0, -67.0 + body_bob), Vector2(-17.0, -67.0 + body_bob)
	]), PackedColorArray([shirt]))
	draw_polygon(PackedVector2Array([
		Vector2(-22.0, -157.0 + body_bob), Vector2(-7.0, -145.0 + body_bob),
		Vector2(-2.0, -116.0 + body_bob), Vector2(-17.0, -132.0 + body_bob)
	]), PackedColorArray([leather_mid]))
	draw_polygon(PackedVector2Array([
		Vector2(22.0, -157.0 + body_bob), Vector2(7.0, -145.0 + body_bob),
		Vector2(2.0, -116.0 + body_bob), Vector2(17.0, -132.0 + body_bob)
	]), PackedColorArray([leather_light]))
	draw_line(Vector2(-23.0, -152.0 + body_bob), Vector2(-34.0, -91.0 + body_bob), leather_light, 3.0)
	draw_line(Vector2(23.0, -152.0 + body_bob), Vector2(34.0, -91.0 + body_bob), leather_mid, 3.0)
	draw_line(Vector2(0.0, -143.0 + body_bob), Vector2(0.0, -76.0 + body_bob), Color(0.22, 0.18, 0.15), 2.2)
	for button_y in [-129.0, -110.0, -91.0]:
		draw_circle(Vector2(0.0, button_y + body_bob), 2.2, Color(0.78, 0.62, 0.36))
	draw_line(Vector2(-48.0, -55.0 + body_bob), Vector2(-27.0, -52.0 + body_bob), leather_light, 2.2)
	draw_line(Vector2(26.0, -52.0 + body_bob), Vector2(47.0, -55.0 + body_bob), leather_mid, 2.2)

	# Human arms remain visually distinct from the four mechanical appendages.
	var shoulder_left := Vector2(-24.0, -146.0 + body_bob)
	var shoulder_right := Vector2(24.0, -146.0 + body_bob)
	var arm_swing := sin(_anim_time * 5.0) * 5.0 if absf(velocity.x) > 8.0 else 0.0
	_draw_segment(shoulder_left, shoulder_left + Vector2(-11.0, 28.0 + arm_swing), leather_mid, ink, 12.0)
	_draw_segment(shoulder_left + Vector2(-11.0, 28.0 + arm_swing), shoulder_left + Vector2(-7.0, 49.0 + arm_swing), leather, ink, 9.0)
	_draw_segment(shoulder_right, shoulder_right + Vector2(11.0, 28.0 - arm_swing), leather_light, ink, 12.0)
	_draw_segment(shoulder_right + Vector2(11.0, 28.0 - arm_swing), shoulder_right + Vector2(7.0, 49.0 - arm_swing), leather_mid, ink, 9.0)
	draw_circle(shoulder_left + Vector2(-7.0, 49.0 + arm_swing), 4.5, ink)
	draw_circle(shoulder_right + Vector2(7.0, 49.0 - arm_swing), 4.5, ink)

	# Older face, swept grey hair and the unmistakable dark sunglasses.
	draw_rect(Rect2(-7.0, -174.0 + body_bob, 14.0, 16.0), skin, true)
	var head := Vector2(0.0, -187.0 + body_bob)
	_draw_oval(head, 19.0, 22.0, skin, ink, 3.0)
	draw_polygon(PackedVector2Array([
		Vector2(-20.0, -191.0 + body_bob),
		Vector2(-18.0, -207.0 + body_bob),
		Vector2(-8.0, -216.0 + body_bob),
		Vector2(2.0, -211.0 + body_bob),
		Vector2(11.0, -215.0 + body_bob),
		Vector2(21.0, -198.0 + body_bob),
		Vector2(14.0, -201.0 + body_bob),
		Vector2(5.0, -204.0 + body_bob),
		Vector2(-5.0, -199.0 + body_bob)
	]), PackedColorArray([hair]))
	draw_polyline(PackedVector2Array([
		Vector2(-20.0, -191.0 + body_bob), Vector2(-18.0, -207.0 + body_bob),
		Vector2(-8.0, -216.0 + body_bob), Vector2(2.0, -211.0 + body_bob),
		Vector2(11.0, -215.0 + body_bob), Vector2(21.0, -198.0 + body_bob)
	]), ink, 2.8)
	draw_line(Vector2(-15.0, -194.0 + body_bob), Vector2(-6.0, -198.0 + body_bob), steel_light, 2.0)
	draw_line(Vector2(2.0, -199.0 + body_bob), Vector2(12.0, -202.0 + body_bob), steel_light, 2.0)
	draw_rect(Rect2(-17.0, -193.0 + body_bob, 14.0, 9.0), ink, true)
	draw_rect(Rect2(3.0, -193.0 + body_bob, 14.0, 9.0), ink, true)
	draw_rect(Rect2(-15.0, -191.0 + body_bob, 10.0, 5.0), Color(0.055, 0.07, 0.085), true)
	draw_rect(Rect2(5.0, -191.0 + body_bob, 10.0, 5.0), Color(0.055, 0.07, 0.085), true)
	draw_line(Vector2(-3.0, -189.0 + body_bob), Vector2(3.0, -189.0 + body_bob), steel_light, 2.0)
	draw_line(Vector2(-2.0, -182.0 + body_bob), Vector2(1.0, -176.0 + body_bob), skin.darkened(0.24), 1.8)
	draw_line(Vector2(-10.0, -171.0 + body_bob), Vector2(-3.0, -168.0 + body_bob), Color(0.25, 0.13, 0.1), 2.8)
	draw_line(Vector2(3.0, -168.0 + body_bob), Vector2(10.0, -171.0 + body_bob), Color(0.25, 0.13, 0.1), 2.8)
	draw_line(Vector2(-8.0, -166.0 + body_bob), Vector2(8.0, -166.0 + body_bob), ink, 2.2)

	if _hit_flash > 0.0:
		draw_circle(Vector2(0.0, -118.0 + body_bob), 58.0, Color(0.55, 0.95, 1.0, 0.20))
	if _web_timer > 0.0:
		for i in range(5):
			var y := -158.0 + float(i) * 23.0 + body_bob
			draw_line(Vector2(-55.0, y), Vector2(55.0, y + 12.0), Color.WHITE, 2.4)
			draw_line(Vector2(-55.0, y + 12.0), Vector2(55.0, y), Color.WHITE, 2.0)


func _is_telegraph_state() -> bool:
	return state in [
		State.TELEGRAPH_SWEEP,
		State.TELEGRAPH_SLAM,
		State.TELEGRAPH_JAB,
		State.TELEGRAPH_BARRAGE
	]


func _is_active_attack_state() -> bool:
	return state in [State.SWEEP, State.SLAM, State.JAB, State.BARRAGE]


func _tentacle_side(index: int) -> int:
	return -1 if index < 2 else 1


func _current_attack_tentacle() -> int:
	var side_base := 2 if facing > 0 else 0
	if state == State.BARRAGE:
		return side_base + ((_attack_tentacle % 2 + _barrage_step) % 2)
	return _attack_tentacle


func _attack_damage(base_damage: int) -> int:
	return roundi(float(base_damage) * (1.55 if _attack_has_blade else 1.0))


func _draw_tentacle(
	root: Vector2,
	elbow_a: Vector2,
	elbow_b: Vector2,
	tip: Vector2,
	side: float,
	metal_dark: Color,
	metal: Color,
	highlight: Color,
	ink: Color,
	blade_amount: float
) -> void:
	_draw_metal_segment(root, elbow_a, metal, highlight, ink, 17.0)
	_draw_ribbing(root, elbow_a, 17.0, ink, highlight)
	_draw_joint(elbow_a, metal_dark, metal, highlight, ink, 10.5)
	_draw_metal_segment(elbow_a, elbow_b, metal, highlight, ink, 14.0)
	_draw_ribbing(elbow_a, elbow_b, 14.0, ink, highlight)
	_draw_joint(elbow_b, metal_dark, metal, highlight, ink, 9.5)
	_draw_metal_segment(elbow_b, tip, metal, highlight, ink, 11.0)
	_draw_ribbing(elbow_b, tip, 11.0, ink, highlight)
	_draw_joint(tip, metal_dark, metal, highlight, ink, 8.0)

	var claw_upper := tip + Vector2(side * 20.0, -13.0)
	var claw_lower := tip + Vector2(side * 20.0, 13.0)
	_draw_metal_segment(tip, claw_upper, highlight, ink, 4.8)
	_draw_metal_segment(tip, claw_lower, highlight, ink, 4.8)
	draw_circle(tip, 4.0, metal_dark)

	# A narrow blade slides out of the selected claw and retracts in recovery.
	if blade_amount > 0.01:
		var blade_start := tip + Vector2(side * 8.0, 0.0)
		var blade_end := tip + Vector2(side * (22.0 + 65.0 * blade_amount), -2.0)
		var blade_root_upper := blade_start + Vector2(0.0, -5.0 * blade_amount)
		var blade_root_lower := blade_start + Vector2(0.0, 5.0 * blade_amount)
		draw_polygon(PackedVector2Array([blade_root_upper, blade_end, blade_root_lower]), PackedColorArray([Color(0.82, 0.88, 0.92)]))
		draw_polyline(PackedVector2Array([blade_root_upper, blade_end, blade_root_lower]), ink, 3.0)
		draw_line(blade_start, blade_end, Color(0.96, 0.99, 1.0), 1.6)


func _draw_metal_segment(a: Vector2, b: Vector2, col: Color, highlight: Color, ink: Color, width: float) -> void:
	draw_line(a, b, ink, width + 6.0)
	draw_line(a, b, col, width)
	draw_line(a + Vector2(0.0, -2.0), b + Vector2(0.0, -2.0), highlight, maxf(1.4, width * 0.16))


func _draw_ribbing(a: Vector2, b: Vector2, width: float, ink: Color, highlight: Color) -> void:
	var delta := b - a
	if delta.length() < 12.0:
		return
	var normal := Vector2(-delta.y, delta.x).normalized()
	for i in range(1, 5):
		var point := a.lerp(b, float(i) / 5.0)
		draw_line(point - normal * width * 0.34, point + normal * width * 0.34, ink, 2.8)
		draw_line(point - normal * width * 0.23 + Vector2(0.0, -1.0), point + normal * width * 0.23 + Vector2(0.0, -1.0), highlight.darkened(0.2), 1.0)


func _draw_joint(center: Vector2, dark_col: Color, metal: Color, highlight: Color, ink: Color, radius: float) -> void:
	draw_circle(center, radius + 3.0, ink)
	draw_circle(center, radius, dark_col)
	draw_circle(center, radius * 0.64, metal)
	draw_arc(center, radius * 0.7, PI * 1.05, PI * 1.9, 14, highlight, 2.0)
	draw_circle(center, 2.2, highlight)


func _draw_segment(a: Vector2, b: Vector2, col: Color, ink: Color, width: float) -> void:
	draw_line(a, b, ink, width + 5.0)
	draw_line(a, b, col, width)
	draw_line(a + Vector2(0.0, -2.0), b + Vector2(0.0, -2.0), col.lightened(0.22), maxf(1.5, width * 0.16))


func _draw_oval(center: Vector2, radius_x: float, radius_y: float, fill: Color, outline: Color, outline_width: float) -> void:
	var points := PackedVector2Array()
	for i in range(24):
		var angle := float(i) * TAU / 24.0
		points.append(center + Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
	draw_polygon(points, PackedColorArray([fill]))
	points.append(points[0])
	draw_polyline(points, outline, outline_width)

func _is_telegraph_state() -> bool:
	return state in [
		State.TELEGRAPH_SWEEP,
		State.TELEGRAPH_SLAM,
		State.TELEGRAPH_JAB,
		State.TELEGRAPH_BARRAGE
	]


func _is_active_attack_state() -> bool:
	return state in [State.SWEEP, State.SLAM, State.JAB, State.BARRAGE]


func _tentacle_side(index: int) -> int:
	return -1 if index < 2 else 1


func _current_attack_tentacle() -> int:
	var side_base := 2 if facing > 0 else 0
	if state == State.BARRAGE:
		return side_base + ((_attack_tentacle % 2 + _barrage_step) % 2)
	return _attack_tentacle


func _attack_damage(base_damage: int) -> int:
	return roundi(float(base_damage) * (1.55 if _attack_has_blade else 1.0))


func _draw_tentacle(
	root: Vector2,
	elbow_a: Vector2,
	elbow_b: Vector2,
	tip: Vector2,
	side: float,
	metal_dark: Color,
	metal: Color,
	highlight: Color,
	ink: Color,
	blade_amount: float
) -> void:
	_draw_metal_segment(root, elbow_a, metal, highlight, ink, 17.0)
	_draw_ribbing(root, elbow_a, 17.0, ink, highlight)
	_draw_joint(elbow_a, metal_dark, metal, highlight, ink, 10.5)
	_draw_metal_segment(elbow_a, elbow_b, metal, highlight, ink, 14.0)
	_draw_ribbing(elbow_a, elbow_b, 14.0, ink, highlight)
	_draw_joint(elbow_b, metal_dark, metal, highlight, ink, 9.5)
	_draw_metal_segment(elbow_b, tip, metal, highlight, ink, 11.0)
	_draw_ribbing(elbow_b, tip, 11.0, ink, highlight)
	_draw_joint(tip, metal_dark, metal, highlight, ink, 8.0)

	var claw_upper := tip + Vector2(side * 20.0, -13.0)
	var claw_lower := tip + Vector2(side * 20.0, 13.0)
	_draw_metal_segment(tip, claw_upper, highlight, ink, 4.8)
	_draw_metal_segment(tip, claw_lower, highlight, ink, 4.8)
	draw_circle(tip, 4.0, metal_dark)

	# A narrow blade slides out of the selected claw and retracts in recovery.
	if blade_amount > 0.01:
		var blade_start := tip + Vector2(side * 8.0, 0.0)
		var blade_end := tip + Vector2(side * (22.0 + 65.0 * blade_amount), -2.0)
		var blade_root_upper := blade_start + Vector2(0.0, -5.0 * blade_amount)
		var blade_root_lower := blade_start + Vector2(0.0, 5.0 * blade_amount)
		draw_polygon(PackedVector2Array([blade_root_upper, blade_end, blade_root_lower]), PackedColorArray([Color(0.82, 0.88, 0.92)]))
		draw_polyline(PackedVector2Array([blade_root_upper, blade_end, blade_root_lower]), ink, 3.0)
		draw_line(blade_start, blade_end, Color(0.96, 0.99, 1.0), 1.6)


func _draw_metal_segment(a: Vector2, b: Vector2, col: Color, highlight: Color, ink: Color, width: float) -> void:
	draw_line(a, b, ink, width + 6.0)
	draw_line(a, b, col, width)
	draw_line(a + Vector2(0.0, -2.0), b + Vector2(0.0, -2.0), highlight, maxf(1.4, width * 0.16))


func _draw_ribbing(a: Vector2, b: Vector2, width: float, ink: Color, highlight: Color) -> void:
	var delta := b - a
	if delta.length() < 12.0:
		return
	var normal := Vector2(-delta.y, delta.x).normalized()
	for i in range(1, 5):
		var point := a.lerp(b, float(i) / 5.0)
		draw_line(point - normal * width * 0.34, point + normal * width * 0.34, ink, 2.8)
		draw_line(point - normal * width * 0.23 + Vector2(0.0, -1.0), point + normal * width * 0.23 + Vector2(0.0, -1.0), highlight.darkened(0.2), 1.0)


func _draw_joint(center: Vector2, dark_col: Color, metal: Color, highlight: Color, ink: Color, radius: float) -> void:
	draw_circle(center, radius + 3.0, ink)
	draw_circle(center, radius, dark_col)
	draw_circle(center, radius * 0.64, metal)
	draw_arc(center, radius * 0.7, PI * 1.05, PI * 1.9, 14, highlight, 2.0)
	draw_circle(center, 2.2, highlight)


func _draw_segment(a: Vector2, b: Vector2, col: Color, ink: Color, width: float) -> void:
	draw_line(a, b, ink, width + 5.0)
	draw_line(a, b, col, width)
	draw_line(a + Vector2(0.0, -2.0), b + Vector2(0.0, -2.0), col.lightened(0.22), maxf(1.5, width * 0.16))


func _draw_oval(center: Vector2, radius_x: float, radius_y: float, fill: Color, outline: Color, outline_width: float) -> void:
	var points := PackedVector2Array()
	for i in range(24):
		var angle := float(i) * TAU / 24.0
		points.append(center + Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
	draw_polygon(points, PackedColorArray([fill]))
	points.append(points[0])
	draw_polyline(points, outline, outline_width)
