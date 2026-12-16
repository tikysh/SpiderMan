extends CharacterBody2D

signal defeated(enemy: CharacterBody2D)

const GRAVITY := 1950.0
const MOVE_SPEED := 112.0
const ComicPopupScript := preload("res://scripts/comic_popup.gd")
const EnemyVault := preload("res://scripts/enemy_vault.gd")
const EnemyTactics := preload("res://scripts/enemy_tactics.gd")
const ThrownBottleScript := preload("res://scripts/thrown_bottle.gd")
const HitBurstScript := preload("res://scripts/hit_burst.gd")

enum State { KEEP_DISTANCE, WINDUP, HURT, WEBBED }

var max_hp: int = 68
var hp: int = 68
var score_value: int = 145
var is_dead: bool = false
var facing: int = -1
var combat_role: String = "ranged"
var target_player: Node2D = null

var _state: State = State.KEEP_DISTANCE
var _state_timer: float = 0.0
var _web_timer: float = 0.0
var _symbiote_webbed: bool = false
var _shoot_cooldown: float = 1.15
var _anim_time: float = 0.0
var _flash_timer: float = 0.0
var _aim_point: Vector2 = Vector2.ZERO
var _vault_timer: float = 0.0
var _vault_duration: float = 0.62
var _vault_cooldown: float = 0.0
var _vault_start: Vector2 = Vector2.ZERO
var _vault_end: Vector2 = Vector2.ZERO
var _vault_height: float = 120.0
var _tech_pulse_flash: float = 0.0

func _ready() -> void:
	z_index = 14
	add_to_group("enemies")
	queue_redraw()


func is_webbed() -> bool:
	return _web_timer > 0.0


func is_winding_up() -> bool:
	return _state == State.WINDUP


func is_committing_attack() -> bool:
	return _state == State.WINDUP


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
	hp = max(0, hp - incoming)
	CombatEvolution.register_hit(self, incoming, _heavy)
	velocity = knockback
	_flash_timer = 0.12
	_state = State.HURT
	_state_timer = 0.28
	if hp <= 0:
		_die()


func enter_combat_stagger(duration: float) -> void:
	if is_dead:
		return
	velocity = Vector2.ZERO
	_state = State.HURT
	_state_timer = duration
	queue_redraw()


func _die() -> void:
	is_dead = true
	SoundFX.play_sfx("boom")
	var burst := HitBurstScript.new()
	burst.setup(global_position + Vector2(0, -38), Color(1.0, 0.48, 0.2), 42.0)
	get_parent().add_child(burst)
	_spawn_popup(global_position + Vector2(0, -94), "K.O.!", Color(1.0, 0.35, 0.25), false, 0.8)
	emit_signal("defeated", self)
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.38)
	tw.tween_callback(queue_free)


func _physics_process(delta: float) -> void:
	_anim_time += delta
	_tech_pulse_flash = maxf(0.0, _tech_pulse_flash - delta)
	if _flash_timer > 0.0:
		_flash_timer -= delta
	if _vault_timer > 0.0 and not is_dead:
		_advance_vault(delta)
		queue_redraw()
		return
	if _vault_cooldown > 0.0:
		_vault_cooldown = maxf(0.0, _vault_cooldown - delta)
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	if is_dead:
		move_and_slide()
		queue_redraw()
		return

	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty():
		target_player = players[0]
	if _shoot_cooldown > 0.0:
		_shoot_cooldown -= delta
	if _web_timer > 0.0:
		_web_timer -= delta
		if _web_timer <= 0.0 and _state == State.WEBBED:
			_state = State.KEEP_DISTANCE

	match _state:
		State.WEBBED:
			velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)
		State.HURT:
			_state_timer -= delta
			velocity.x = move_toward(velocity.x, 0.0, 1000.0 * delta)
			if _state_timer <= 0.0:
				_state = State.WEBBED if _web_timer > 0.0 else State.KEEP_DISTANCE
		State.WINDUP:
			_state_timer -= delta
			velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)
			if is_instance_valid(target_player):
				_aim_point = target_player.global_position + Vector2(0.0, -42.0)
			if _state_timer <= 0.0:
				_throw_bottle()
		State.KEEP_DISTANCE:
			_keep_distance_logic(delta)

	move_and_slide()
	_try_start_vault_from_collision()
	queue_redraw()


func _keep_distance_logic(delta: float) -> void:
	if not is_instance_valid(target_player) or target_player.is_dead:
		velocity.x = move_toward(velocity.x, 0.0, 800.0 * delta)
		return
	var dx := target_player.global_position.x - global_position.x
	facing = 1 if dx >= 0.0 else -1
	if _vault_cooldown <= 0.0 and _try_start_vault():
		return
	var sniper := combat_role == "sniper"
	var desired_range := 620.0 if sniper else 350.0
	var retreat_range := 275.0 if sniper else 205.0
	var role_speed := MOVE_SPEED * (0.78 if sniper else 1.0)
	if absf(dx) > desired_range:
		velocity.x = move_toward(velocity.x, float(facing) * role_speed, 820.0 * delta)
	elif absf(dx) < retreat_range:
		velocity.x = move_toward(velocity.x, -float(facing) * role_speed * 0.82, 900.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 850.0 * delta)
	if absf(dx) <= (720.0 if combat_role == "sniper" else 470.0) and _shoot_cooldown <= 0.0:
		if EnemyTactics.can_start_ranged_attack(self, target_player, 1):
			_state = State.WINDUP
			_state_timer = 1.12 if combat_role == "sniper" else (0.46 if combat_role == "tech" else 0.72)
			_aim_point = target_player.global_position + Vector2(0.0, -42.0)
		else:
			_shoot_cooldown = 0.28


func _throw_bottle() -> void:
	_state = State.KEEP_DISTANCE
	_shoot_cooldown = 2.35
	if combat_role == "tech":
		_support_nearest_ally()
		_shoot_cooldown = 4.2
		return
	if combat_role == "sniper":
		_shoot_cooldown = 2.9
	if not is_instance_valid(target_player) or target_player.is_dead:
		return
	_aim_point = target_player.global_position + Vector2(0.0, -42.0)
	var bottle := ThrownBottleScript.new()
	bottle.setup(global_position + Vector2(float(facing) * 20.0, -58.0), _aim_point, target_player)
	get_parent().add_child(bottle)
	SoundFX.play_sfx("thwip", 0.12)
	_spawn_popup(global_position + Vector2(0.0, -106.0), "CATCH!", Color(1.0, 0.72, 0.2), false, 0.45)


func _support_nearest_ally() -> void:
	var best_ally: Node2D = null
	var best_score := -INF
	for ally in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(ally) or ally == self or bool(ally.get("is_dead")):
			continue
		if global_position.distance_to(ally.global_position) > 420.0:
			continue
		var hp_value := float(ally.get("hp"))
		var max_value := maxf(1.0, float(ally.get("max_hp")))
		var score := 1.0 - hp_value / max_value
		if Time.get_ticks_msec() < int(ally.get_meta("combat_support_until", 0)):
			score -= 0.5
		if score > best_score:
			best_score = score
			best_ally = ally as Node2D
	if is_instance_valid(best_ally):
		CombatEvolution.apply_support(best_ally, 4.2)
		_tech_pulse_flash = 0.55
		_spawn_popup(global_position + Vector2(0.0, -126.0), "TACTICAL LINK!", Color(0.34, 0.94, 1.0), false, 0.85)
		var pulse := HitBurstScript.new()
		pulse.setup(best_ally.global_position + Vector2(0.0, -48.0), Color(0.34, 0.94, 1.0), 40.0)
		get_parent().add_child(pulse)
	else:
		_shoot_cooldown = 0.75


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
	if _state != State.KEEP_DISTANCE or not is_instance_valid(target_player):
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
		_state = State.KEEP_DISTANCE


func _spawn_popup(pos: Vector2, msg: String, col: Color, speech: bool, dur: float) -> void:
	var p := ComicPopupScript.new()
	p.setup(pos, msg, col, speech, dur)
	get_parent().add_child(p)



func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(0.985, 0.98))
	var f := float(facing)
	var walking := _state == State.KEEP_DISTANCE and absf(velocity.x) > 10.0
	var vaulting := _vault_timer > 0.0
	var stride := sin(_anim_time * 9.0) * 7.0 if walking else 0.0
	var bob := absf(sin(_anim_time * 9.0)) * -2.0 if walking else 0.0
	var tuck := sin((1.0 - _vault_timer / maxf(_vault_duration, 0.001)) * PI) if vaulting else 0.0
	var ink := Color(0.012, 0.015, 0.028)
	var hoodie := Color(0.09, 0.15, 0.27) if _flash_timer <= 0.0 else Color.WHITE
	var hoodie_light := hoodie.lightened(0.15)
	var pants := Color(0.1, 0.12, 0.17)
	var skin := Color(0.82, 0.56, 0.42)

	var left_knee := Vector2(-9.0 - stride, -18.0 + bob)
	var right_knee := Vector2(9.0 + stride, -18.0 + bob)
	var left_foot := Vector2(-12.0 - stride * 1.6, 0.0)
	var right_foot := Vector2(12.0 + stride * 1.6, 0.0)
	if vaulting:
		left_knee = Vector2(-14.0, -24.0 - tuck * 10.0)
		right_knee = Vector2(14.0, -26.0 - tuck * 8.0)
		left_foot = Vector2(-20.0, -13.0 - tuck * 8.0)
		right_foot = Vector2(19.0, -14.0 - tuck * 8.0)

	_draw_limb(Vector2(-7.0, -31.0 + bob), left_knee, pants, 10.5, ink)
	_draw_limb(left_knee, left_foot, pants.lightened(0.1), 8.0, ink)
	_draw_limb(Vector2(7.0, -31.0 + bob), right_knee, pants, 10.5, ink)
	_draw_limb(right_knee, right_foot, pants.lightened(0.1), 8.0, ink)
	draw_rect(Rect2(left_foot.x - 7.0, -7.0, 17.0, 7.0), Color(0.055, 0.06, 0.075), true)
	draw_rect(Rect2(left_foot.x - 7.0, -7.0, 17.0, 7.0), ink, false, 1.8)
	draw_rect(Rect2(right_foot.x - 7.0, -7.0, 17.0, 7.0), Color(0.055, 0.06, 0.075), true)
	draw_rect(Rect2(right_foot.x - 7.0, -7.0, 17.0, 7.0), ink, false, 1.8)

	var torso := PackedVector2Array([
		Vector2(-17.0, -82.0 + bob), Vector2(17.0, -82.0 + bob),
		Vector2(21.0, -67.0 + bob), Vector2(17.0, -37.0 + bob),
		Vector2(-17.0, -37.0 + bob), Vector2(-21.0, -67.0 + bob)
	])
	draw_polygon(torso, PackedColorArray([hoodie]))
	draw_polyline(PackedVector2Array([torso[0], torso[1], torso[2], torso[3], torso[4], torso[5], torso[0]]), ink, 3.8)
	draw_line(Vector2(-17.0, -70.0 + bob), Vector2(17.0, -70.0 + bob), hoodie_light, 1.8)
	draw_rect(Rect2(-14.0, -60.0 + bob, 9.0, 10.0), hoodie.darkened(0.22), true)
	draw_rect(Rect2(-14.0, -60.0 + bob, 9.0, 10.0), ink, false, 1.5)
	draw_rect(Rect2(5.0, -60.0 + bob, 9.0, 10.0), hoodie.darkened(0.22), true)
	draw_rect(Rect2(5.0, -60.0 + bob, 9.0, 10.0), ink, false, 1.5)
	draw_line(Vector2(-13.0, -77.0 + bob), Vector2(12.0, -40.0 + bob), ink, 4.5)
	draw_line(Vector2(-12.0, -77.0 + bob), Vector2(11.0, -41.0 + bob), Color(0.49, 0.53, 0.58), 1.5)
	draw_rect(Rect2(7.0, -57.0 + bob, 13.0, 18.0), Color(0.18, 0.2, 0.24), true)
	draw_rect(Rect2(7.0, -57.0 + bob, 13.0, 18.0), ink, false, 1.8)
	if combat_role == "tech":
		draw_rect(Rect2(-23.0, -77.0 + bob, 13.0, 28.0), Color(0.12, 0.35, 0.46), true)
		draw_rect(Rect2(-23.0, -77.0 + bob, 13.0, 28.0), ink, false, 2.2)
		draw_line(Vector2(-20.0, -71.0 + bob), Vector2(-13.0, -71.0 + bob), Color(0.42, 0.94, 1.0), 2.4)
		draw_line(Vector2(-16.5, -75.0 + bob), Vector2(-16.5, -67.0 + bob), Color(0.42, 0.94, 1.0), 2.4)

	var head := Vector2(0.0, -96.0 + bob)
	_draw_oval(head, 18.0, 20.0, ink, ink, 2.0)
	_draw_oval(head + Vector2(0.0, -1.0), 14.5, 17.0, hoodie.darkened(0.1), ink, 1.8)
	_draw_oval(head + Vector2(0.0, -1.0), 11.5, 13.0, skin, ink, 1.9)
	draw_rect(Rect2(-12.0, -94.0 + bob, 24.0, 10.0), Color(0.51, 0.07, 0.12), true)
	draw_rect(Rect2(-12.0, -94.0 + bob, 24.0, 10.0), ink, false, 1.6)
	_draw_oval(head + Vector2(-5.0 * f, -3.0), 2.6, 1.8, Color.WHITE, ink, 0.8)
	_draw_oval(head + Vector2(4.5 * f, -3.0), 2.6, 1.8, Color.WHITE, ink, 0.8)
	draw_line(head + Vector2(-9.0, -7.0), head + Vector2(-2.0, -8.0), ink, 2.0)
	draw_line(head + Vector2(2.0, -8.0), head + Vector2(9.0, -7.0), ink, 2.0)

	var shoulder_back := Vector2(-11.0 * f, -70.0 + bob)
	var shoulder_front := Vector2(11.0 * f, -70.0 + bob)
	_draw_limb(shoulder_back, shoulder_back + Vector2(-7.0 * f, 13.0), hoodie.darkened(0.18), 8.5, ink)
	_draw_limb(shoulder_back + Vector2(-7.0 * f, 13.0), shoulder_back + Vector2(-8.0 * f, 24.0), hoodie_light, 7.0, ink)
	var elbow := shoulder_front + Vector2(7.0 * f, 10.0)
	var hand := elbow + Vector2(7.0 * f, 7.0)
	if vaulting:
		elbow = shoulder_front + Vector2(11.0 * f, -15.0 - tuck * 3.0)
		hand = elbow + Vector2(13.0 * f, -12.0)
	elif _state == State.WINDUP:
		elbow = shoulder_front + Vector2(12.0 * f, -12.0)
		hand = elbow + Vector2(13.0 * f, -12.0)
	_draw_limb(shoulder_front, elbow, hoodie_light, 9.0, ink)
	_draw_limb(elbow, hand, hoodie, 7.5, ink)
	draw_circle(hand, 5.5, ink)
	draw_circle(hand, 3.7, skin.darkened(0.14))

	if _state == State.WINDUP:
		var laser_color := Color(1.0, 0.18, 0.22, 0.78) if combat_role == "sniper" else Color(1.0, 0.35, 0.22, 0.48)
		draw_line(Vector2(20.0 * f, -78.0), to_local(_aim_point), laser_color, 3.0 if combat_role == "sniper" else 2.0)
		if combat_role == "sniper":
			var mark := to_local(_aim_point)
			draw_arc(mark, 17.0, 0.0, TAU, 28, Color(1.0, 0.2, 0.25, 0.88), 2.2)
			draw_line(mark + Vector2(-25.0, 0.0), mark + Vector2(25.0, 0.0), Color(1.0, 0.2, 0.25, 0.76), 1.4)
			draw_line(mark + Vector2(0.0, -25.0), mark + Vector2(0.0, 25.0), Color(1.0, 0.2, 0.25, 0.76), 1.4)
		if combat_role == "tech":
			draw_arc(Vector2(0.0, -126.0), 13.0 + _tech_pulse_flash * 16.0, 0.0, TAU, 26, Color(0.32, 0.9, 1.0, 0.62), 2.0)
		draw_circle(Vector2(0.0, -126.0), 8.0, Color(1.0, 0.72, 0.2))
		draw_arc(Vector2(0.0, -126.0), 8.0, 0.0, TAU, 16, ink, 2.0)
		draw_line(Vector2(0.0, -131.0), Vector2(0.0, -124.0), ink, 2.3)
	var bottle_pos := hand + Vector2(5.0 * f, -7.0)
	draw_circle(bottle_pos, 7.0, ink)
	draw_rect(Rect2(bottle_pos.x - 4.5, bottle_pos.y - 11.0, 9.0, 18.0), Color(0.19, 0.48, 0.28), true)
	draw_rect(Rect2(bottle_pos.x - 4.5, bottle_pos.y - 11.0, 9.0, 18.0), ink, false, 1.5)
	draw_rect(Rect2(bottle_pos.x - 2.0, bottle_pos.y - 15.0, 4.0, 5.0), Color(0.76, 0.68, 0.45), true)

	if is_webbed():
		var web_core := Color(0.006, 0.009, 0.016) if _symbiote_webbed else Color.WHITE
		var web_edge := Color(0.36, 0.43, 0.52, 0.9) if _symbiote_webbed else Color(0.012, 0.018, 0.03, 0.9)
		for i in range(5):
			var y_off := -74.0 + float(i) * 10.0
			draw_line(Vector2(-20.0, y_off), Vector2(20.0, y_off + 7.0), web_edge, 3.4)
			draw_line(Vector2(-20.0, y_off), Vector2(20.0, y_off + 7.0), web_core, 2.1)
			draw_line(Vector2(-20.0, y_off + 7.0), Vector2(20.0, y_off), web_edge, 3.0)
			draw_line(Vector2(-20.0, y_off + 7.0), Vector2(20.0, y_off), web_core, 1.9)

	if not is_dead and hp < max_hp:
		var ratio := float(hp) / float(max_hp)
		draw_rect(Rect2(-25.0, -119.0, 50.0, 7.0), ink, true)
		draw_rect(Rect2(-23.0, -117.0, 46.0 * ratio, 3.0), Color(0.95, 0.2, 0.22), true)


func _draw_limb(a: Vector2, b: Vector2, col: Color, width: float, ink: Color) -> void:
	draw_line(a, b, ink, width + 3.0)
	draw_line(a, b, col, width)


func _draw_oval(center: Vector2, radius_x: float, radius_y: float, fill: Color, outline: Color, outline_width: float) -> void:
	var points := PackedVector2Array()
	for i in range(18):
		var angle := float(i) * TAU / 18.0
		points.append(center + Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
	draw_polygon(points, PackedColorArray([fill]))
	points.append(points[0])
	draw_polyline(points, outline, outline_width)
