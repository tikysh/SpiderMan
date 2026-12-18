extends CharacterBody2D

signal defeated(enemy: CharacterBody2D)

const ComicPopupScript := preload("res://scripts/comic_popup.gd")
const EnemyVault := preload("res://scripts/enemy_vault.gd")
const EnemyTactics := preload("res://scripts/enemy_tactics.gd")

const GRAVITY := 1950.0
const MOVE_SPEED := 160.0

enum State { CHASE, WINDUP, ATTACK, HURT, WEBBED }

var max_hp: int = 75
var hp: int = 75
var score_value: int = 100
var is_dead: bool = false
var facing: int = -1
var combat_role: String = "melee"

var _state: State = State.CHASE
var _state_timer: float = 0.0
var _web_timer: float = 0.0
var _symbiote_webbed: bool = false
var _attack_cooldown: float = 0.0
var _anim_time: float = 0.0
var _jacket_color: Color = Color(0.45, 0.25, 0.72)
var _variant: int = 0
var _vault_timer: float = 0.0
var _vault_duration: float = 0.68
var _vault_cooldown: float = 0.0
var _vault_start: Vector2 = Vector2.ZERO
var _vault_end: Vector2 = Vector2.ZERO
var _vault_height: float = 120.0
var _shield_broken_timer: float = 0.0

var target_player: Node2D = null
var is_fleeing: bool = false
var _flee_direction: int = 1

const HIT_QUIPS := [
	"Ой, мамочки!",
	"Я просто за пиццей шёл!",
	"Больно же!",
	"Отдай фотик!",
	"Это всё Док Ок!",
]


func _ready() -> void:
	z_index = 14
	add_to_group("enemies")
	var palette := [
		Color(0.48, 0.25, 0.78),
		Color(0.95, 0.48, 0.14),
		Color(0.2, 0.68, 0.42),
	]
	_variant = randi_range(0, palette.size() - 1)
	_jacket_color = palette[_variant]
	queue_redraw()


func start_fleeing_from(target: Node2D, escape_direction: int) -> void:
	target_player = target
	is_fleeing = true
	_flee_direction = 1 if escape_direction >= 0 else -1
	_state = State.CHASE
	_state_timer = 0.0
	queue_redraw()


func is_webbed() -> bool:
	return _web_timer > 0.0


func is_winding_up() -> bool:
	return _state == State.WINDUP


func is_committing_attack() -> bool:
	return _state == State.WINDUP or _state == State.ATTACK


func apply_web(duration: float, symbiote: bool = false) -> void:
	if is_dead:
		return
	_web_timer = maxf(_web_timer, duration)
	_symbiote_webbed = symbiote
	_state = State.WEBBED
	_state_timer = _web_timer
	queue_redraw()


func take_hit(amount: int, knockback: Vector2, _heavy: bool = false) -> void:
	if is_dead:
		return
	var incoming := CombatEvolution.modify_incoming_damage(self, amount)
	if combat_role == "shield" and _shield_broken_timer <= 0.0 and _web_timer <= 0.0:
		var hit_from_front := signf(knockback.x) == -float(facing)
		if _heavy:
			_shield_broken_timer = 1.85
			_spawn_popup(global_position + Vector2(0.0, -150.0), "GUARD BREAK!", Color(1.0, 0.74, 0.18), false, 0.72)
		elif hit_from_front:
			incoming = maxi(1, int(round(float(incoming) * 0.18)))
			_spawn_popup(global_position + Vector2(0.0, -145.0), "CLANG!", Color(0.75, 0.9, 1.0), false, 0.36)
	hp = max(0, hp - incoming)
	CombatEvolution.register_hit(self, incoming, _heavy)
	velocity = knockback
	_state = State.HURT
	_state_timer = 0.28

	if randf() < 0.32 and hp > 0:
		_spawn_popup(global_position + Vector2(0, -134), HIT_QUIPS.pick_random(), Color.WHITE, true, 1.0)

	if hp <= 0:
		_die()


func enter_combat_stagger(duration: float) -> void:
	if is_dead:
		return
	_state = State.HURT
	_state_timer = duration
	velocity = Vector2.ZERO
	if combat_role == "shield":
		_shield_broken_timer = maxf(_shield_broken_timer, duration + 0.7)
	queue_redraw()


func _die() -> void:
	is_dead = true
	_spawn_popup(global_position + Vector2(0, -95), "K.O.!", Color(1.0, 0.3, 0.3), false, 0.85)
	emit_signal("defeated", self)
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.45)
	tw.tween_callback(queue_free)


func _physics_process(delta: float) -> void:
	_anim_time += delta
	_shield_broken_timer = maxf(0.0, _shield_broken_timer - delta)
	if _vault_timer > 0.0 and not is_dead:
		_advance_vault(delta)
		queue_redraw()
		return
	if _vault_cooldown > 0.0:
		_vault_cooldown = maxf(0.0, _vault_cooldown - delta)
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	if is_dead:
		velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
		move_and_slide()
		queue_redraw()
		return

	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty():
		target_player = players[0]

	if _attack_cooldown > 0.0:
		_attack_cooldown -= delta

	if _web_timer > 0.0:
		_web_timer -= delta
		if _web_timer <= 0.0 and _state == State.WEBBED:
			_state = State.CHASE

	match _state:
		State.HURT:
			_state_timer -= delta
			velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
			if _state_timer <= 0.0:
				_state = State.WEBBED if _web_timer > 0.0 else State.CHASE
		State.WEBBED:
			velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)
		State.WINDUP:
			_state_timer -= delta
			velocity.x = move_toward(velocity.x, 0.0, 1600.0 * delta)
			if _state_timer <= 0.0:
				_do_swing()
		State.ATTACK:
			_state_timer -= delta
			velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)
			if _state_timer <= 0.0:
				_state = State.CHASE
		State.CHASE:
			_chase_logic(delta)

	move_and_slide()
	_try_start_vault_from_collision()
	queue_redraw()


func _chase_logic(delta: float) -> void:
	if is_fleeing:
		_flee_logic(delta)
		return
	if not is_instance_valid(target_player) or target_player.is_dead:
		velocity.x = move_toward(velocity.x, 0.0, 800.0 * delta)
		return

	var dx := target_player.global_position.x - global_position.x
	var dy := absf(target_player.global_position.y - global_position.y)
	facing = 1 if dx >= 0.0 else -1
	var hunter := combat_role == "hunter"
	var chase_speed := MOVE_SPEED * (1.38 if hunter else 1.0)
	if _vault_cooldown <= 0.0 and _try_start_vault():
		return

	if _attack_cooldown <= 0.0 and absf(dx) <= 285.0 and not EnemyTactics.can_start_melee_attack(self, target_player, 2):
		var staging_x := EnemyTactics.get_staging_x(self, target_player, 150.0)
		var staging_offset := staging_x - global_position.x
		if absf(staging_offset) > 18.0:
			velocity.x = move_toward(velocity.x, signf(staging_offset) * chase_speed * 0.62, 960.0 * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)
		return

	if absf(dx) <= (76.0 if hunter else 68.0) and dy <= 60.0 and _attack_cooldown <= 0.0:
		_state = State.WINDUP
		_state_timer = 0.38 if hunter else 0.52
		return

	if absf(dx) > 58.0:
		velocity.x = move_toward(velocity.x, facing * chase_speed, 1200.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)



func _flee_logic(delta: float) -> void:
	if not is_instance_valid(target_player) or target_player.is_dead:
		velocity.x = move_toward(velocity.x, 0.0, 800.0 * delta)
		return
	var distance_from_player := global_position.x - target_player.global_position.x
	if absf(distance_from_player) > 10.0:
		_flee_direction = 1 if distance_from_player > 0.0 else -1
	facing = _flee_direction
	velocity.x = move_toward(velocity.x, float(_flee_direction) * MOVE_SPEED * 1.65, 1400.0 * delta)


func _try_start_vault() -> bool:
	var path: Dictionary = EnemyVault.find_vault_path(self, target_player, facing)
	if path.is_empty():
		return false
	_begin_vault(path)
	return true


func _begin_vault(path: Dictionary) -> void:
	_vault_start = path["start"]
	_vault_end = path["end"]
	_vault_duration = clampf(float(path["distance"]) / 320.0, 0.48, 0.94)
	_vault_height = float(path["height"])
	_vault_timer = _vault_duration
	velocity = Vector2.ZERO


func _try_start_vault_from_collision() -> void:
	if is_dead or _vault_timer > 0.0 or _vault_cooldown > 0.0:
		return
	if _state != State.CHASE or not is_instance_valid(target_player):
		return
	for i in range(get_slide_collision_count()):
		var collision := get_slide_collision(i)
		var obstacle := collision.get_collider() as Node2D
		if not EnemyVault.is_supported_obstacle(obstacle):
			continue
		# The collision normal must point back against our current travel direction.
		if collision.get_normal().x * float(facing) > -0.45:
			continue
		var path: Dictionary = EnemyVault.find_vault_path(self, target_player, facing, obstacle)
		if not path.is_empty():
			_begin_vault(path)
			return

func _advance_vault(delta: float) -> void:
	_vault_timer = maxf(0.0, _vault_timer - delta)
	var progress := 1.0 - _vault_timer / _vault_duration
	global_position = _vault_start.lerp(_vault_end, progress)
	global_position.y -= sin(progress * PI) * _vault_height
	if _vault_timer <= 0.0:
		global_position = _vault_end
		_vault_cooldown = 0.58
		_state = State.CHASE


func _do_swing() -> void:
	_state = State.ATTACK
	_state_timer = 0.25
	_attack_cooldown = 1.25
	if is_instance_valid(target_player) and not target_player.is_dead:
		var dist := global_position.distance_to(target_player.global_position)
		if dist <= 84.0:
			target_player.take_damage(12, Vector2(facing * 260.0, -220.0))


func _spawn_popup(pos: Vector2, msg: String, col: Color, speech: bool, dur: float) -> void:
	var p := ComicPopupScript.new()
	p.setup(pos, msg, col, speech, dur)
	get_parent().add_child(p)



func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(0.985, 0.98))
	var f := float(facing)
	var walking := _state == State.CHASE and absf(velocity.x) > 15.0
	var vaulting := _vault_timer > 0.0
	var stride := sin(_anim_time * 10.0) * 9.0 if walking else 0.0
	var bob := absf(sin(_anim_time * 10.0)) * -2.8 if walking else 0.0
	var ink := Color(0.012, 0.015, 0.028)
	var jacket := _jacket_color
	var jacket_shadow := jacket.darkened(0.32)
	var pants := Color(0.13, 0.16, 0.22) if _variant % 2 == 0 else Color(0.24, 0.19, 0.16)
	var skin := Color(0.91, 0.64, 0.47)
	var shirt := Color(0.84, 0.82, 0.72) if _variant % 2 == 0 else Color(0.16, 0.18, 0.22)
	var tuck := sin((1.0 - _vault_timer / maxf(_vault_duration, 0.001)) * PI) if vaulting else 0.0

	var left_knee := Vector2(-12.0 - stride, -18.0 + bob)
	var right_knee := Vector2(12.0 + stride, -19.0 + bob)
	var left_foot := Vector2(-14.0 - stride * 1.7, -1.0)
	var right_foot := Vector2(14.0 + stride * 1.7, -1.0)
	if vaulting:
		left_knee = Vector2(-15.0, -25.0 - tuck * 10.0)
		right_knee = Vector2(15.0, -28.0 - tuck * 9.0)
		left_foot = Vector2(-22.0, -14.0 - tuck * 9.0)
		right_foot = Vector2(21.0, -16.0 - tuck * 8.0)

	_draw_limb(Vector2(-8.0, -39.0 + bob), left_knee, pants, 11.5)
	_draw_limb(left_knee, left_foot, pants.lightened(0.08), 9.0)
	_draw_limb(Vector2(8.0, -39.0 + bob), right_knee, pants, 11.5)
	_draw_limb(right_knee, right_foot, pants.lightened(0.08), 9.0)
	# Shoe toes and sole highlights follow the enemy's actual facing direction.
	var shoe_left := PackedVector2Array([
		left_foot + Vector2(-6.0 * f, -4.0), left_foot + Vector2(9.0 * f, -3.0),
		left_foot + Vector2(12.0 * f, 3.0), left_foot + Vector2(-8.0 * f, 3.0)
	])
	var shoe_right := PackedVector2Array([
		right_foot + Vector2(-6.0 * f, -4.0), right_foot + Vector2(9.0 * f, -3.0),
		right_foot + Vector2(12.0 * f, 3.0), right_foot + Vector2(-8.0 * f, 3.0)
	])
	draw_polygon(shoe_left, PackedColorArray([Color(0.12, 0.13, 0.16)]))
	draw_polyline(PackedVector2Array([shoe_left[0], shoe_left[1], shoe_left[2], shoe_left[3], shoe_left[0]]), ink, 2.0)
	draw_polygon(shoe_right, PackedColorArray([Color(0.12, 0.13, 0.16)]))
	draw_polyline(PackedVector2Array([shoe_right[0], shoe_right[1], shoe_right[2], shoe_right[3], shoe_right[0]]), ink, 2.0)
	draw_line(left_foot + Vector2(-1.0 * f, -1.0), left_foot + Vector2(6.0 * f, -1.0), Color(0.62, 0.63, 0.66), 1.2)
	draw_line(right_foot + Vector2(-1.0 * f, -1.0), right_foot + Vector2(6.0 * f, -1.0), Color(0.62, 0.63, 0.66), 1.2)

	var shoulder_back := Vector2(-12.0 * f, -82.0 + bob)
	var shoulder_front := Vector2(13.0 * f, -82.0 + bob)
	_draw_limb(shoulder_back, shoulder_back + Vector2(-8.0 * f, 16.0), jacket_shadow, 9.0)
	_draw_limb(shoulder_back + Vector2(-8.0 * f, 16.0), shoulder_back + Vector2(-10.0 * f, 30.0), jacket, 7.5)
	var torso := PackedVector2Array([
		Vector2(-13.0, -91.0 + bob), Vector2(13.0, -91.0 + bob),
		Vector2(21.0, -77.0 + bob), Vector2(16.0, -42.0 + bob),
		Vector2(10.0, -37.0 + bob), Vector2(-12.0, -37.0 + bob),
		Vector2(-19.0, -46.0 + bob), Vector2(-20.0, -77.0 + bob)
	])
	draw_polygon(torso, PackedColorArray([jacket]))
	draw_polyline(PackedVector2Array([torso[0], torso[1], torso[2], torso[3], torso[4], torso[5], torso[6], torso[7], torso[0]]), ink, 3.8)
	var shirt_pts := PackedVector2Array([Vector2(-7.0, -87.0 + bob), Vector2(7.0, -87.0 + bob), Vector2(6.0, -45.0 + bob), Vector2(-5.0, -45.0 + bob)])
	draw_polygon(shirt_pts, PackedColorArray([shirt]))
	draw_polygon(PackedVector2Array([Vector2(-14.0, -86.0 + bob), Vector2(-5.0, -75.0 + bob), Vector2(-1.0, -62.0 + bob), Vector2(-10.0, -68.0 + bob)]), PackedColorArray([jacket_shadow]))
	draw_polygon(PackedVector2Array([Vector2(14.0, -86.0 + bob), Vector2(5.0, -75.0 + bob), Vector2(1.0, -62.0 + bob), Vector2(10.0, -68.0 + bob)]), PackedColorArray([jacket.lightened(0.12)]))
	draw_line(Vector2(0.0, -61.0 + bob), Vector2(0.0, -39.0 + bob), ink, 1.8)
	draw_rect(Rect2(-14.0, -58.0 + bob, 8.0, 10.0), jacket_shadow, true)
	draw_rect(Rect2(-14.0, -58.0 + bob, 8.0, 10.0), ink, false, 1.3)
	draw_line(Vector2(8.0, -48.0 + bob), Vector2(15.0, -52.0 + bob), Color(0.85, 0.72, 0.22), 2.0)

	var head := Vector2(0.0, -107.0 + bob)
	_draw_oval(head, 14.5, 17.0, skin, ink, 2.9)
	draw_circle(head + Vector2(-14.0, 0.0), 3.2, skin)
	draw_circle(head + Vector2(14.0, 0.0), 3.2, skin)
	match _variant:
		0:
			draw_arc(head + Vector2(0.0, -4.0), 15.0, PI, TAU, 18, ink, 7.0)
			draw_rect(Rect2(-15.0, -121.0 + bob, 30.0, 5.0), jacket_shadow, true)
			draw_rect(Rect2(-15.0, -121.0 + bob, 30.0, 5.0), ink, false, 1.5)
		1:
			draw_polygon(PackedVector2Array([head + Vector2(-13.0, -5.0), head + Vector2(-10.0, -18.0), head + Vector2(-2.0, -12.0), head + Vector2(4.0, -20.0), head + Vector2(13.0, -4.0)]), PackedColorArray([Color(0.08, 0.07, 0.08)]))
		2:
			draw_arc(head, 15.0, PI, TAU, 18, ink, 8.0)
			draw_rect(Rect2(-13.0, -117.0 + bob, 26.0, 8.0), Color(0.12, 0.13, 0.17), true)
			draw_rect(Rect2(-13.0, -117.0 + bob, 26.0, 8.0), ink, false, 1.5)
		_:
			draw_arc(head + Vector2(0.0, -2.0), 15.0, PI, TAU, 18, Color(0.11, 0.08, 0.07), 6.0)
	draw_line(head + Vector2(-8.0, -3.0), head + Vector2(-2.0, -4.0), ink, 2.0)
	draw_line(head + Vector2(3.0, -4.0), head + Vector2(9.0, -2.0), ink, 2.0)
	_draw_oval(head + Vector2(-5.0 * f, 0.0), 2.6, 1.8, Color.WHITE, ink, 0.8)
	_draw_oval(head + Vector2(4.0 * f, 0.0), 2.6, 1.8, Color.WHITE, ink, 0.8)
	draw_circle(head + Vector2(1.0 * f, 4.0), 1.6, Color(0.62, 0.39, 0.3))
	if _variant == 1 or _variant == 3:
		draw_rect(Rect2(-12.0, -103.0 + bob, 24.0, 8.0), Color(0.57, 0.08, 0.12), true)
		draw_line(Vector2(-12.0, -103.0 + bob), Vector2(12.0, -103.0 + bob), ink, 1.5)
	else:
		draw_line(head + Vector2(-3.0, 8.0), head + Vector2(5.0, 8.0), Color(0.25, 0.12, 0.12), 1.6)

	var elbow := shoulder_front + Vector2(9.0 * f, 15.0)
	var hand := elbow + Vector2(5.0 * f, 13.0)
	if vaulting:
		elbow = shoulder_front + Vector2(12.0 * f, -11.0 - tuck * 3.0)
		hand = elbow + Vector2(13.0 * f, -11.0)
	elif _state == State.ATTACK:
		elbow = shoulder_front + Vector2(18.0 * f, 8.0)
		hand = elbow + Vector2(18.0 * f, -2.0)
	elif _state == State.WINDUP:
		elbow = shoulder_front + Vector2(3.0 * f, -14.0)
		hand = elbow + Vector2(-4.0 * f, -7.0)
	_draw_limb(shoulder_front, elbow, jacket, 9.5)
	_draw_limb(elbow, hand, jacket_shadow, 8.0)
	if combat_role == "shield" and _shield_broken_timer <= 0.0 and _web_timer <= 0.0:
		var shield_center := Vector2(25.0 * f, -67.0 + bob)
		var shield_points := PackedVector2Array([shield_center + Vector2(-4.0 * f, -24.0), shield_center + Vector2(15.0 * f, -18.0), shield_center + Vector2(17.0 * f, 18.0), shield_center + Vector2(-3.0 * f, 25.0)])
		draw_polygon(shield_points, PackedColorArray([Color(0.22, 0.42, 0.58)]))
		draw_polyline(PackedVector2Array([shield_points[0], shield_points[1], shield_points[2], shield_points[3], shield_points[0]]), Color(0.015, 0.025, 0.045), 3.2)
		draw_line(shield_center + Vector2(3.0 * f, -14.0), shield_center + Vector2(3.0 * f, 14.0), Color(0.68, 0.86, 0.96), 2.0)
	draw_circle(hand, 5.5, ink)
	draw_circle(hand, 3.7, Color(0.62, 0.43, 0.31))

	if is_webbed():
		var web_core := Color(0.006, 0.009, 0.016) if _symbiote_webbed else Color.WHITE
		var web_edge := Color(0.36, 0.43, 0.52, 0.9) if _symbiote_webbed else Color(0.012, 0.018, 0.03, 0.9)
		for i in range(5):
			var y_off := -82.0 + float(i) * 11.0
			draw_line(Vector2(-19.0, y_off), Vector2(19.0, y_off + 7.0), web_edge, 3.8)
			draw_line(Vector2(-19.0, y_off), Vector2(19.0, y_off + 7.0), web_core, 2.4)
			draw_line(Vector2(-19.0, y_off + 7.0), Vector2(19.0, y_off), web_edge, 3.2)
			draw_line(Vector2(-19.0, y_off + 7.0), Vector2(19.0, y_off), web_core, 2.0)
	if _state == State.WINDUP:
		draw_circle(Vector2(0.0, -139.0), 10.0, Color(1.0, 0.78, 0.12))
		draw_arc(Vector2(0.0, -139.0), 10.0, 0.0, TAU, 16, ink, 2.4)
		draw_line(Vector2(0.0, -145.0), Vector2(0.0, -136.0), ink, 3.0)
		draw_circle(Vector2(0.0, -132.0), 2.0, ink)
	if not is_dead:
		var ratio := float(hp) / float(max_hp)
		draw_rect(Rect2(-28.0, -132.0, 56.0, 8.0), ink, true)
		draw_rect(Rect2(-26.0, -130.0, 52.0 * ratio, 4.0), Color(0.95, 0.22, 0.22), true)


func _draw_limb(a: Vector2, b: Vector2, col: Color, width: float) -> void:
	draw_line(a, b, Color(0.025, 0.03, 0.05), width + 4.0)
	draw_line(a, b, col, width)


func _draw_oval(center: Vector2, radius_x: float, radius_y: float, fill: Color, outline: Color, outline_width: float) -> void:
	var points := PackedVector2Array()
	for i in range(18):
		var angle := float(i) * TAU / 18.0
		points.append(center + Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
	draw_polygon(points, PackedColorArray([fill]))
	points.append(points[0])
	draw_polyline(points, outline, outline_width)
