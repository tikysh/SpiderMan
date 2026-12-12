extends CharacterBody2D

signal defeated(enemy: CharacterBody2D)

const GRAVITY := 1950.0
const MOVE_SPEED := 112.0
const ComicPopupScript := preload("res://scripts/comic_popup.gd")
const ThrownBottleScript := preload("res://scripts/thrown_bottle.gd")
const HitBurstScript := preload("res://scripts/hit_burst.gd")

enum State { KEEP_DISTANCE, WINDUP, HURT, WEBBED }

var max_hp: int = 68
var hp: int = 68
var score_value: int = 145
var is_dead: bool = false
var facing: int = -1
var target_player: Node2D = null

var _state: State = State.KEEP_DISTANCE
var _state_timer: float = 0.0
var _web_timer: float = 0.0
var _shoot_cooldown: float = 1.15
var _anim_time: float = 0.0
var _flash_timer: float = 0.0
var _aim_point: Vector2 = Vector2.ZERO
var _vault_timer: float = 0.0
var _vault_duration: float = 0.62
var _vault_cooldown: float = 0.0
var _vault_start: Vector2 = Vector2.ZERO
var _vault_end: Vector2 = Vector2.ZERO

func _ready() -> void:
	z_index = 14
	add_to_group("enemies")
	queue_redraw()


func is_webbed() -> bool:
	return _web_timer > 0.0


func is_winding_up() -> bool:
	return _state == State.WINDUP


func apply_web(duration: float) -> void:
	if is_dead:
		return
	_web_timer = maxf(_web_timer, duration)
	_state = State.WEBBED
	_state_timer = _web_timer
	queue_redraw()


func take_hit(amount: int, knockback: Vector2, _heavy: bool = false) -> void:
	if is_dead:
		return
	hp = max(0, hp - amount)
	velocity = knockback
	_flash_timer = 0.12
	_state = State.HURT
	_state_timer = 0.28
	if hp <= 0:
		_die()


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
	queue_redraw()


func _keep_distance_logic(delta: float) -> void:
	if not is_instance_valid(target_player) or target_player.is_dead:
		velocity.x = move_toward(velocity.x, 0.0, 800.0 * delta)
		return
	var dx := target_player.global_position.x - global_position.x
	facing = 1 if dx >= 0.0 else -1
	if _vault_cooldown <= 0.0 and _try_start_vault():
		return
	if absf(dx) > 350.0:
		velocity.x = move_toward(velocity.x, float(facing) * MOVE_SPEED, 820.0 * delta)
	elif absf(dx) < 205.0:
		velocity.x = move_toward(velocity.x, -float(facing) * MOVE_SPEED * 0.82, 900.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 850.0 * delta)
	if absf(dx) <= 470.0 and _shoot_cooldown <= 0.0:
		_state = State.WINDUP
		_state_timer = 0.72
		_aim_point = target_player.global_position + Vector2(0.0, -42.0)


func _throw_bottle() -> void:
	_state = State.KEEP_DISTANCE
	_shoot_cooldown = 2.35
	if not is_instance_valid(target_player) or target_player.is_dead:
		return
	_aim_point = target_player.global_position + Vector2(0.0, -42.0)
	var bottle := ThrownBottleScript.new()
	bottle.setup(global_position + Vector2(float(facing) * 20.0, -58.0), _aim_point, target_player)
	get_parent().add_child(bottle)
	SoundFX.play_sfx("thwip", 0.12)
	_spawn_popup(global_position + Vector2(0.0, -106.0), "CATCH!", Color(1.0, 0.72, 0.2), false, 0.45)


func _try_start_vault() -> bool:
	if not is_on_floor() or not is_instance_valid(target_player):
		return false
	if (target_player.global_position.x - global_position.x) * float(facing) < 150.0:
		return false
	var ray_from := global_position + Vector2(float(facing) * 22.0, -22.0)
	var ray_to := global_position + Vector2(float(facing) * 70.0, -22.0)
	var query := PhysicsRayQueryParameters2D.create(ray_from, ray_to, 1)
	query.exclude = [get_rid()]
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return false
	var obstacle := hit.get("collider") as Node2D
	if obstacle == null or not obstacle.is_in_group("climbable_obstacles"):
		return false
	var half_width := 72.0
	if obstacle.get_child_count() > 0:
		var shape_node := obstacle.get_child(0) as CollisionShape2D
		if shape_node != null and shape_node.shape is RectangleShape2D:
			half_width = (shape_node.shape as RectangleShape2D).size.x * 0.5
	var landing_x := obstacle.global_position.x + float(facing) * (half_width + 30.0)
	var travel := absf(landing_x - global_position.x)
	if travel < 80.0 or travel > 340.0:
		return false
	_vault_start = global_position
	_vault_end = Vector2(landing_x, 580.0)
	_vault_duration = clampf(travel / 360.0, 0.5, 0.86)
	_vault_timer = _vault_duration
	velocity = Vector2.ZERO
	return true


func _advance_vault(delta: float) -> void:
	_vault_timer = maxf(0.0, _vault_timer - delta)
	var progress := 1.0 - _vault_timer / _vault_duration
	global_position = _vault_start.lerp(_vault_end, progress)
	global_position.y -= sin(progress * PI) * 112.0
	if _vault_timer <= 0.0:
		global_position = _vault_end
		_vault_cooldown = 0.58
		_state = State.KEEP_DISTANCE


func _spawn_popup(pos: Vector2, msg: String, col: Color, speech: bool, dur: float) -> void:
	var p := ComicPopupScript.new()
	p.setup(pos, msg, col, speech, dur)
	get_parent().add_child(p)


func _draw() -> void:
	var f := float(facing)
	var walking := _state == State.KEEP_DISTANCE and absf(velocity.x) > 10.0
	var vaulting := _vault_timer > 0.0
	var stride := sin(_anim_time * 9.0) * 9.0 if walking else 0.0
	var bob := absf(sin(_anim_time * 9.0)) * -2.5 if walking else 0.0
	var pants := Color(0.12, 0.14, 0.19)
	var hoodie := Color(0.12, 0.17, 0.24) if _flash_timer <= 0.0 else Color.WHITE
	var ink := Color(0.035, 0.04, 0.06)

	var left_knee := Vector2(-8.0 - stride, -18.0 + bob)
	var right_knee := Vector2(8.0 + stride, -18.0 + bob)
	var left_foot := Vector2(-12.0 - stride * 1.7, 0.0)
	var right_foot := Vector2(12.0 + stride * 1.7, 0.0)
	if vaulting:
		var tuck := sin((1.0 - _vault_timer / _vault_duration) * PI)
		left_knee = Vector2(-14.0, -22.0 - tuck * 10.0)
		right_knee = Vector2(14.0, -24.0 - tuck * 8.0)
		left_foot = Vector2(-20.0, -12.0 - tuck * 8.0)
		right_foot = Vector2(19.0, -13.0 - tuck * 8.0)
	_draw_limb(Vector2(-7.0, -31.0 + bob), left_knee, pants, 10.5, ink)
	_draw_limb(left_knee, left_foot, pants.lightened(0.1), 8.0, ink)
	_draw_limb(Vector2(7.0, -31.0 + bob), right_knee, pants, 10.5, ink)
	_draw_limb(right_knee, right_foot, pants.lightened(0.1), 8.0, ink)

	var torso := Rect2(-20.0, -80.0 + bob, 40.0, 49.0)
	draw_rect(torso, hoodie, true)
	draw_rect(torso, ink, false, 3.2)
	# Hood silhouette and face hidden behind a red street bandana.
	draw_circle(Vector2(0.0, -94.0 + bob), 19.0, ink)
	draw_circle(Vector2(0.0, -94.0 + bob), 15.5, hoodie.darkened(0.12))
	draw_circle(Vector2(0.0, -92.0 + bob), 11.5, Color(0.78, 0.62, 0.48))
	draw_rect(Rect2(-13.0, -91.0 + bob, 26.0, 9.0), Color(0.58, 0.08, 0.12), true)
	draw_rect(Rect2(-13.0, -91.0 + bob, 26.0, 9.0), ink, false, 1.7)
	draw_circle(Vector2(5.0 * f, -96.0 + bob), 2.0, ink)

	# Chest strap and hoodie folds.
	draw_line(Vector2(-13.0, -74.0 + bob), Vector2(10.0, -35.0 + bob), ink, 4.0)
	draw_line(Vector2(-11.0, -73.0 + bob), Vector2(8.0, -36.0 + bob), Color(0.42, 0.47, 0.53), 1.4)
	if vaulting:
		_draw_limb(Vector2(-10.0, -66.0 + bob), Vector2(-28.0, -87.0 + bob), hoodie, 8.0, ink)
		_draw_limb(Vector2(10.0, -66.0 + bob), Vector2(30.0, -84.0 + bob), hoodie, 8.0, ink)
	elif _state == State.WINDUP:
		_draw_limb(Vector2(10.0 * f, -66.0 + bob), Vector2(25.0 * f, -88.0 + bob), hoodie, 8.0, ink)
	else:
		_draw_limb(Vector2(10.0 * f, -66.0 + bob), Vector2(25.0 * f, -48.0 + bob), hoodie, 8.0, ink)

	if _state == State.WINDUP:
		draw_line(Vector2(20.0 * f, -78.0), to_local(_aim_point), Color(1.0, 0.35, 0.22, 0.48), 2.0)
		draw_circle(Vector2(0.0, -121.0), 8.0, Color(1.0, 0.72, 0.2))
		draw_arc(Vector2(0.0, -121.0), 8.0, 0.0, TAU, 16, ink, 2.0)

	var bottle_col := Color(0.24, 0.55, 0.3)
	draw_rect(Rect2(18.0 * f, -46.0, 8.0, 19.0), bottle_col, true)
	draw_rect(Rect2(18.0 * f, -46.0, 8.0, 19.0), ink, false, 1.5)
	draw_rect(Rect2(20.0 * f, -50.0, 4.0, 5.0), Color(0.76, 0.68, 0.45), true)

	if not is_dead and hp < max_hp:
		var ratio := float(hp) / float(max_hp)
		draw_rect(Rect2(-25.0, -119.0, 50.0, 7.0), ink, true)
		draw_rect(Rect2(-23.0, -117.0, 46.0 * ratio, 3.0), Color(0.95, 0.2, 0.22), true)


func _draw_limb(a: Vector2, b: Vector2, col: Color, width: float, ink: Color) -> void:
	draw_line(a, b, ink, width + 3.0)
	draw_line(a, b, col, width)
