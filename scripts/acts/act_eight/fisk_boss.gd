extends CharacterBody2D
class_name FiskBoss

signal health_changed(current_hp: int, maximum_hp: int)
signal phase_changed(next_phase: int)
signal defeated(boss: CharacterBody2D)
signal attack_committed(attack_name: String)

const GRAVITY := 1950.0
const MAX_HP := 1900
const MOVE_SPEED := 172.0
const RUN_SPEED := 258.0
const CHARGE_SPEED := 560.0

enum State {
 INTRO,
 APPROACH,
 TELEGRAPH_PUNCH,
 PUNCH,
 TELEGRAPH_CHARGE,
 CHARGE,
 TELEGRAPH_SLAM,
 SLAM,
 RECOVERY,
 STAGGER,
 PURSUIT,
 DEFEATED
}

@export var max_hp: int = MAX_HP
@export var score_value: int = 4500

var hp: int = MAX_HP
var is_dead := false
var target_player: CharacterBody2D
var main_scene: Node
var arena: Node2D
var state: State = State.INTRO
var phase: int = 1
var facing := -1
var pursuit_mode := false

var _state_timer := 1.3
var _attack_cycle := 0
var _attack_resolved := false
var _web_timer := 0.0
var _hurt_flash := 0.0
var _stagger_timer := 0.0
var _charge_direction := -1.0
var _charge_hit := false
var _anim_time := 0.0
var _recovery_after_stagger := State.APPROACH
var _last_position := Vector2.ZERO
var _was_airborne := false
var _landing_timer := 0.0
var _rooftop_world: Node2D
var _rooftop_platforms: Array[Dictionary] = []
var _rooftop_platform_index := 0
var _rooftop_jump_target_index := -1
var _rooftop_jump_horizontal_speed := 0.0
var _rooftop_jump_timer := 0.0
var _rooftop_jump_count := 0
var _visual: FiskVisual


func _ready() -> void:
 add_to_group("enemies")
 collision_layer = 4
 collision_mask = 9
 _visual = get_node_or_null("FiskVisual") as FiskVisual
 hp = maxi(1, max_hp)
 _last_position = global_position
 if _visual:
  _visual.set_facing(facing)
 _set_motion("idle")
 health_changed.emit(hp, max_hp)


func setup(player: CharacterBody2D, host: Node, arena_node: Node2D = null) -> void:
 target_player = player
 main_scene = host
 arena = arena_node


func start_pursuit(player: CharacterBody2D) -> void:
 target_player = player
 pursuit_mode = true
 is_dead = false
 state = State.PURSUIT
 _state_timer = 0.0
 _landing_timer = 0.0
 set_physics_process(true)
 _set_motion("run")


func configure_rooftop_route(world: Node2D) -> void:
 _rooftop_world = world
 _rooftop_platforms.clear()
 _rooftop_platform_index = 0
 _rooftop_jump_target_index = -1
 _rooftop_jump_horizontal_speed = 0.0
 _rooftop_jump_timer = 0.0
 _rooftop_jump_count = 0
 if not is_instance_valid(world) or not world.has_method("get_platform_data"):
  _rooftop_world = null
  return
 var route: Array = world.call("get_platform_data")
 for entry in route:
  if entry is Dictionary:
   _rooftop_platforms.append(entry.duplicate(true))
 if _rooftop_platforms.is_empty():
  _rooftop_world = null
  return
 var local_x := world.to_local(global_position).x
 for index in range(_rooftop_platforms.size()):
  var platform: Dictionary = _rooftop_platforms[index]
  var left_edge := float(platform["x"]) - float(platform["width"]) * 0.5
  var right_edge := left_edge + float(platform["width"])
  if local_x <= right_edge + 110.0:
   _rooftop_platform_index = index
   return
 _rooftop_platform_index = _rooftop_platforms.size() - 1


func get_rooftop_platform_index() -> int:
 return _rooftop_platform_index


func get_rooftop_jump_count() -> int:
 return _rooftop_jump_count


func _try_start_rooftop_jump() -> bool:
 if not is_instance_valid(_rooftop_world) or _rooftop_platforms.size() < 2:
  return false
 if _rooftop_jump_target_index >= 0 or _rooftop_platform_index >= _rooftop_platforms.size() - 1:
  return false
 var current: Dictionary = _rooftop_platforms[_rooftop_platform_index]
 var next: Dictionary = _rooftop_platforms[_rooftop_platform_index + 1]
 var local_x := _rooftop_world.to_local(global_position).x
 var current_right := float(current["x"]) + float(current["width"]) * 0.5
 if local_x < current_right - 105.0:
  return false
 var next_left := float(next["x"]) - float(next["width"]) * 0.5
 var target_x := next_left + minf(154.0, float(next["width"]) * 0.30)
 var travel_x := target_x - local_x
 if travel_x <= 120.0:
  return false
 # Solve the ballistic arc for the actual roof-height difference. Fisk is
 # heavy, so he uses a forceful, low forward leap rather than a floaty jump.
 var flight_time := clampf(travel_x / 500.0, 0.64, 0.80)
 var height_delta := float(next["top"]) - float(current["top"])
 velocity.x = travel_x / flight_time
 velocity.y = (height_delta - 0.5 * GRAVITY * flight_time * flight_time) / flight_time
 _rooftop_jump_horizontal_speed = velocity.x
 _rooftop_jump_timer = flight_time
 _rooftop_jump_target_index = _rooftop_platform_index + 1
 _set_motion("jump")
 if is_instance_valid(main_scene) and main_scene.has_method("add_shake"):
  main_scene.add_shake(3.0)
 SoundFX.boost_music(0.5, 1.0)
 return true


func hold_for_note_standoff(player: CharacterBody2D, distance: float = 250.0) -> void:
 if not is_instance_valid(player) or is_dead:
  return
 target_player = player
 pursuit_mode = false
 state = State.INTRO
 _state_timer = 9999.0
 velocity = Vector2.ZERO
 if _visual:
  _visual.set_locomotion_speed(0.0)
 global_position = player.global_position + Vector2(-absf(distance), 0.0)
 facing = 1
 _set_motion("idle")
 set_physics_process(false)


func begin_boss_fight(player: CharacterBody2D, host: Node, arena_node: Node2D = null) -> void:
 setup(player, host, arena_node)
 configure_rooftop_route(null)
 pursuit_mode = false
 state = State.INTRO
 _state_timer = 1.45
 velocity = Vector2.ZERO
 if _visual:
  _visual.set_locomotion_speed(0.0)
 _set_motion("idle")


func is_webbed() -> bool:
 return _web_timer > 0.0


func is_winding_up() -> bool:
 return state in [State.TELEGRAPH_PUNCH, State.TELEGRAPH_CHARGE, State.TELEGRAPH_SLAM]


func is_committing_attack() -> bool:
 return state in [State.TELEGRAPH_PUNCH, State.PUNCH, State.TELEGRAPH_CHARGE, State.CHARGE, State.TELEGRAPH_SLAM, State.SLAM]


func apply_web(duration: float, _symbiote: bool = false) -> void:
 if is_dead:
  return
 _web_timer = maxf(_web_timer, duration)
 if state == State.CHARGE:
  velocity.x *= 0.48
 elif state == State.APPROACH:
  velocity.x *= 0.72
 if _web_timer > 0.65 and state in [State.APPROACH, State.RECOVERY]:
  _enter_stagger(0.34)


func take_hit(amount: int, knockback: Vector2, heavy: bool = false) -> void:
 if is_dead or state == State.DEFEATED or amount <= 0:
  return
 var incoming := amount
 if _web_timer > 0.0:
  incoming = int(round(float(incoming) * 1.12))
 hp = maxi(0, hp - incoming)
 velocity.x = knockback.x * (0.32 if phase >= 3 else 0.42)
 velocity.y = minf(knockback.y * 0.32, -90.0)
 _hurt_flash = 0.2
 if _visual:
  _visual.play_hit_flash()
 if is_instance_valid(main_scene) and main_scene.has_method("add_shake"):
  main_scene.add_shake(8.5 if heavy else 4.8)
 if is_instance_valid(arena) and arena.has_method("trigger_impact_flash"):
  arena.call("trigger_impact_flash", 0.58 if heavy else 0.28)
 SoundFX.boost_music(0.82 if heavy else 0.48, 1.4)
 health_changed.emit(hp, max_hp)
 _update_phase()
 if heavy and state not in [State.DEFEATED, State.TELEGRAPH_SLAM]:
  _enter_stagger(0.42 if phase == 1 else 0.3)
 elif state == State.APPROACH or state == State.RECOVERY:
  _set_motion("hurt")
  _state_timer = 0.15
 if hp <= 0:
  _defeat()


func enter_combat_stagger(duration: float) -> void:
 if is_dead:
  return
 _enter_stagger(maxf(0.2, duration))


func _enter_stagger(duration: float) -> void:
 if state == State.DEFEATED:
  return
 _recovery_after_stagger = State.APPROACH
 state = State.STAGGER
 _stagger_timer = duration
 _state_timer = duration
 velocity.x *= 0.2
 _set_motion("hurt")


func _update_phase() -> void:
 var ratio := float(hp) / float(max_hp)
 var next_phase := 1
 if ratio <= 0.62:
  next_phase = 2
 if ratio <= 0.28:
  next_phase = 3
 if next_phase != phase:
  phase = next_phase
  phase_changed.emit(phase)
  if is_instance_valid(main_scene) and main_scene.has_method("add_shake"):
   main_scene.add_shake(13.0 if phase == 2 else 18.0)
  SoundFX.boost_music(1.0, 3.8 if phase == 2 else 7.0)
  if is_instance_valid(arena) and arena.has_method("trigger_impact_flash"):
   arena.call("trigger_impact_flash", 0.90)
  if phase == 2:
   _set_motion("roar")
   _state_timer = 0.55
   state = State.RECOVERY
  elif phase == 3:
   _set_motion("roar")
   _state_timer = 0.65
   state = State.RECOVERY


func _set_motion(next_motion: String) -> void:
 if is_instance_valid(_visual):
  _visual.set_motion(next_motion)
  _visual.set_facing(facing)


func _face_player() -> float:
 if not is_instance_valid(target_player):
  return 0.0
 var dx := target_player.global_position.x - global_position.x
 if absf(dx) > 6.0:
  facing = 1 if dx > 0.0 else -1
  if _visual:
   _visual.set_facing(facing)
 return dx


func _physics_process(delta: float) -> void:
 _anim_time += delta
 _web_timer = maxf(0.0, _web_timer - delta)
 _hurt_flash = maxf(0.0, _hurt_flash - delta)
 if _visual:
  _visual.set_locomotion_speed(absf(velocity.x))
 if state == State.DEFEATED:
  velocity.x = move_toward(velocity.x, 0.0, 1300.0 * delta)
  if not is_on_floor():
   velocity.y += GRAVITY * delta
  move_and_slide()
  return

 if not is_on_floor():
  velocity.y += GRAVITY * delta
  _was_airborne = true
 else:
  if _was_airborne:
   _was_airborne = false
   _landing_timer = 0.30
   _set_motion("land")
   if _rooftop_jump_target_index >= 0:
    var route_position := _rooftop_world.to_local(global_position) if is_instance_valid(_rooftop_world) else global_position
    var landing: Dictionary = _rooftop_platforms[_rooftop_jump_target_index]
    var landing_left := float(landing["x"]) - float(landing["width"]) * 0.5
    var landing_right := landing_left + float(landing["width"])
    if route_position.x >= landing_left - 86.0 and route_position.x <= landing_right + 60.0:
     _rooftop_platform_index = _rooftop_jump_target_index
     _rooftop_jump_count += 1
     if is_instance_valid(main_scene) and main_scene.has_method("add_shake"):
      main_scene.add_shake(11.5)
     SoundFX.play_sfx("heavy")
     SoundFX.boost_music(0.72, 1.8)
    _rooftop_jump_target_index = -1
    _rooftop_jump_timer = 0.0
   if velocity.y > 360.0:
    if is_instance_valid(main_scene) and main_scene.has_method("add_shake"):
     main_scene.add_shake(10.0)
    if is_instance_valid(arena) and arena.has_method("trigger_impact_flash"):
     arena.call("trigger_impact_flash", 0.52)
    SoundFX.play_sfx("heavy")
  velocity.y = 0.0

 if not is_instance_valid(target_player) or target_player.is_dead:
  velocity.x = move_toward(velocity.x, 0.0, 1100.0 * delta)
  move_and_slide()
  return

 var dx := _face_player()
 var distance := absf(dx)
 var web_multiplier := 0.56 if _web_timer > 0.0 else 1.0
 var desired_x := 0.0

 if pursuit_mode or state == State.PURSUIT:
  if not is_on_floor() and _rooftop_jump_target_index >= 0:
   _rooftop_jump_timer = maxf(0.0, _rooftop_jump_timer - delta)
   velocity.x = _rooftop_jump_horizontal_speed
   _set_motion("jump" if velocity.y < -110.0 else "fall")
   if _visual:
    _visual.set_locomotion_speed(absf(velocity.x))
   move_and_slide()
   return
  var dir := signf(dx)
  if dir == 0.0:
   dir = float(facing)
  if is_on_floor() and _try_start_rooftop_jump():
   if _visual:
    _visual.set_locomotion_speed(absf(velocity.x))
   move_and_slide()
   return
  if distance <= 126.0:
   desired_x = 0.0
   _set_motion("idle")
  else:
   desired_x = dir * RUN_SPEED * 1.52 * web_multiplier
   if not is_on_floor():
    _set_motion("fall")
   elif _landing_timer > 0.0:
    _landing_timer = maxf(0.0, _landing_timer - delta)
    _set_motion("land")
    velocity.x = move_toward(velocity.x, desired_x * 0.34, 1850.0 * delta)
    if _visual:
     _visual.set_locomotion_speed(absf(velocity.x))
    move_and_slide()
    return
   else:
    _set_motion("run")
  velocity.x = move_toward(velocity.x, desired_x, 1550.0 * delta)
  if _visual:
   _visual.set_locomotion_speed(absf(velocity.x))
  move_and_slide()
  return

 match state:
  State.INTRO:
   _state_timer -= delta
   velocity.x = move_toward(velocity.x, 0.0, 1600.0 * delta)
   _set_motion("idle")
   if _state_timer <= 0.0:
    state = State.APPROACH
  State.APPROACH:
   if distance > 144.0:
    var direction := signf(dx)
    desired_x = direction * (MOVE_SPEED if distance > 260.0 else MOVE_SPEED * 0.58) * web_multiplier
    _set_motion("run" if distance > 270.0 else "walk")
   else:
    velocity.x = move_toward(velocity.x, 0.0, 1900.0 * delta)
    _begin_next_attack()
   if state == State.APPROACH:
    velocity.x = move_toward(velocity.x, desired_x, 1250.0 * delta)
  State.TELEGRAPH_PUNCH:
   velocity.x = move_toward(velocity.x, 0.0, 2100.0 * delta)
   _state_timer -= delta
   _set_motion("heavy_attack" if phase >= 2 else "attack")
   if _state_timer <= 0.0:
    state = State.PUNCH
    _state_timer = 0.30
    _attack_resolved = false
    _set_motion("punch")
  State.PUNCH:
   velocity.x = move_toward(velocity.x, 0.0, 2200.0 * delta)
   _state_timer -= delta
   if not _attack_resolved and _state_timer <= 0.17:
    _attack_resolved = true
    _resolve_punch()
   if _state_timer <= 0.0:
    _begin_recovery(0.65 if phase == 1 else 0.48)
  State.TELEGRAPH_CHARGE:
   velocity.x = move_toward(velocity.x, 0.0, 2200.0 * delta)
   _state_timer -= delta
   _set_motion("heavy_attack")
   if _state_timer <= 0.0:
    state = State.CHARGE
    _state_timer = 0.82
    _charge_direction = float(facing)
    _charge_hit = false
    _set_motion("run")
    attack_committed.emit("charge")
    if is_instance_valid(main_scene) and main_scene.has_method("add_shake"):
     main_scene.add_shake(5.5)
    SoundFX.boost_music(0.72, 1.4)
  State.CHARGE:
   velocity.x = move_toward(velocity.x, _charge_direction * CHARGE_SPEED * web_multiplier, 2200.0 * delta)
   _state_timer -= delta
   if not _charge_hit and distance < 118.0 and signf(dx) == _charge_direction:
    _charge_hit = true
    _damage_player(24, Vector2(_charge_direction * 720.0, -330.0))
   if _state_timer <= 0.0 or is_on_wall():
    _begin_recovery(0.78)
  State.TELEGRAPH_SLAM:
   velocity.x = move_toward(velocity.x, 0.0, 2200.0 * delta)
   _state_timer -= delta
   _set_motion("heavy_attack")
   if _state_timer <= 0.0:
    state = State.SLAM
    _state_timer = 0.34
    _attack_resolved = false
    _set_motion("slam")
  State.SLAM:
   velocity.x = move_toward(velocity.x, 0.0, 2400.0 * delta)
   _state_timer -= delta
   if not _attack_resolved and _state_timer <= 0.20:
    _attack_resolved = true
    _resolve_slam()
   if _state_timer <= 0.0:
    _begin_recovery(0.9)
  State.RECOVERY:
   velocity.x = move_toward(velocity.x, 0.0, 1800.0 * delta)
   _state_timer -= delta
   if _state_timer <= 0.0:
    state = State.APPROACH
    _set_motion("idle")
  State.STAGGER:
   velocity.x = move_toward(velocity.x, 0.0, 1750.0 * delta)
   _stagger_timer -= delta
   if _stagger_timer <= 0.0:
    state = State.APPROACH
    _set_motion("idle")
  _:
   velocity.x = move_toward(velocity.x, 0.0, 1600.0 * delta)

 move_and_slide()


func _begin_next_attack() -> void:
 _attack_cycle += 1
 if phase == 1:
  state = State.TELEGRAPH_PUNCH
  _state_timer = 0.62
 elif phase == 2:
  if _attack_cycle % 3 == 0:
   state = State.TELEGRAPH_CHARGE
   _state_timer = 0.92
  else:
   state = State.TELEGRAPH_PUNCH
   _state_timer = 0.55
 else:
  if _attack_cycle % 3 == 0:
   state = State.TELEGRAPH_SLAM
   _state_timer = 0.78
  elif _attack_cycle % 2 == 0:
   state = State.TELEGRAPH_CHARGE
   _state_timer = 0.78
  else:
   state = State.TELEGRAPH_PUNCH
   _state_timer = 0.44


func _begin_recovery(duration: float) -> void:
 state = State.RECOVERY
 _state_timer = duration
 _attack_resolved = false
 _set_motion("idle")


func _resolve_punch() -> void:
 attack_committed.emit("punch")
 var dx := target_player.global_position.x - global_position.x
 if absf(dx) <= 188.0 and absf(target_player.global_position.y - global_position.y) < 105.0:
  var direction := 1.0 if dx >= 0.0 else -1.0
  _damage_player(17 if phase == 1 else 21, Vector2(direction * 480.0, -250.0))
 if is_instance_valid(main_scene) and main_scene.has_method("add_shake"):
  main_scene.add_shake(9.0 if phase >= 2 else 7.5)
 if is_instance_valid(arena) and arena.has_method("trigger_impact_flash"):
  arena.call("trigger_impact_flash", 0.34)
 SoundFX.boost_music(0.62, 1.3)


func _resolve_slam() -> void:
 attack_committed.emit("ground_slam")
 if is_instance_valid(target_player) and global_position.distance_to(target_player.global_position) <= 330.0:
  var direction := signf(target_player.global_position.x - global_position.x)
  if direction == 0.0:
   direction = float(facing)
  _damage_player(26, Vector2(direction * 620.0, -390.0))
 if is_instance_valid(arena) and arena.has_method("damage_near"):
  arena.call("damage_near", global_position.x, 1.0)
 if is_instance_valid(arena) and arena.has_method("trigger_impact_flash"):
  arena.call("trigger_impact_flash", 1.0)
 if is_instance_valid(main_scene) and main_scene.has_method("add_shake"):
  main_scene.add_shake(18.0 if phase >= 3 else 15.0)
 if is_instance_valid(main_scene) and main_scene.has_method("trigger_hit_stop"):
  main_scene.call("trigger_hit_stop", 0.055)
 SoundFX.boost_music(1.0, 2.6)


func _damage_player(amount: int, knockback: Vector2) -> void:
 if is_instance_valid(target_player) and target_player.has_method("take_damage"):
  target_player.take_damage(amount, knockback)
  if is_instance_valid(main_scene) and main_scene.has_method("add_shake"):
   main_scene.add_shake(6.0 if amount < 22 else 10.5)
  if is_instance_valid(arena) and arena.has_method("trigger_impact_flash"):
   arena.call("trigger_impact_flash", 0.42 if amount < 22 else 0.76)
  SoundFX.play_sfx("heavy" if amount >= 22 else "punch")
  SoundFX.boost_music(0.7 if amount < 22 else 0.92, 1.6)


func _defeat() -> void:
 if is_dead:
  return
 is_dead = true
 pursuit_mode = false
 state = State.DEFEATED
 velocity = Vector2.ZERO
 _set_motion("defeated")
 defeated.emit(self)


func get_phase() -> int:
 return phase


func get_health_ratio() -> float:
 return float(hp) / float(maxi(1, max_hp))
