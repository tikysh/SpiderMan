extends CharacterBody2D

signal defeated(enemy: CharacterBody2D)

const ComicPopupScript := preload("res://scripts/comic_popup.gd")
const EnemyVault := preload("res://scripts/enemy_vault.gd")
const EnemyTactics := preload("res://scripts/enemy_tactics.gd")

const GRAVITY := 1950.0
const MOVE_SPEED := 115.0

enum State { CHASE, WINDUP, ATTACK, HURT, WEBBED }

var max_hp: int = 160
var hp: int = 160
var score_value: int = 250
var is_dead: bool = false
var facing: int = -1
var combat_role: String = "heavy"

var _state: State = State.CHASE
var _state_timer: float = 0.0
var _web_timer: float = 0.0
var _symbiote_webbed: bool = false
var _attack_cooldown: float = 0.0
var _anim_time: float = 0.0
var _flash_timer: float = 0.0
var _vault_timer: float = 0.0
var _vault_duration: float = 0.78
var _vault_cooldown: float = 0.0
var _vault_start: Vector2 = Vector2.ZERO
var _vault_end: Vector2 = Vector2.ZERO
var _vault_height: float = 120.0

var target_player: Node2D = null

const QUIPS := [
	"ЩЕКОТНО!",
	"ЩА РАЗДАВЛЮ!",
	"МЕНЯ НЕ ОСТАНОВИТЬ!",
]


func _ready() -> void:
	z_index = 14
	add_to_group("enemies")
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
	_web_timer = maxf(_web_timer, duration * 0.8)
	_symbiote_webbed = symbiote
	_state = State.WEBBED
	_state_timer = _web_timer
	queue_redraw()


func take_hit(amount: int, knockback: Vector2, heavy: bool = false) -> void:
	if is_dead:
		return
	var incoming := CombatEvolution.modify_incoming_damage(self, amount)
	hp = max(0, hp - incoming)
	CombatEvolution.register_hit(self, incoming, heavy)
	_flash_timer = 0.12

	if heavy or is_webbed():
		velocity = knockback * 0.75
		_state = State.HURT
		_state_timer = 0.32
		if heavy and not is_webbed() and hp > 0:
			_spawn_popup(global_position + Vector2(0, -138), "ARMOR BREAK!", Color(1.0, 0.7, 0.2), false, 0.65)
	else:
		# Super armor against light hits
		velocity.x += knockback.x * 0.12
		if randf() < 0.28 and hp > 0:
			_spawn_popup(global_position + Vector2(0, -148), QUIPS.pick_random(), Color.WHITE, true, 0.95)

	if hp <= 0:
		_die()


func enter_combat_stagger(duration: float) -> void:
	if is_dead:
		return
	velocity = Vector2.ZERO
	_state = State.HURT
	_state_timer = duration
	_flash_timer = maxf(_flash_timer, 0.16)
	queue_redraw()


func _die() -> void:
	is_dead = true
	_spawn_popup(global_position + Vector2(0, -110), "TIMBER!", Color(1.0, 0.35, 0.25), false, 0.9)
	emit_signal("defeated", self)
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.45)
	tw.tween_callback(queue_free)


func _physics_process(delta: float) -> void:
	_anim_time += delta
	if _vault_timer > 0.0 and not is_dead:
		_advance_vault(delta)
		queue_redraw()
		return
	if _vault_cooldown > 0.0:
		_vault_cooldown = maxf(0.0, _vault_cooldown - delta)
	if _flash_timer > 0.0:
		_flash_timer -= delta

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
				_do_smash()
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
	if not is_instance_valid(target_player) or target_player.is_dead:
		velocity.x = move_toward(velocity.x, 0.0, 800.0 * delta)
		return

	var dx := target_player.global_position.x - global_position.x
	var dy := absf(target_player.global_position.y - global_position.y)
	facing = 1 if dx >= 0.0 else -1
	if _vault_cooldown <= 0.0 and _try_start_vault():
		return

	if _attack_cooldown <= 0.0 and absf(dx) <= 285.0 and not EnemyTactics.can_start_melee_attack(self, target_player, 2):
		var staging_x := EnemyTactics.get_staging_x(self, target_player, 176.0)
		var staging_offset := staging_x - global_position.x
		if absf(staging_offset) > 18.0:
			velocity.x = move_toward(velocity.x, signf(staging_offset) * MOVE_SPEED * 0.54, 780.0 * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, 1100.0 * delta)
		return

	if absf(dx) <= 84.0 and dy <= 70.0 and _attack_cooldown <= 0.0:
		_state = State.WINDUP
		_state_timer = 0.68
		return

	if absf(dx) > 72.0:
		velocity.x = move_toward(velocity.x, facing * MOVE_SPEED, 900.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)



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
		_vault_cooldown = 0.7
		_state = State.CHASE


func _do_smash() -> void:
	_state = State.ATTACK
	_state_timer = 0.3
	_attack_cooldown = 1.6
	SoundFX.play_sfx("heavy")
	if is_instance_valid(target_player) and not target_player.is_dead:
		var dist := global_position.distance_to(target_player.global_position)
		if dist <= 104.0:
			target_player.take_damage(18, Vector2(facing * 360.0, -280.0))


func _spawn_popup(pos: Vector2, msg: String, col: Color, speech: bool, dur: float) -> void:
	var p := ComicPopupScript.new()
	p.setup(pos, msg, col, speech, dur)
	get_parent().add_child(p)



func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(0.985, 0.98))
	var f := float(facing)
	var walking := _state == State.CHASE and absf(velocity.x) > 10.0
	var vaulting := _vault_timer > 0.0
	var stride := sin(_anim_time * 8.0) * 8.0 if walking else 0.0
	var bob := absf(sin(_anim_time * 8.0)) * -2.5 if walking else 0.0
	var tuck := sin((1.0 - _vault_timer / maxf(_vault_duration, 0.001)) * PI) if vaulting else 0.0
	var ink := Color(0.012, 0.015, 0.028)
	var skin := Color(0.78, 0.48, 0.34) if _flash_timer <= 0.0 else Color.WHITE
	var skin_shadow := skin.darkened(0.23)
	var vest := Color(0.14, 0.16, 0.2) if _flash_timer <= 0.0 else Color.WHITE
	var vest_trim := Color(0.62, 0.11, 0.12)
	var pants := Color(0.11, 0.13, 0.17)

	var left_knee := Vector2(-16.0 - stride, -21.0 + bob)
	var right_knee := Vector2(16.0 + stride, -21.0 + bob)
	var left_foot := Vector2(-17.0 - stride * 1.5, -1.0)
	var right_foot := Vector2(17.0 + stride * 1.5, -1.0)
	if vaulting:
		left_knee = Vector2(-20.0, -27.0 - tuck * 11.0)
		right_knee = Vector2(20.0, -30.0 - tuck * 9.0)
		left_foot = Vector2(-27.0, -15.0 - tuck * 10.0)
		right_foot = Vector2(26.0, -17.0 - tuck * 8.0)

	_draw_limb(Vector2(-11.0, -43.0 + bob), left_knee, pants, 17.0)
	_draw_limb(left_knee, left_foot, pants.lightened(0.12), 14.0)
	_draw_limb(Vector2(11.0, -43.0 + bob), right_knee, pants, 17.0)
	_draw_limb(right_knee, right_foot, pants.lightened(0.12), 14.0)
	draw_rect(Rect2(left_knee.x - 8.0, left_knee.y - 5.0, 16.0, 9.0), Color(0.34, 0.37, 0.42), true)
	draw_rect(Rect2(right_knee.x - 8.0, right_knee.y - 5.0, 16.0, 9.0), Color(0.34, 0.37, 0.42), true)
	draw_rect(Rect2(left_foot.x - 10.0, -8.0, 22.0, 8.0), Color(0.055, 0.06, 0.075), true)
	draw_rect(Rect2(left_foot.x - 10.0, -8.0, 22.0, 8.0), ink, false, 2.0)
	draw_rect(Rect2(right_foot.x - 10.0, -8.0, 22.0, 8.0), Color(0.055, 0.06, 0.075), true)
	draw_rect(Rect2(right_foot.x - 10.0, -8.0, 22.0, 8.0), ink, false, 2.0)

	var left_shoulder := Vector2(-22.0, -83.0 + bob)
	var right_shoulder := Vector2(22.0, -83.0 + bob)
	_draw_limb(left_shoulder, left_shoulder + Vector2(-9.0, 20.0), skin_shadow, 17.0)
	_draw_limb(left_shoulder + Vector2(-9.0, 20.0), left_shoulder + Vector2(-11.0, 35.0), skin, 14.0)
	_draw_limb(right_shoulder, right_shoulder + Vector2(10.0, 19.0), skin, 18.0)

	var torso := PackedVector2Array([
		Vector2(-25.0, -91.0 + bob), Vector2(25.0, -91.0 + bob),
		Vector2(31.0, -78.0 + bob), Vector2(23.0, -40.0 + bob),
		Vector2(15.0, -34.0 + bob), Vector2(-15.0, -34.0 + bob),
		Vector2(-23.0, -40.0 + bob), Vector2(-31.0, -78.0 + bob)
	])
	draw_polygon(torso, PackedColorArray([vest]))
	draw_polyline(PackedVector2Array([torso[0], torso[1], torso[2], torso[3], torso[4], torso[5], torso[6], torso[7], torso[0]]), ink, 4.4)
	var chest := PackedVector2Array([
		Vector2(-20.0, -86.0 + bob), Vector2(20.0, -86.0 + bob),
		Vector2(15.0, -55.0 + bob), Vector2(0.0, -49.0 + bob),
		Vector2(-15.0, -55.0 + bob)
	])
	draw_polygon(chest, PackedColorArray([Color(0.27, 0.3, 0.34)]))
	draw_polyline(PackedVector2Array([chest[0], chest[1], chest[2], chest[3], chest[4], chest[0]]), ink, 2.3)
	draw_line(Vector2(-23.0, -84.0 + bob), Vector2(-12.0, -47.0 + bob), vest_trim, 5.0)
	draw_line(Vector2(23.0, -84.0 + bob), Vector2(12.0, -47.0 + bob), vest_trim, 5.0)
	draw_line(Vector2(-12.0, -47.0 + bob), Vector2(12.0, -47.0 + bob), ink, 2.0)
	draw_rect(Rect2(-18.0, -40.0 + bob, 36.0, 7.0), Color(0.24, 0.19, 0.14), true)
	draw_rect(Rect2(-5.0, -41.0 + bob, 10.0, 9.0), Color(0.76, 0.58, 0.22), true)
	for i in range(3):
		var seam_y := -79.0 + float(i) * 9.0 + bob
		draw_line(Vector2(-16.0, seam_y), Vector2(-8.0, seam_y + 2.0), Color(0.55, 0.58, 0.62), 1.2)
		draw_line(Vector2(8.0, seam_y + 2.0), Vector2(16.0, seam_y), Color(0.55, 0.58, 0.62), 1.2)
	draw_line(Vector2(-26.0, -69.0 + bob), Vector2(-19.0, -62.0 + bob), Color(0.16, 0.19, 0.2), 2.0)
	draw_line(Vector2(-24.0, -63.0 + bob), Vector2(-18.0, -57.0 + bob), Color(0.16, 0.19, 0.2), 2.0)

	var front_elbow := right_shoulder + Vector2(10.0 * f, 18.0)
	var front_hand := front_elbow + Vector2(7.0 * f, 16.0)
	if vaulting:
		front_elbow = right_shoulder + Vector2(12.0 * f, -17.0 - tuck * 4.0)
		front_hand = front_elbow + Vector2(9.0 * f, -18.0)
	elif _state == State.ATTACK:
		front_elbow = right_shoulder + Vector2(17.0 * f, 12.0)
		front_hand = front_elbow + Vector2(18.0 * f, -1.0)
	elif _state == State.WINDUP:
		front_elbow = right_shoulder + Vector2(6.0 * f, -16.0)
		front_hand = front_elbow + Vector2(-6.0 * f, -16.0)
	_draw_limb(right_shoulder, front_elbow, skin_shadow, 18.0)
	_draw_limb(front_elbow, front_hand, skin, 15.0)
	draw_circle(front_hand, 8.0, ink)
	draw_circle(front_hand, 5.8, Color(0.58, 0.28, 0.23))

	var head := Vector2(0.0, -111.0 + bob)
	_draw_oval(head, 18.0, 19.0, skin, ink, 3.4)
	draw_arc(head + Vector2(0.0, -3.0), 18.0, PI, TAU, 20, Color(0.08, 0.07, 0.08), 8.0)
	draw_line(head + Vector2(-11.0, -5.0), head + Vector2(-2.0, -4.0), ink, 3.2)
	draw_line(head + Vector2(3.0, -4.0), head + Vector2(12.0, -5.0), ink, 3.2)
	_draw_oval(head + Vector2(-6.0, 0.0), 2.6, 2.0, Color.WHITE, ink, 0.8)
	_draw_oval(head + Vector2(6.0, 0.0), 2.6, 2.0, Color.WHITE, ink, 0.8)
	draw_line(head + Vector2(1.0, -1.0), head + Vector2(2.0, 6.0), skin_shadow, 2.0)
	draw_line(head + Vector2(-6.0, 10.0), head + Vector2(7.0, 10.0), Color(0.18, 0.07, 0.07), 2.4)
	draw_line(head + Vector2(-12.0, 4.0), head + Vector2(-8.0, 14.0), Color(0.44, 0.15, 0.14), 2.0)

	if is_webbed():
		var web_core := Color(0.006, 0.009, 0.016) if _symbiote_webbed else Color.WHITE
		var web_edge := Color(0.36, 0.43, 0.52, 0.9) if _symbiote_webbed else Color(0.012, 0.018, 0.03, 0.9)
		for i in range(6):
			var y_off := -87.0 + float(i) * 11.0
			draw_line(Vector2(-30.0, y_off), Vector2(30.0, y_off + 8.0), web_edge, 4.4)
			draw_line(Vector2(-30.0, y_off), Vector2(30.0, y_off + 8.0), web_core, 2.9)
			draw_line(Vector2(-30.0, y_off + 8.0), Vector2(30.0, y_off), web_edge, 4.0)
			draw_line(Vector2(-30.0, y_off + 8.0), Vector2(30.0, y_off), web_core, 2.7)
	if _state == State.WINDUP:
		draw_circle(Vector2(0.0, -148.0), 12.0, Color(1.0, 0.34, 0.12))
		draw_arc(Vector2(0.0, -148.0), 12.0, 0.0, TAU, 16, ink, 2.5)
		draw_line(Vector2(0.0, -156.0), Vector2(0.0, -146.0), ink, 3.6)
		draw_circle(Vector2(0.0, -141.0), 2.3, ink)
	if not is_dead:
		var ratio := float(hp) / float(max_hp)
		draw_rect(Rect2(-32.0, -139.0, 64.0, 9.0), ink, true)
		draw_rect(Rect2(-30.0, -137.0, 60.0 * ratio, 5.0), Color(1.0, 0.48, 0.12), true)


func _draw_limb(a: Vector2, b: Vector2, col: Color, width: float) -> void:
	draw_line(a, b, Color(0.02, 0.025, 0.035), width + 4.5)
	draw_line(a, b, col, width)


func _draw_oval(center: Vector2, radius_x: float, radius_y: float, fill: Color, outline: Color, outline_width: float) -> void:
	var points := PackedVector2Array()
	for i in range(20):
		var angle := float(i) * TAU / 20.0
		points.append(center + Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
	draw_polygon(points, PackedColorArray([fill]))
	points.append(points[0])
	draw_polyline(points, outline, outline_width)
