extends Node

const FiskBossScene := preload("res://scenes/acts/act_eight/fisk_boss.tscn")
const FiskArenaScene := preload("res://scenes/acts/act_eight/fisk_boss_arena.tscn")
const SpiderManScene := preload("res://scenes/spider_man.tscn")


func _ready() -> void:
 call_deferred("_run_test")


func _run_test() -> void:
 var arena := FiskArenaScene.instantiate() as Node2D
 add_child(arena)

 # Use the arena's real floor collision so both CharacterBody2D actors run
 # through their normal physics callbacks rather than a manually-driven fake loop.
 if not arena.has_method("get_solid_body_count") or int(arena.call("get_solid_body_count")) != 1:
  _fail("The Fisk boss arena must have only one solid body: its continuous open floor.")
  return
 var arena_floor := arena.get_node_or_null("ArenaFloor") as StaticBody2D
 if not is_instance_valid(arena_floor):
  _fail("The open Fisk arena must contain its own ArenaFloor.")
  return
 if not arena.has_method("get_floor_collision_width") or float(arena.call("get_floor_collision_width")) < 3200.0:
  _fail("The Fisk arena floor must extend beyond the complete playable combat area.")
  return
 if not arena.has_method("get_billboard_world_position") or not arena.has_method("get_lightning_world_position"):
  _fail("The Fisk arena must expose world-space billboard and lightning anchors.")
  return
 var billboard_position: Vector2 = arena.call("get_billboard_world_position")
 var billboard_rect: Rect2 = arena.call("get_billboard_local_rect")
 var billboard_host: Rect2 = arena.call("get_billboard_host_rect")
 if not billboard_position.is_equal_approx(arena.to_global(billboard_rect.get_center())):
  _fail("The Jameson media facade must be anchored to the arena world, not the camera.")
  return
 if billboard_rect.size.x < billboard_rect.size.y * 2.5 or not billboard_host.encloses(billboard_rect):
  _fail("The wide Daily Bugle screen must be structurally mounted within its own skyscraper facade.")
  return
 if float(arena.call("get_background_draw_height")) < 900.0:
  _fail("The arena background must extend below the camera frame instead of exposing the default grey clear color.")
  return
 for child in arena.get_children():
  if child is CanvasLayer:
   _fail("The skyline, lightning and JJJ facade must not be attached to a screen-space CanvasLayer.")
   return
 if not SoundFX._streams.has("thunder") or SoundFX._streams["thunder"] == null:
  _fail("A generated thunder roll must be registered for the Fisk arena lightning strikes.")
  return
 arena.call("trigger_lightning", 1)
 arena.call("trigger_impact_flash", 0.8)
 if int(arena.call("get_solid_body_count")) != 1:
  _fail("World-space lighting effects must not add hidden collision blockers.")
  return
 if not SoundFX.get_music_theme_names().has("fisk_finale") or SoundFX.get_music_theme_stream("fisk_finale") == null:
  _fail("The original Fisk Finale score must be generated and registered.")
  return

 var player := SpiderManScene.instantiate() as CharacterBody2D
 player.global_position = Vector2(620.0, 584.0)
 add_child(player)
 await get_tree().physics_frame

 # Cross the exact x-positions where the old invisible vent blockers lived.
 Input.action_press("move_right")
 for frame in range(70):
  await get_tree().physics_frame
 Input.action_release("move_right")
 if player.global_position.x < 1030.0:
  _fail("Spider-Man must run through the old west-side invisible arena blocker.")
  return
 player.global_position = Vector2(1680.0, 584.0)
 player.velocity = Vector2.ZERO
 await get_tree().physics_frame
 Input.action_press("move_right")
 for frame in range(60):
  await get_tree().physics_frame
 Input.action_release("move_right")
 if player.global_position.x < 2050.0:
  _fail("Spider-Man must run through the old east-side invisible arena blocker.")
  return

 player.global_position = Vector2(1200.0, 584.0)
 player.velocity = Vector2.ZERO
 var boss := FiskBossScene.instantiate() as FiskBoss
 boss.global_position = Vector2(1600.0, 584.0)
 add_child(boss)
 boss.begin_boss_fight(player, self, arena)
 await get_tree().process_frame

 var attack_events: Array[String] = []
 boss.attack_committed.connect(func(attack_name: String):
  attack_events.append(attack_name)
 )
 var phase_events: Array[int] = []
 boss.phase_changed.connect(func(next_phase: int):
  phase_events.append(next_phase)
 )
 var player_attack_confirmed := [false]
 player.connect("combat_action_performed", func(action_id: String, _step: int, confirmed: bool):
  if action_id == "ground_attack":
   player_attack_confirmed[0] = confirmed
 )

 var visual = boss.get_node_or_null("FiskVisual")
 if not is_instance_valid(visual):
  _fail("Fisk boss must contain the shared articulated visual component.")
  return
 if not visual.is_head_connected():
  _fail("Fisk head/neck anchor contract must remain connected.")
  return

 # First exercise the real boss AI: approach, telegraph, Spider-Sense, player
 # input, committed punch and actual damage to the player.
 var start_boss_x: float = boss.global_position.x
 var reached_punch_telegraph: bool = await _wait_for_boss_state(
  boss, boss.State.TELEGRAPH_PUNCH, 420
 )
 if not reached_punch_telegraph:
  _fail("Fisk AI must approach the player and enter a real punch telegraph.")
  return
 if boss.global_position.x >= start_boss_x:
  _fail("Fisk must physically advance toward Spider-Man before attacking.")
  return

 await get_tree().physics_frame
 if not boss.is_winding_up() or not bool(player.get("_sense_active")):
  _fail("Fisk's live attack telegraph must activate Spider-Sense at combat range.")
  return

 Input.action_press("attack")
 await get_tree().physics_frame
 await get_tree().physics_frame
 Input.action_release("attack")
 if not player_attack_confirmed[0] or boss.hp >= boss.max_hp:
  _fail("A real Spider-Man attack input must connect with Fisk through the shared enemy combat API.")
  return

 var player_hp_before_punch: int = int(player.get("hp"))
 var punch_committed: bool = await _wait_for_attack_event(attack_events, "punch", 90)
 if not punch_committed:
  _fail("Fisk must resolve and commit the telegraphed punch through his live physics state.")
  return
 var reached_recovery: bool = await _wait_for_boss_state(boss, boss.State.RECOVERY, 90)
 if not reached_recovery:
  _fail("Fisk's punch must transition into a punishable recovery window.")
  return
 if int(player.get("hp")) >= 100 or int(player.get("hp")) >= player_hp_before_punch:
  _fail("Fisk's committed punch must damage Spider-Man rather than only changing an animation state.")
  return

 # Webbing in recovery must interrupt the boss and create a short stagger.
 boss.apply_web(1.1)
 if not boss.is_webbed() or boss.state != boss.State.STAGGER:
  _fail("A sustained web hit during recovery must stagger Fisk.")
  return

 # Cross the phase-two threshold, then wait for the AI's real charge telegraph
 # and charge attack. This verifies the phase is not just a health-bar label.
 var hp_before_standard_hit: int = boss.hp
 var expected_standard_damage := int(round(260.0 * (1.12 if boss.is_webbed() else 1.0)))
 boss.take_hit(260, Vector2(-140.0, -110.0), false)
 if boss.hp != hp_before_standard_hit - expected_standard_damage:
  _fail("Fisk must receive standard damage, including the intended webbed damage bonus.")
  return
 boss.take_hit(620, Vector2(-220.0, -140.0), true)
 if boss.phase != 2 or phase_events != [2]:
  _fail("The second boss phase must activate below its health threshold.")
  return

 var reached_charge_telegraph: bool = await _wait_for_boss_state(
  boss, boss.State.TELEGRAPH_CHARGE, 500
 )
 if not reached_charge_telegraph:
  _fail("Phase two must use its distinct, telegraphed charge attack in live AI.")
  return
 if not boss.is_winding_up():
  _fail("The phase-two charge must advertise its danger to Spider-Sense.")
  return
 var player_hp_before_charge: int = int(player.get("hp"))
 var charge_committed: bool = await _wait_for_attack_event(attack_events, "charge", 90)
 if not charge_committed:
  _fail("The phase-two charge must transition from telegraph into its committed attack.")
  return
 var charge_finished: bool = await _wait_for_boss_state(boss, boss.State.RECOVERY, 120)
 if not charge_finished:
  _fail("The phase-two charge must finish and expose a recovery window.")
  return
 if int(player.get("hp")) >= player_hp_before_charge:
  _fail("The phase-two charge must resolve actual player damage when Spider-Man remains in its lane.")
  return

 # Keep the boss AI from replacing explicit animation states under test.
 # FiskVisual continues blending independently while the physics AI is paused.
 boss.set_physics_process(false)
 visual.set_motion("walk")
 await get_tree().create_timer(0.35).timeout
 var walking: Dictionary = visual.get_motion_blends()
 if float(walking.get("walk", 0.0)) < 0.55:
  _fail("Walk animation should blend in smoothly rather than switch abruptly.")
  return
 visual.set_motion("run")
 await get_tree().create_timer(0.32).timeout
 var running: Dictionary = visual.get_motion_blends()
 if float(running.get("run", 0.0)) < 0.55:
  _fail("Run animation should blend in smoothly.")
  return
 visual.set_motion("attack")
 await get_tree().create_timer(0.28).timeout
 if float(visual.get_motion_blends().get("attack", 0.0)) < 0.5:
  _fail("Attack animation blend should become active.")
  return
 visual.set_motion("fall")
 await get_tree().create_timer(0.20).timeout
 if float(visual.get_motion_blends().get("fall", 0.0)) < 0.55:
  _fail("Fisk must transition smoothly into a full-body falling pose.")
  return
 visual.set_motion("land")
 await get_tree().create_timer(0.14).timeout
 if float(visual.get_motion_blends().get("land", 0.0)) < 0.55:
  _fail("Fisk must have a visible landing recovery pose.")
  return
 visual.set_locomotion_speed(900.0)
 visual.set_motion("run")
 for gait_direction in [1, -1]:
  visual.set_facing(gait_direction)
  await get_tree().create_timer(0.28).timeout
  var gait_pose: Dictionary = visual.get_gait_debug_pose()
  var gait_forward_separation := float(gait_pose.get("facing", 1.0)) * (float(gait_pose.get("front_foot_x", -100.0)) - float(gait_pose.get("rear_foot_x", 100.0)))
  if gait_forward_separation < 32.0:
   _fail("Fisk's leading and trailing feet must remain separated along his facing direction during both left- and right-facing run cycles.")
   return

 # Preserve explicit coverage of phase three and the terminal defeat signal.
 boss.take_hit(850, Vector2(-260.0, -140.0), true)
 if boss.phase != 3 or phase_events != [2, 3]:
  _fail("The final boss phase must activate below the last health threshold.")
  return
 if boss.hp <= 0:
  _fail("The test should reach phase three before the final defeat check.")
  return

 var defeated_count := [0]
 boss.defeated.connect(func(_node: CharacterBody2D):
  defeated_count[0] += 1
 )
 boss.take_hit(9999, Vector2.ZERO, true)
 if not boss.is_dead or defeated_count[0] != 1:
  _fail("Fisk must emit one terminal defeat signal when health reaches zero.")
  return

 print("FISK BOSS SMOKE PASSED: live approach, Spider-Sense telegraph, player attack input, committed punch damage, web stagger, phase-two charge AI, articulated animation blends and all three boss phases.")
 get_tree().quit(0)


func _wait_for_boss_state(boss: FiskBoss, expected_state: int, max_frames: int) -> bool:
 for _frame in range(max_frames):
  if boss.state == expected_state:
   return true
  await get_tree().physics_frame
 return boss.state == expected_state


func _wait_for_attack_event(events: Array[String], expected_attack: String, max_frames: int) -> bool:
 for _frame in range(max_frames):
  if events.has(expected_attack):
   return true
  await get_tree().physics_frame
 return events.has(expected_attack)


func _fail(message: String) -> void:
 push_error(message)
 get_tree().quit(1)
