extends CharacterBody2D

signal health_changed(current_hp: int, maximum_hp: int)
signal phase_changed(phase: int)
signal wall_breach_requested
signal phase_three_started
signal cliffhanger_reached

const FinalVenomBossScript := preload("res://scripts/final_venom_boss.gd")
const GRAVITY := 1950.0

var target_player: CharacterBody2D
var main_scene: Node
var mode := "chase"
var is_dead := false
var _controller = FinalVenomBossScript.new()
var _collision_shape: CollisionShape2D
var _chase_web_timer := 0.0
var _chase_attack_cooldown := 1.0
var _phase_three_elapsed := 0.0
var _phase_three_attack_cooldown := 1.2
var _frozen := false
var _wall_breach_sent := false
var _cliffhanger_sent := false
var _was_phase_three := false
var _courtward_movement := false


var hp: int:
	get:
		return int(_controller.get("hp"))


var max_hp: int:
	get:
		return int(_controller.get("max_hp"))


var phase: int:
	get:
		return int(_controller.get("phase"))


func _ready() -> void:
	z_index = 18
	add_to_group("enemies")
	_collision_shape = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if _collision_shape == null:
		_collision_shape = CollisionShape2D.new()
		_collision_shape.name = "CollisionShape2D"
		var rectangle := RectangleShape2D.new()
		rectangle.size = Vector2(112.0, 224.0)
		_collision_shape.shape = rectangle
		_collision_shape.position = Vector2(0.0, -112.0)
		add_child(_collision_shape)
	_controller.health_changed.connect(_on_controller_health_changed)
	_controller.phase_changed.connect(_on_controller_phase_changed)
	_controller.transformation_started.connect(_on_transformation_started)
	_controller.transformation_finished.connect(_on_transformation_finished)
	_controller.player_hit.connect(_on_controller_player_hit)
	_controller.reset()
	_controller.set("_boss_x", global_position.x)
	health_changed.emit(hp, max_hp)
	queue_redraw()


func configure_chase(player: CharacterBody2D, host: Node) -> void:
	target_player = player
	main_scene = host
	mode = "chase"
	is_dead = false
	_frozen = false
	_controller.reset()
	_controller.set("_boss_x", global_position.x)
	_controller.set("phase", 1)
	_chase_web_timer = 0.0
	_chase_attack_cooldown = 1.0
	_collision_shape.set_deferred("disabled", false)


func configure_boss(player: CharacterBody2D, host: Node, start_position: Vector2, left_bound: float, right_bound: float) -> void:
	target_player = player
	main_scene = host
	mode = "boss"
	is_dead = false
	_frozen = false
	global_position = start_position
	velocity = Vector2.ZERO
	_controller.reset()
	_controller.set("_boss_x", global_position.x)
	_controller.set("_facing", -1 if target_player.global_position.x < global_position.x else 1)
	_controller.set("_player_x", target_player.global_position.x)
	_controller.set("_player_y", target_player.global_position.y)
	_phase_three_elapsed = 0.0
	_phase_three_attack_cooldown = 1.0
	_wall_breach_sent = false
	_cliffhanger_sent = false
	_was_phase_three = false
	_courtward_movement = false
	_collision_shape.set_deferred("disabled", false)
	health_changed.emit(hp, max_hp)


func configure_nightmare_preview(player: CharacterBody2D, host: Node, start_position: Vector2, left_bound: float, right_bound: float, start_transformed: bool = true) -> void:
	configure_boss(player, host, start_position, left_bound, right_bound)
	if start_transformed:
		_controller.set("phase", 2)
		_controller.set("state", FinalVenomBossScript.State.TRANSFORMING)
		_controller.set("_scale", 1.0)
		_controller.set("_transform_progress", 0.0)
		_was_phase_three = false
	else:
		_controller.set("phase", 3)
		_controller.set("state", FinalVenomBossScript.State.PHASE_THREE)
		_controller.set("_scale", 1.56)
		_controller.set("_transform_progress", 1.0)
		_was_phase_three = true
	_controller.set("_mask_expression", "squint")
	_controller.set("_mask_expression_timer", 2.0)
	_phase_three_elapsed = 0.0
	_phase_three_attack_cooldown = 1.0
	health_changed.emit(hp, max_hp)
	phase_changed.emit(3 if not start_transformed else 2)
	queue_redraw()


func advance_into_courtyard() -> void:
	_courtward_movement = true
	if is_instance_valid(_controller):
		_controller.set_mask_expression("squint", 2.0)


func set_frozen(frozen: bool) -> void:
	_frozen = frozen
	velocity = Vector2.ZERO
	set_physics_process(not frozen)
	set_process(not frozen)


func _physics_process(delta: float) -> void:
	if is_dead or _frozen:
		return
	if not is_instance_valid(target_player) or bool(target_player.get("is_dead")):
		velocity.x = move_toward(velocity.x, 0.0, 800.0 * delta)
		velocity.y += GRAVITY * delta
		move_and_slide()
		return

	_chase_web_timer = maxf(0.0, _chase_web_timer - delta)
	_controller.set("_boss_x", global_position.x)
	_controller.set("_facing", 1 if target_player.global_position.x > global_position.x else -1)
	_controller.set_player_context(
		target_player.global_position.x,
		target_player.global_position.y,
		float(target_player.get("_invuln_timer")) > 0.10,
		not target_player.is_on_floor()
	)

	if mode == "chase":
		_process_chase(delta)
	else:
		_process_boss_fight(delta)
	_controller.set("_boss_x", global_position.x)
	_update_collision_scale()
	queue_redraw()


func _process_chase(delta: float) -> void:
	_chase_attack_cooldown = maxf(0.0, _chase_attack_cooldown - delta)
	var dx := target_player.global_position.x - global_position.x
	var direction := signf(dx)
	if absf(dx) > 225.0:
		var speed := 520.0 if _chase_web_timer <= 0.0 else 260.0
		velocity.x = move_toward(velocity.x, direction * speed, 1050.0 * delta)
		_controller.set("state", 0)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 1300.0 * delta)
		if _chase_attack_cooldown <= 0.0:
			_controller.set("_attack_target_x", target_player.global_position.x)
			_controller.set("_attack_facing", int(signf(dx)) if not is_zero_approx(dx) else -1)
			_controller.set("state", 3)
			_controller.set("_state_timer", 0.72)
			_chase_attack_cooldown = 2.0
	_controller.set("_anim_time", float(_controller.get("_anim_time")) + delta)
	_controller.set("_tendril_wave", float(_controller.get("_tendril_wave")) + delta)
	_update_mask_blink(delta)
	if int(_controller.get("state")) == 3:
		_controller.set("_state_timer", maxf(0.0, float(_controller.get("_state_timer")) - delta))
		if float(_controller.get("_state_timer")) <= 0.0:
			var hit_range := absf(target_player.global_position.x - global_position.x) <= 520.0
			if hit_range and target_player.is_on_floor():
				target_player.call("take_damage", 8, Vector2(float(_controller.get("_facing")) * 260.0, -240.0))
			_controller.set("state", 11)
			_controller.set("_state_timer", 0.55)
	elif int(_controller.get("state")) == 11:
		_controller.set("_state_timer", maxf(0.0, float(_controller.get("_state_timer")) - delta))
		if float(_controller.get("_state_timer")) <= 0.0:
			_controller.set("state", 0)
	if _chase_web_timer > 0.0:
		velocity.x *= 0.985
	_apply_gravity_and_move(delta)


func _process_boss_fight(delta: float) -> void:
	if phase == 3:
		_process_phase_three(delta)
		return
	_controller.update(delta)
	var desired_x := float(_controller.get("_boss_x"))
	if int(_controller.get("state")) == 0:
		var dx := target_player.global_position.x - global_position.x
		var direction := signf(dx)
		if absf(dx) > 258.0:
			var chase_speed := 210.0 if phase == 1 else 265.0
			desired_x = move_toward(global_position.x, target_player.global_position.x - direction * 212.0, chase_speed * delta)
	_controller.set("_boss_x", desired_x)
	velocity.x = (desired_x - global_position.x) / maxf(delta, 0.0001)
	_apply_gravity_and_move(delta)
	_controller.set("_boss_x", global_position.x)
	if phase == 3 and not _was_phase_three:
		_was_phase_three = true
		phase_three_started.emit()


func _process_phase_three(delta: float) -> void:
	_phase_three_elapsed += delta
	_phase_three_attack_cooldown = maxf(0.0, _phase_three_attack_cooldown - delta)
	var dx := target_player.global_position.x - global_position.x
	if _courtward_movement and global_position.x < 4480.0:
		velocity.x = move_toward(velocity.x, 205.0, 720.0 * delta)
	elif absf(dx) > 160.0:
		velocity.x = move_toward(velocity.x, signf(dx) * 205.0, 600.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
	if _phase_three_attack_cooldown <= 0.0:
		_phase_three_attack_cooldown = 1.85
		var reach := absf(dx) <= 640.0
		var safe_damage := maxi(0, int(target_player.get("hp")) - 1)
		if reach and safe_damage > 0 and target_player.is_on_floor() and float(target_player.get("_invuln_timer")) <= 0.0:
			target_player.call("take_damage", mini(9, safe_damage), Vector2(signf(dx) * 300.0, -280.0))
			if is_instance_valid(main_scene) and main_scene.has_method("add_shake"):
				main_scene.add_shake(8.0)
	_controller.set("_anim_time", float(_controller.get("_anim_time")) + delta)
	_controller.set("_tendril_wave", float(_controller.get("_tendril_wave")) + delta)
	_apply_gravity_and_move(delta)
	if _phase_three_elapsed >= 10.0 and not _cliffhanger_sent:
		_cliffhanger_sent = true
		cliffhanger_reached.emit()


func _apply_gravity_and_move(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0.0
	move_and_slide()


func _update_collision_scale() -> void:
	if _collision_shape == null:
		return
	var visual_scale := float(_controller.get("_scale"))
	var rectangle := _collision_shape.shape as RectangleShape2D
	if rectangle != null:
		rectangle.size = Vector2(112.0 * visual_scale, 224.0 * visual_scale)
	_collision_shape.position = Vector2(0.0, -112.0 * visual_scale)


func take_hit(damage: int, _knockback: Vector2, heavy: bool = false) -> void:
	if is_dead:
		return
	if mode == "chase":
		_controller.set("_hit_flash", 0.13)
		_chase_web_timer = maxf(_chase_web_timer, 0.35 if heavy else 0.22)
		queue_redraw()
		return
	_controller.take_player_hit(damage, heavy, self)
	queue_redraw()


func apply_web(duration: float, _symbiote: bool = false) -> void:
	if is_dead:
		return
	if mode == "chase":
		_chase_web_timer = maxf(_chase_web_timer, duration * 0.65)
	else:
		_controller.apply_web(duration)
	queue_redraw()


func is_webbed() -> bool:
	if mode == "chase":
		return _chase_web_timer > 0.0
	return float(_controller.get("_web_timer")) > 0.0


func is_winding_up() -> bool:
	if mode == "chase":
		return int(_controller.get("state")) == 3
	return int(_controller.get("state")) in [1, 3, 5, 7, 9]


func is_winding_up() -> bool:
	return mode == "boss" and int(_controller.get("state")) in [1, 3, 5, 7, 9]


func enter_combat_stagger(duration: float) -> void:
	if mode != "boss" or is_dead:
		return
	_controller.enter_combat_stagger(duration)
	queue_redraw()


func can_be_hit() -> bool:
	return mode == "boss" and _controller.can_be_hit()


func destroy_by_resonance() -> void:
	if is_dead:
		return
	is_dead = true
	remove_from_group("enemies")
	_collision_shape.set_deferred("disabled", true)
	velocity = Vector2.ZERO
	set_physics_process(false)
	set_process(false)
	queue_free()


func _on_controller_health_changed(current_hp: int, maximum_hp: int) -> void:
	health_changed.emit(current_hp, maximum_hp)


func _on_controller_phase_changed(next_phase: int) -> void:
	phase_changed.emit(next_phase)


func _on_transformation_started() -> void:
	if not _wall_breach_sent:
		_wall_breach_sent = true
		wall_breach_requested.emit()


func _on_transformation_finished() -> void:
	_was_phase_three = true
	phase_three_started.emit()


func _on_controller_player_hit(damage: int, knockback: Vector2) -> void:
	if is_instance_valid(target_player) and not bool(target_player.get("is_dead")):
		target_player.call("take_damage", damage, knockback)
	if is_instance_valid(main_scene) and main_scene.has_method("add_shake"):
		main_scene.add_shake(8.0 if damage < 22 else 12.0)


func _update_mask_blink(delta: float) -> void:
	var cooldown := maxf(0.0, float(_controller.get("_mask_blink_cooldown")) - delta)
	var blink := maxf(0.0, float(_controller.get("_mask_blink_timer")) - delta)
	if cooldown <= 0.0 and blink <= 0.0:
		blink = 0.13
		cooldown = randf_range(2.5, 4.4)
	_controller.set("_mask_blink_cooldown", cooldown)
	_controller.set("_mask_blink_timer", blink)


func is_final_venom() -> bool:
	return true


func _draw() -> void:
	_controller.draw_into(self, global_position)
