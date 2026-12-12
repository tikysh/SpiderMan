extends CharacterBody2D

signal defeated(enemy: CharacterBody2D)

const ComicPopupScript := preload("res://scripts/comic_popup.gd")
const EnemyBoltScript := preload("res://scripts/enemy_bolt.gd")
const HitBurstScript := preload("res://scripts/hit_burst.gd")

enum State { HOVER, WINDUP, HURT, WEBBED }

var max_hp: int = 55
var hp: int = 55
var score_value: int = 150
var is_dead: bool = false
var facing: int = -1

var _state: State = State.HOVER
var _state_timer: float = 0.0
var _web_timer: float = 0.0
var _shoot_cooldown: float = 1.4
var _anim_time: float = 0.0
var _target_y: float = 435.0
var _aim_dir: Vector2 = Vector2.LEFT

var target_player: Node2D = null


func _ready() -> void:
	z_index = 14
	add_to_group("enemies")
	_target_y = randf_range(405.0, 465.0)
	global_position.y = _target_y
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
	if hp <= 0:
		_die()


func _die() -> void:
	is_dead = true
	SoundFX.play_sfx("boom")
	var burst := HitBurstScript.new()
	burst.setup(global_position + Vector2(0, -28), Color(1.0, 0.5, 0.15), 48.0)
	get_parent().add_child(burst)
	_spawn_popup(global_position + Vector2(0, -68), "BOOM!", Color(1.0, 0.45, 0.15), false, 0.85)
	emit_signal("defeated", self)
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.3)
	tw.tween_callback(queue_free)


func _physics_process(delta: float) -> void:
	_anim_time += delta
	if is_dead:
		velocity.y += 1400.0 * delta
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
			_state = State.HOVER

	match _state:
		State.WEBBED:
			# Grounded when webbed
			velocity.y += 1600.0 * delta
			velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
		State.HURT:
			_state_timer -= delta
			velocity *= 0.92
			if _state_timer <= 0.0:
				_state = State.WEBBED if _web_timer > 0.0 else State.HOVER
		State.WINDUP:
			_state_timer -= delta
			velocity *= 0.85
			if is_instance_valid(target_player):
				var pc := target_player.global_position + Vector2(0, -48)
				_aim_dir = (pc - (global_position + Vector2(0, -32))).normalized()
				facing = 1 if _aim_dir.x >= 0.0 else -1
			if _state_timer <= 0.0:
				_fire_bolt()
		State.HOVER:
			_hover_logic(delta)

	move_and_slide()
	queue_redraw()


func _hover_logic(delta: float) -> void:
	var desired_y := _target_y + sin(_anim_time * 3.5) * 18.0
	velocity.y = (desired_y - global_position.y) * 4.5

	if not is_instance_valid(target_player) or target_player.is_dead:
		velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
		return

	var dx := target_player.global_position.x - global_position.x
	facing = 1 if dx >= 0.0 else -1
	var desired_dist := 290.0
	if absf(dx) > desired_dist + 45.0:
		velocity.x = move_toward(velocity.x, facing * 220.0, 900.0 * delta)
	elif absf(dx) < desired_dist - 65.0:
		velocity.x = move_toward(velocity.x, -facing * 200.0, 900.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 700.0 * delta)

	if absf(dx) <= 480.0 and _shoot_cooldown <= 0.0:
		_state = State.WINDUP
		_state_timer = 0.65


func _fire_bolt() -> void:
	_state = State.HOVER
	_shoot_cooldown = 2.0
	SoundFX.play_sfx("repulsor", 0.12)
	var bolt := EnemyBoltScript.new()
	bolt.setup(global_position + Vector2(facing * 20.0, -32.0), _aim_dir, 12)
	get_parent().add_child(bolt)


func _spawn_popup(pos: Vector2, msg: String, col: Color, speech: bool, dur: float) -> void:
	var p := ComicPopupScript.new()
	p.setup(pos, msg, col, speech, dur)
	get_parent().add_child(p)


func _draw() -> void:
	var c := Vector2(0, -32)
	var outline := Color.BLACK

	if _state == State.WINDUP:
		draw_line(c, c + _aim_dir * 320.0, Color(1.0, 0.15, 0.15, 0.45), 2.5)

	# Rotor / thrusters
	draw_line(c + Vector2(-22, -20), c + Vector2(22, -20), outline, 6.0)
	draw_line(c + Vector2(-22, -20), c + Vector2(22, -20), Color(0.55, 0.6, 0.68), 3.0)

	# Body sphere
	draw_circle(c, 22.0, outline)
	draw_circle(c, 19.0, Color(0.28, 0.72, 0.34))
	# Red glowing eye
	var eye_pos := c + Vector2(float(facing) * 8.0, 0.0)
	draw_circle(eye_pos, 7.0, outline)
	draw_circle(eye_pos, 4.5, Color(1.0, 0.25, 0.2))

	if is_webbed():
		draw_line(c + Vector2(-20, -14), c + Vector2(20, 14), Color.WHITE, 3.5)
		draw_line(c + Vector2(-20, 14), c + Vector2(20, -14), Color.WHITE, 3.5)

	if _state == State.WINDUP:
		draw_circle(c + Vector2(0, -40), 10.0, Color(1.0, 0.85, 0.1))
		draw_arc(c + Vector2(0, -40), 10.0, 0.0, TAU, 16, outline, 2.5)
		draw_line(c + Vector2(0, -46), c + Vector2(0, -38), outline, 3.0)

	if not is_dead and hp < max_hp:
		var ratio := float(hp) / float(max_hp)
		draw_rect(Rect2(-22, -62, 44, 7), outline, true)
		draw_rect(Rect2(-20, -60, 40 * ratio, 3), Color(0.95, 0.2, 0.25), true)
