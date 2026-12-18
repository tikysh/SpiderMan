extends Node2D
class_name FiskVisual

## Shared procedural Kingpin model. Every body part is drawn under one root
## transform; the head is attached to the neck/torso anchor and never receives
## an independent world-space offset.

const INK := Color(0.012, 0.014, 0.021)
const SUIT := Color(0.91, 0.91, 0.86)
const SUIT_LIGHT := Color(1.0, 0.99, 0.94)
const SUIT_SHADOW := Color(0.58, 0.61, 0.63)
const SHIRT := Color(0.075, 0.105, 0.16)
const TIE := Color(0.54, 0.12, 0.17)
const SKIN := Color(0.72, 0.57, 0.47)
const SKIN_LIGHT := Color(0.88, 0.72, 0.60)
const SKIN_SHADOW := Color(0.43, 0.31, 0.29)

var facing: int = -1
var uniform_scale: float = 1.0
var motion: String = "idle"
var _clock: float = 0.0
var _action_clock: float = 1.0
var _walk_blend: float = 0.0
var _run_blend: float = 0.0
var _attack_blend: float = 0.0
var _hurt_blend: float = 0.0
var _roar_blend: float = 0.0
var _fall_blend: float = 0.0
var _jump_blend: float = 0.0
var _land_blend: float = 0.0
var _defeat_blend: float = 0.0
var _blink_clock: float = 0.0
var _hit_flash: float = 0.0
var _locomotion_speed: float = 0.0
var _stride_phase: float = 0.0
var _last_gait_pose: Dictionary = {}


func _draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
 # A zero-height roar mouth is a line, not a valid filled polygon. Skip tiny
 # ellipses so idle frames never submit degenerate geometry to the renderer.
 if radii.x <= 0.5 or radii.y <= 0.5:
  return
 var points := PackedVector2Array()
 for i in range(32):
  var angle := TAU * float(i) / 32.0
  points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
 draw_colored_polygon(points, color)

func set_motion(next_motion: String) -> void:
 if next_motion == motion:
  return
 motion = next_motion
 _action_clock = 0.0
 if motion == "hurt":
  _hit_flash = 0.22


func set_locomotion_speed(speed: float) -> void:
 _locomotion_speed = maxf(0.0, speed)


func get_gait_debug_pose() -> Dictionary:
 return _last_gait_pose.duplicate(true)


func _refresh_gait_debug_pose() -> void:
 var stride := sin(_stride_phase)
 var opposite_stride := sin(_stride_phase + PI)
 var leg_span := 17.0 + 5.0 * _run_blend
 var front_knee := Vector2(maxf(10.0, leg_span + stride * (8.0 * _walk_blend + 15.0 * _run_blend)), -38.0 + maxf(0.0, -stride) * 5.0)
 var front_foot := Vector2(maxf(18.0, leg_span + stride * (14.0 * _walk_blend + 25.0 * _run_blend)), -7.0 + maxf(0.0, -stride) * 5.0)
 var rear_knee := Vector2(minf(-10.0, -leg_span + opposite_stride * (8.0 * _walk_blend + 15.0 * _run_blend)), -39.0 + maxf(0.0, -opposite_stride) * 5.0)
 var rear_foot := Vector2(minf(-18.0, -leg_span + opposite_stride * (14.0 * _walk_blend + 25.0)), -7.0 + maxf(0.0, -opposite_stride) * 5.0)
 var facing_sign := float(facing)
 if _fall_blend > 0.01:
  front_knee = front_knee.lerp(Vector2(29.0 * facing_sign, -27.0), _fall_blend)
  front_foot = front_foot.lerp(Vector2(58.0 * facing_sign, -43.0), _fall_blend)
  rear_knee = rear_knee.lerp(Vector2(-31.0 * facing_sign, -23.0), _fall_blend)
  rear_foot = rear_foot.lerp(Vector2(-57.0 * facing_sign, -40.0), _fall_blend)
 if (_attack_blend > 0.2 or _hurt_blend > 0.2) and _fall_blend < 0.2:
  front_knee = front_knee.lerp(Vector2(24.0 * facing_sign, -33.0), _attack_blend * 0.35 + _hurt_blend * 0.35)
  front_foot = front_foot.lerp(Vector2(35.0 * facing_sign, -5.0), _attack_blend * 0.34)
 if _fall_blend < 0.35:
  front_knee.x = facing_sign * maxf(8.0, front_knee.x * facing_sign)
  front_foot.x = facing_sign * maxf(16.0, front_foot.x * facing_sign)
  rear_knee.x = -facing_sign * maxf(8.0, -rear_knee.x * facing_sign)
  rear_foot.x = -facing_sign * maxf(16.0, -rear_foot.x * facing_sign)
 _last_gait_pose = {
  "phase": _stride_phase,
  "speed": _locomotion_speed,
  "facing": facing,
  "front_knee_x": front_knee.x,
  "rear_knee_x": rear_knee.x,
  "front_foot_x": front_foot.x,
  "rear_foot_x": rear_foot.x
 }


func set_facing(direction: int) -> void:
 facing = 1 if direction >= 0 else -1


func play_hit_flash() -> void:
 _hit_flash = 0.24


func get_motion_blends() -> Dictionary:
 return {
  "walk": _walk_blend,
  "run": _run_blend,
  "attack": _attack_blend,
  "hurt": _hurt_blend,
  "roar": _roar_blend,
  "fall": _fall_blend,
  "jump": _jump_blend,
  "land": _land_blend,
  "defeat": _defeat_blend
 }


func get_head_anchor() -> Vector2:
 return Vector2(0.0, -192.0)


func get_neck_anchor() -> Vector2:
 return Vector2(0.0, -160.0)


func is_head_connected() -> bool:
 # The neck overlaps both the collar and head by design.
 return get_head_anchor().y < get_neck_anchor().y and absf(get_head_anchor().x - get_neck_anchor().x) < 1.0


func _process(delta: float) -> void:
 _clock += delta
 _blink_clock += delta
 _action_clock += delta
 _hit_flash = maxf(0.0, _hit_flash - delta)
 var target_walk := 1.0 if motion == "walk" else 0.0
 var target_run := 1.0 if motion == "run" else 0.0
 var target_attack := 1.0 if motion in ["attack", "punch", "heavy_attack", "slam", "grab"] else 0.0
 var target_hurt := 1.0 if motion == "hurt" else 0.0
 var target_roar := 1.0 if motion == "roar" else 0.0
 var target_fall := 1.0 if motion == "fall" else 0.0
 var target_jump := 1.0 if motion == "jump" else 0.0
 var target_land := 1.0 if motion == "land" else 0.0
 var target_defeat := 1.0 if motion == "defeated" else 0.0
 # Exponential easing is frame-rate independent and avoids a hard pose snap
 # when the AI changes from walk to run, wind-up to punch, or fall to landing.
 var locomotion_alpha := 1.0 - exp(-delta * 9.0)
 var action_alpha := 1.0 - exp(-delta * 11.5)
 var reaction_alpha := 1.0 - exp(-delta * 8.0)
 _walk_blend = lerpf(_walk_blend, target_walk, locomotion_alpha)
 _run_blend = lerpf(_run_blend, target_run, locomotion_alpha)
 # Step phase follows actual horizontal movement instead of a fixed treadmill.
 var speed_ratio := clampf(_locomotion_speed / 390.0, 0.0, 1.15)
 var step_rate := (3.0 * _walk_blend + 5.8 * _run_blend) * speed_ratio
 _stride_phase = fposmod(_stride_phase + delta * step_rate, TAU)
 _fall_blend = lerpf(_fall_blend, target_fall, locomotion_alpha)
 _jump_blend = lerpf(_jump_blend, target_jump, action_alpha)
 _land_blend = lerpf(_land_blend, target_land, action_alpha)
 _attack_blend = lerpf(_attack_blend, target_attack, action_alpha)
 _hurt_blend = lerpf(_hurt_blend, target_hurt, reaction_alpha)
 _roar_blend = lerpf(_roar_blend, target_roar, 1.0 - exp(-delta * 5.2))
 _defeat_blend = lerpf(_defeat_blend, target_defeat, 1.0 - exp(-delta * 3.1))
 _refresh_gait_debug_pose()
 queue_redraw()

func _draw_segment(a: Vector2, b: Vector2, base: Color, width: float, highlight: Color = SUIT_LIGHT) -> void:
 draw_line(a, b, INK, width + 5.0, true)
 draw_line(a, b, base, width, true)
 draw_line(a.lerp(b, 0.18) + Vector2(-1.0, -1.5), a.lerp(b, 0.76) + Vector2(-1.0, -1.5), highlight, maxf(1.2, width * 0.13), true)
 draw_circle(a, width * 0.50, base)
 draw_circle(b, width * 0.50, base)
 draw_arc(a, width * 0.50, 0.0, TAU, 18, INK, 1.8)
 draw_arc(b, width * 0.50, 0.0, TAU, 18, INK, 1.8)


func _draw_boot(center: Vector2, direction: float) -> void:
 var boot := PackedVector2Array([
  center + Vector2(-14.0 * direction, -6.0),
  center + Vector2(11.0 * direction, -6.0),
  center + Vector2(25.0 * direction, 1.0),
  center + Vector2(24.0 * direction, 8.0),
  center + Vector2(-13.0 * direction, 8.0)
 ])
 draw_polygon(boot, PackedColorArray([Color(0.045, 0.052, 0.068)]))
 draw_polyline(PackedVector2Array([boot[0], boot[1], boot[2], boot[3], boot[4], boot[0]]), INK, 3.2)
 draw_line(center + Vector2(-7.0 * direction, 1.0), center + Vector2(18.0 * direction, 1.0), Color(0.31, 0.34, 0.38), 1.6)


func _draw() -> void:
 var locomotion := maxf(_walk_blend, _run_blend)
 var run_phase := _stride_phase
 var stride := sin(run_phase)
 var opposite_stride := sin(run_phase + PI)
 var bounce := absf(cos(run_phase)) * (2.5 * _walk_blend + 4.0 * _run_blend)
 var hurt_recoil := sin(minf(1.0, _action_clock * 5.0) * PI) * _hurt_blend * 5.0
 var attack_progress := clampf(_action_clock / 0.62, 0.0, 1.0)
 var attack_swing := sin(attack_progress * PI) * _attack_blend
 var roar_lift := sin(minf(1.0, _action_clock / 0.55) * PI) * _roar_blend * 3.0
 var slump := _defeat_blend * 12.0
 var f := float(facing)
 var fall_splay := clampf(_fall_blend * (0.88 + 0.08 * sin(_clock * 4.2)), 0.0, 1.0)
 var jump_drive := clampf(_jump_blend * (1.0 - _action_clock / 0.24), 0.0, 1.0)
 var landing_squat := maxf(0.0, sin(minf(1.0, _action_clock / 0.24) * PI)) * _land_blend
 var lean := -0.035 * _run_blend + 0.018 * _walk_blend + f * attack_swing * 0.045 - f * fall_splay * 0.12 - f * jump_drive * 0.085
 var root_offset := Vector2(hurt_recoil * -f - f * fall_splay * 3.0, -bounce - roar_lift + slump + fall_splay * sin(_clock * 3.0) * 2.0 + landing_squat * 5.0 + jump_drive * 5.0)
 var squash := landing_squat * 0.035 + jump_drive * 0.028
 draw_set_transform(root_offset, lean, Vector2(uniform_scale * (1.0 + squash), uniform_scale * (1.0 - squash)))

 # Ground shadow and complete leg rig.
 _draw_ellipse(Vector2(0.0, 2.0), Vector2(66.0 + bounce * 1.3, 10.0), Color(0.0, 0.0, 0.0, 0.26))
 var hip := Vector2(0.0, -68.0)
 var leg_span := 17.0 + 5.0 * _run_blend
 var front_knee := Vector2(maxf(10.0, leg_span + stride * (8.0 * _walk_blend + 15.0 * _run_blend)), -38.0 + maxf(0.0, -stride) * 5.0)
 var front_foot := Vector2(maxf(18.0, leg_span + stride * (14.0 * _walk_blend + 25.0 * _run_blend)), -7.0 + maxf(0.0, -stride) * 5.0)
 var rear_knee := Vector2(minf(-10.0, -leg_span + opposite_stride * (8.0 * _walk_blend + 15.0 * _run_blend)), -39.0 + maxf(0.0, -opposite_stride) * 5.0)
 var rear_foot := Vector2(minf(-18.0, -leg_span + opposite_stride * (14.0 * _walk_blend + 25.0 * _run_blend)), -7.0 + maxf(0.0, -opposite_stride) * 5.0)
 if fall_splay > 0.01:
  front_knee = front_knee.lerp(Vector2(29.0 * f, -27.0), fall_splay)
  front_foot = front_foot.lerp(Vector2(58.0 * f, -43.0), fall_splay)
  rear_knee = rear_knee.lerp(Vector2(-31.0 * f, -23.0), fall_splay)
  rear_foot = rear_foot.lerp(Vector2(-57.0 * f, -40.0), fall_splay)
 if jump_drive > 0.01 and fall_splay < 0.2:
  front_knee = front_knee.lerp(Vector2(17.0 * f, -33.0), jump_drive * 0.72)
  front_foot = front_foot.lerp(Vector2(25.0 * f, -6.0), jump_drive * 0.45)
  rear_knee = rear_knee.lerp(Vector2(-17.0 * f, -34.0), jump_drive * 0.72)
  rear_foot = rear_foot.lerp(Vector2(-25.0 * f, -6.0), jump_drive * 0.45)
 if (_attack_blend > 0.2 or _hurt_blend > 0.2) and fall_splay < 0.2:
  front_knee = front_knee.lerp(Vector2(24.0 * f, -33.0), _attack_blend * 0.35 + _hurt_blend * 0.35)
  front_foot = front_foot.lerp(Vector2(35.0 * f, -5.0), _attack_blend * 0.34)
 # Clamp both sides after all overlay blends so the feet never cross the body.
 if fall_splay < 0.35:
  front_knee.x = f * maxf(8.0, front_knee.x * f)
  front_foot.x = f * maxf(16.0, front_foot.x * f)
  rear_knee.x = -f * maxf(8.0, -rear_knee.x * f)
  rear_foot.x = -f * maxf(16.0, -rear_foot.x * f)
 _last_gait_pose = {
  "phase": _stride_phase,
  "speed": _locomotion_speed,
  "facing": facing,
  "front_knee_x": front_knee.x,
  "rear_knee_x": rear_knee.x,
  "front_foot_x": front_foot.x,
  "rear_foot_x": rear_foot.x
 }
 var trouser := SUIT.lerp(SUIT_SHADOW, 0.22)
 _draw_segment(hip + Vector2(-12.0 * f, 0.0), rear_knee, trouser, 22.0, SUIT_LIGHT)
 _draw_segment(rear_knee, rear_foot, trouser, 19.0, SUIT_LIGHT)
 _draw_boot(rear_foot, -f)
 _draw_segment(hip + Vector2(12.0 * f, 0.0), front_knee, SUIT, 23.0, SUIT_LIGHT)
 _draw_segment(front_knee, front_foot, SUIT, 19.0, SUIT_LIGHT)
 _draw_boot(front_foot, f)
 # Broad, connected torso and shoulder silhouette.
 var torso := PackedVector2Array([
  Vector2(-42.0, -164.0), Vector2(42.0, -164.0),
  Vector2(67.0, -145.0), Vector2(78.0, -81.0),
  Vector2(54.0, -61.0), Vector2(-54.0, -61.0),
  Vector2(-78.0, -81.0), Vector2(-67.0, -145.0)
 ])
 draw_polygon(torso, PackedColorArray([SUIT]))
 draw_polygon(PackedVector2Array([
  Vector2(43.0, -157.0), Vector2(63.0, -142.0), Vector2(73.0, -83.0),
  Vector2(52.0, -67.0), Vector2(28.0, -73.0), Vector2(34.0, -122.0)
 ]), PackedColorArray([SUIT_SHADOW]))
 draw_polyline(PackedVector2Array([torso[0], torso[1], torso[2], torso[3], torso[4], torso[5], torso[6], torso[7], torso[0]]), INK, 5.0)
 draw_line(Vector2(-57.0, -143.0), Vector2(57.0, -143.0), Color(0.68, 0.70, 0.69), 2.0)
 draw_line(Vector2(-53.0, -79.0), Vector2(53.0, -79.0), Color(0.43, 0.46, 0.48), 2.0)
 draw_line(Vector2(-52.0, -62.0), Vector2(52.0, -62.0), INK, 4.0)

 # Shirt, collar and tie sit on the same torso transform.
 draw_polygon(PackedVector2Array([
  Vector2(-18.0, -160.0), Vector2(18.0, -160.0),
  Vector2(12.0, -106.0), Vector2(0.0, -94.0), Vector2(-12.0, -106.0)
 ]), PackedColorArray([SHIRT]))
 draw_polygon(PackedVector2Array([
  Vector2(-23.0, -163.0), Vector2(-5.0, -153.0), Vector2(0.0, -140.0),
  Vector2(-12.0, -132.0), Vector2(-29.0, -153.0)
 ]), PackedColorArray([SUIT_LIGHT]))
 draw_polygon(PackedVector2Array([
  Vector2(23.0, -163.0), Vector2(5.0, -153.0), Vector2(0.0, -140.0),
  Vector2(12.0, -132.0), Vector2(29.0, -153.0)
 ]), PackedColorArray([SUIT_LIGHT]))
 draw_polygon(PackedVector2Array([
  Vector2(-7.0, -139.0), Vector2(7.0, -139.0),
  Vector2(8.0, -111.0), Vector2(0.0, -101.0), Vector2(-8.0, -111.0)
 ]), PackedColorArray([TIE]))
 draw_line(Vector2(0.0, -133.0), Vector2(0.0, -108.0), Color(0.86, 0.35, 0.37), 1.4)

 # Neck overlaps the shirt collar and the jaw: there is no floating head pivot.
 draw_polygon(PackedVector2Array([
  Vector2(-21.0, -178.0), Vector2(21.0, -178.0),
  Vector2(18.0, -151.0), Vector2(0.0, -143.0), Vector2(-18.0, -151.0)
 ]), PackedColorArray([SKIN_SHADOW]))
 draw_polygon(PackedVector2Array([
  Vector2(-15.0, -179.0), Vector2(15.0, -179.0),
  Vector2(12.0, -153.0), Vector2(0.0, -147.0), Vector2(-12.0, -153.0)
 ]), PackedColorArray([SKIN]))

 # Arms swing from the shoulder sockets; attack extension is eased by a sine curve.
 var arm_swing := stride * (7.0 * _walk_blend + 15.0 * _run_blend)
 var back_shoulder := Vector2(-59.0, -143.0)
 var back_elbow := back_shoulder + Vector2(-12.0 * f - arm_swing * f - 27.0 * f * fall_splay - 15.0 * f * jump_drive, 34.0 - 20.0 * fall_splay - 11.0 * jump_drive)
 var back_hand := back_elbow + Vector2(-5.0 * f - 22.0 * f * fall_splay - 10.0 * f * jump_drive, 29.0 - 18.0 * fall_splay - 8.0 * jump_drive)
 _draw_segment(back_shoulder, back_elbow, SUIT, 22.0, SUIT_LIGHT)
 _draw_segment(back_elbow, back_hand, SUIT, 18.0, SUIT_LIGHT)
 draw_circle(back_hand, 10.0, SKIN)
 var front_shoulder := Vector2(59.0, -143.0)
 var front_elbow := front_shoulder + Vector2((8.0 + arm_swing) * f + 27.0 * f * fall_splay, 34.0 - attack_swing * 13.0 - 20.0 * fall_splay)
 var front_hand := front_elbow + Vector2((10.0 + attack_swing * 48.0) * f + 22.0 * f * fall_splay, 25.0 - attack_swing * 10.0 - 18.0 * fall_splay)
 if fall_splay < 0.2 and (motion == "heavy_attack" or motion == "grab"):
  front_elbow = front_shoulder + Vector2(27.0 * f, -2.0 - attack_swing * 8.0)
  front_hand = front_elbow + Vector2((20.0 + attack_swing * 46.0) * f, -7.0)
 elif fall_splay < 0.2 and motion == "slam":
  front_elbow = front_shoulder + Vector2(17.0 * f, -4.0 - attack_swing * 13.0)
  front_hand = front_elbow + Vector2(8.0 * f, 34.0 + attack_swing * 20.0)
 elif fall_splay < 0.2 and motion == "punch":
  front_elbow = front_shoulder + Vector2(25.0 * f, -6.0 + attack_swing * 8.0)
  front_hand = front_elbow + Vector2((18.0 + attack_swing * 44.0) * f, -4.0 - attack_swing * 7.0)
 elif fall_splay < 0.2 and _roar_blend > 0.1:
  front_elbow = front_shoulder + Vector2(20.0 * f, -27.0 * _roar_blend)
  front_hand = front_elbow + Vector2(12.0 * f, -17.0 * _roar_blend)
 _draw_segment(front_shoulder, front_elbow, SUIT, 23.0, SUIT_LIGHT)
 _draw_segment(front_elbow, front_hand, SUIT, 19.0, SUIT_LIGHT)
 draw_circle(front_hand, 11.5, SKIN_LIGHT)
 draw_circle(front_hand + Vector2(-2.0 * f, -2.0), 6.0, SKIN)

 # Head, ears, jaw, features and brow are anchored to the neck and share the torso transform.
 var head_center := Vector2(0.0, -198.0)
 draw_polygon(PackedVector2Array([
  head_center + Vector2(-29.0, -17.0), head_center + Vector2(-19.0, -36.0),
  head_center + Vector2(0.0, -42.0), head_center + Vector2(21.0, -34.0),
  head_center + Vector2(31.0, -14.0), head_center + Vector2(26.0, 17.0),
  head_center + Vector2(17.0, 32.0), head_center + Vector2(-17.0, 32.0),
  head_center + Vector2(-28.0, 13.0)
 ]), PackedColorArray([SKIN]))
 draw_polyline(PackedVector2Array([
  head_center + Vector2(-29.0, -17.0), head_center + Vector2(-19.0, -36.0),
  head_center + Vector2(0.0, -42.0), head_center + Vector2(21.0, -34.0),
  head_center + Vector2(31.0, -14.0), head_center + Vector2(26.0, 17.0),
  head_center + Vector2(17.0, 32.0), head_center + Vector2(-17.0, 32.0),
  head_center + Vector2(-28.0, 13.0), head_center + Vector2(-29.0, -17.0)
 ]), INK, 4.3)
 _draw_ellipse(head_center + Vector2(-13.0, -30.0), Vector2(13.0, 7.0), SKIN_LIGHT)
 draw_circle(head_center + Vector2(-29.0, -2.0), 5.0, SKIN_SHADOW)
 draw_circle(head_center + Vector2(29.0, -2.0), 5.0, SKIN_SHADOW)
 draw_line(head_center + Vector2(-19.0, -8.0), head_center + Vector2(-6.0, -7.0), INK, 4.2)
 draw_line(head_center + Vector2(6.0, -7.0), head_center + Vector2(19.0, -8.0), INK, 4.2)
 var blink := fposmod(_blink_clock + 0.8, 4.4) < 0.12
 if blink:
  draw_line(head_center + Vector2(-17.0, -2.0), head_center + Vector2(-7.0, -2.0), INK, 2.5)
  draw_line(head_center + Vector2(7.0, -2.0), head_center + Vector2(17.0, -2.0), INK, 2.5)
 else:
  _draw_ellipse(head_center + Vector2(-12.0, -2.0), Vector2(3.1, 2.0), INK)
  _draw_ellipse(head_center + Vector2(12.0, -2.0), Vector2(3.1, 2.0), INK)
 draw_line(head_center + Vector2(0.0, 0.0), head_center + Vector2(-3.0, 10.0), SKIN_SHADOW, 2.2)
 draw_line(head_center + Vector2(-13.0, 18.0), head_center + Vector2(12.0, 18.0), Color(0.28, 0.12, 0.11), 3.0)
 draw_line(head_center + Vector2(-9.0, 22.0), head_center + Vector2(9.0, 22.0), SKIN_SHADOW, 1.4)
 if _roar_blend > 0.15:
  _draw_ellipse(head_center + Vector2(0.0, 17.0), Vector2(7.0, 8.0 * _roar_blend), Color(0.16, 0.025, 0.035))
 if _hit_flash > 0.0:
  draw_arc(head_center, 45.0, 0.0, TAU, 40, Color(1.0, 0.83, 0.66, _hit_flash * 1.8), 3.0)

 draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
