extends CharacterBody2D

signal defeated(enemy: CharacterBody2D)

const ComicPopupScript := preload("res://scripts/comic_popup.gd")

const GRAVITY := 1950.0
const MOVE_SPEED := 115.0

enum State { CHASE, WINDUP, ATTACK, HURT, WEBBED }

var max_hp: int = 160
var hp: int = 160
var score_value: int = 250
var is_dead: bool = false
var facing: int = -1

var _state: State = State.CHASE
var _state_timer: float = 0.0
var _web_timer: float = 0.0
var _attack_cooldown: float = 0.0
var _anim_time: float = 0.0
var _flash_timer: float = 0.0
var _vault_timer: float = 0.0
var _vault_duration: float = 0.78
var _vault_cooldown: float = 0.0
var _vault_start: Vector2 = Vector2.ZERO
var _vault_end: Vector2 = Vector2.ZERO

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


func apply_web(duration: float) -> void:
	if is_dead:
		return
	_web_timer = maxf(_web_timer, duration * 0.8)
	_state = State.WEBBED
	_state_timer = _web_timer
	queue_redraw()


func take_hit(amount: int, knockback: Vector2, heavy: bool = false) -> void:
	if is_dead:
		return
	hp = max(0, hp - amount)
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

	if absf(dx) <= 84.0 and dy <= 70.0 and _attack_cooldown <= 0.0:
		_state = State.WINDUP
		_state_timer = 0.68
		return

	if absf(dx) > 72.0:
		velocity.x = move_toward(velocity.x, facing * MOVE_SPEED, 900.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)



func _try_start_vault() -> bool:
	if not is_on_floor() or not is_instance_valid(target_player):
		return false
	if (target_player.global_position.x - global_position.x) * float(facing) < 150.0:
		return false

	var ray_from := global_position + Vector2(float(facing) * 30.0, -24.0)
	var ray_to := global_position + Vector2(float(facing) * 76.0, -24.0)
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
	var landing_x := obstacle.global_position.x + float(facing) * (half_width + 38.0)
	var travel := absf(landing_x - global_position.x)
	if travel < 90.0 or travel > 360.0:
		return false

	_vault_start = global_position
	_vault_end = Vector2(landing_x, 580.0)
	_vault_duration = clampf(travel / 330.0, 0.58, 0.95)
	_vault_timer = _vault_duration
	velocity = Vector2.ZERO
	return true


func _advance_vault(delta: float) -> void:
	_vault_timer = maxf(0.0, _vault_timer - delta)
	var progress := 1.0 - _vault_timer / _vault_duration
	global_position = _vault_start.lerp(_vault_end, progress)
	global_position.y -= sin(progress * PI) * 126.0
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
	var f := float(facing)
	var walking := _state == State.CHASE and absf(velocity.x) > 10.0
	var vaulting := _vault_timer > 0.0
	var stride := sin(_anim_time * 8.0) * 11.0 if walking else 0.0
	var bob := absf(sin(_anim_time * 8.0)) * -3.0 if walking else 0.0
	var left_knee := Vector2(-13.0 - stride, -17.0 + bob)
	var right_knee := Vector2(13.0 + stride, -17.0 + bob)
	var left_foot := Vector2(-13.0 - stride * 1.8, 0.0)
	var right_foot := Vector2(13.0 + stride * 1.8, 0.0)
	if vaulting:
		var tuck := sin((1.0 - _vault_timer / _vault_duration) * PI)
		left_knee = Vector2(-18.0, -23.0 - tuck * 12.0)
		right_knee = Vector2(18.0, -27.0 - tuck * 10.0)
		left_foot = Vector2(-25.0, -12.0 - tuck * 10.0)
		right_foot = Vector2(24.0, -14.0 - tuck * 9.0)

	var pants := Color(0.16, 0.18, 0.24)
	var vest := Color(0.85, 0.22, 0.16) if _flash_timer <= 0.0 else Color.WHITE
	var skin := Color(0.92, 0.72, 0.56) if _flash_timer <= 0.0 else Color.WHITE
	var outline := Color.BLACK

	_draw_limb(Vector2(-11, -34 + bob), left_knee, pants, 15.0)
	_draw_limb(left_knee, left_foot, pants.lightened(0.08), 12.0)
	_draw_limb(Vector2(11, -34 + bob), right_knee, pants, 15.0)
	_draw_limb(right_knee, right_foot, pants.lightened(0.08), 12.0)

	var torso := Rect2(-26, -84 + bob, 52, 52)
	draw_rect(torso, vest, true)
	draw_rect(torso, outline, false, 3.5)

	# Head + mohawk
	var head := Vector2(0, -100 + bob)
	draw_circle(head, 19.0, outline)
	draw_circle(head, 16.0, skin)
	var mohawk := PackedVector2Array([
		head + Vector2(-5, -14),
		head + Vector2(0, -28),
		head + Vector2(6, -14),
	])
	draw_polygon(mohawk, PackedColorArray([Color(0.92, 0.15, 0.2)]))
	draw_rect(Rect2(head.x + 2.0 * f - 6, head.y - 5, 14, 5), outline, true)

	if vaulting:
		_draw_limb(Vector2(-14 * f, -72 + bob), Vector2(-30 * f, -96 + bob), skin, 13.0)
		_draw_limb(Vector2(14 * f, -72 + bob), Vector2(34 * f, -92 + bob), skin, 14.0)
	elif _state == State.ATTACK:
		_draw_limb(Vector2(14 * f, -72 + bob), Vector2(54 * f, -58 + bob), skin, 14.0)
	elif _state == State.WINDUP:
		_draw_limb(Vector2(14 * f, -72 + bob), Vector2(-10 * f, -104 + bob), skin, 14.0)
	else:
		_draw_limb(Vector2(14 * f, -72 + bob), Vector2(26 * f, -42 + bob), skin, 14.0)

	if is_webbed():
		for i in range(6):
			var y_off := -82.0 + float(i) * 12.0
			draw_line(Vector2(-28, y_off), Vector2(28, y_off + 8), Color.WHITE, 3.5)
			draw_line(Vector2(-28, y_off + 8), Vector2(28, y_off), Color.WHITE, 3.0)

	if _state == State.WINDUP:
		draw_circle(Vector2(0, -134), 13.0, Color(1.0, 0.35, 0.1))
		draw_arc(Vector2(0, -134), 13.0, 0.0, TAU, 16, outline, 2.5)
		draw_line(Vector2(0, -142), Vector2(0, -132), outline, 4.0)
		draw_circle(Vector2(0, -127), 2.5, outline)

	if not is_dead:
		var ratio := float(hp) / float(max_hp)
		draw_rect(Rect2(-30, -120, 60, 8), outline, true)
		draw_rect(Rect2(-28, -118, 56 * ratio, 4), Color(1.0, 0.55, 0.12), true)


func _draw_limb(from_p: Vector2, to_p: Vector2, col: Color, width: float) -> void:
	draw_line(from_p, to_p, Color.BLACK, width + 5.0)
	draw_line(from_p, to_p, col, width)
