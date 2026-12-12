extends CharacterBody2D

signal defeated(enemy: CharacterBody2D)

const ComicPopupScript := preload("res://scripts/comic_popup.gd")

const GRAVITY := 1950.0
const MOVE_SPEED := 160.0

enum State { CHASE, WINDUP, ATTACK, HURT, WEBBED }

var max_hp: int = 75
var hp: int = 75
var score_value: int = 100
var is_dead: bool = false
var facing: int = -1

var _state: State = State.CHASE
var _state_timer: float = 0.0
var _web_timer: float = 0.0
var _attack_cooldown: float = 0.0
var _anim_time: float = 0.0
var _jacket_color: Color = Color(0.45, 0.25, 0.72)
var _vault_timer: float = 0.0
var _vault_duration: float = 0.68
var _vault_cooldown: float = 0.0
var _vault_start: Vector2 = Vector2.ZERO
var _vault_end: Vector2 = Vector2.ZERO

var target_player: Node2D = null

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
	_jacket_color = palette.pick_random()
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
	_state = State.HURT
	_state_timer = 0.28

	if randf() < 0.32 and hp > 0:
		_spawn_popup(global_position + Vector2(0, -134), HIT_QUIPS.pick_random(), Color.WHITE, true, 1.0)

	if hp <= 0:
		_die()


func _die() -> void:
	is_dead = true
	_spawn_popup(global_position + Vector2(0, -95), "K.O.!", Color(1.0, 0.3, 0.3), false, 0.85)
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

	if absf(dx) <= 68.0 and dy <= 60.0 and _attack_cooldown <= 0.0:
		_state = State.WINDUP
		_state_timer = 0.52
		return

	if absf(dx) > 58.0:
		velocity.x = move_toward(velocity.x, facing * MOVE_SPEED, 1200.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)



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
	var f := float(facing)
	var walking := _state == State.CHASE and absf(velocity.x) > 15.0
	var vaulting := _vault_timer > 0.0
	var stride := sin(_anim_time * 10.0) * 10.0 if walking else 0.0
	var bob := absf(sin(_anim_time * 10.0)) * -3.0 if walking else 0.0
	var left_knee := Vector2(-10.0 - stride, -15.0 + bob)
	var right_knee := Vector2(10.0 + stride, -15.0 + bob)
	var left_foot := Vector2(-12.0 - stride * 1.8, 0.0)
	var right_foot := Vector2(12.0 + stride * 1.8, 0.0)
	if vaulting:
		var tuck := sin((1.0 - _vault_timer / _vault_duration) * PI)
		left_knee = Vector2(-15.0, -20.0 - tuck * 10.0)
		right_knee = Vector2(15.0, -25.0 - tuck * 8.0)
		left_foot = Vector2(-22.0, -10.0 - tuck * 9.0)
		right_foot = Vector2(20.0, -13.0 - tuck * 8.0)

	var pants := Color(0.18, 0.22, 0.3)
	var skin := Color(0.96, 0.78, 0.62)
	var outline := Color.BLACK

	_draw_limb(Vector2(-7, -30 + bob), left_knee, pants, 11.0)
	_draw_limb(left_knee, left_foot, pants.lightened(0.08), 9.0)
	_draw_limb(Vector2(7, -30 + bob), right_knee, pants, 11.0)
	_draw_limb(right_knee, right_foot, pants.lightened(0.08), 9.0)

	var body := Rect2(-16, -64 + bob, 32, 36)
	draw_rect(body, _jacket_color, true)
	draw_rect(body, outline, false, 3.0)

	var head := Vector2(0, -78 + bob)
	draw_circle(head, 16.0, outline)
	draw_circle(head, 13.5, skin)
	draw_arc(head + Vector2(0, -4), 14.0, PI, TAU, 12, Color(0.15, 0.15, 0.18), 8.0)
	draw_rect(Rect2(head.x + (1.0 * f) - 6, head.y - 4, 14, 6), outline, true)

	_draw_limb(Vector2(-8 * f, -54 + bob), Vector2(-18 * f, -39 + bob), _jacket_color.darkened(0.12), 8.0)
	if vaulting:
		_draw_limb(Vector2(8 * f, -54 + bob), Vector2(27 * f, -82 + bob), _jacket_color, 9.0)
	elif _state == State.ATTACK:
		_draw_limb(Vector2(8 * f, -54 + bob), Vector2(36 * f, -50 + bob), _jacket_color, 9.0)
	else:
		_draw_limb(Vector2(8 * f, -54 + bob), Vector2(18 * f, -38 + bob), _jacket_color, 9.0)

	if is_webbed():
		for i in range(5):
			var y_off := -62.0 + float(i) * 10.0
			draw_line(Vector2(-18, y_off), Vector2(18, y_off + 6), Color.WHITE, 3.0)
			draw_line(Vector2(-18, y_off + 6), Vector2(18, y_off), Color.WHITE, 2.5)

	if _state == State.WINDUP:
		draw_circle(Vector2(0, -112), 11.0, Color(1.0, 0.85, 0.1))
		draw_arc(Vector2(0, -112), 11.0, 0.0, TAU, 16, outline, 2.5)
		draw_line(Vector2(0, -119), Vector2(0, -110), outline, 3.5)
		draw_circle(Vector2(0, -106), 2.0, outline)

	if not is_dead and hp < max_hp:
		var ratio := float(hp) / float(max_hp)
		draw_rect(Rect2(-22, -100, 44, 7), outline, true)
		draw_rect(Rect2(-20, -98, 40 * ratio, 3), Color(0.95, 0.2, 0.25), true)


func _draw_limb(from_p: Vector2, to_p: Vector2, col: Color, width: float) -> void:
	draw_line(from_p, to_p, Color.BLACK, width + 5.0)
	draw_line(from_p, to_p, col, width)
