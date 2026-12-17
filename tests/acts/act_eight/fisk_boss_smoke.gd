extends Node

const FiskVisualScript := preload("res://scripts/acts/act_eight/fisk_visual.gd")
const FiskBossScene := preload("res://scenes/acts/act_eight/fisk_boss.tscn")
const FiskArenaScene := preload("res://scenes/acts/act_eight/fisk_boss_arena.tscn")
const SpiderManScene := preload("res://scenes/spider_man.tscn")


func _ready() -> void:
 call_deferred("_run_test")


func _run_test() -> void:
 var arena := FiskArenaScene.instantiate() as Node2D
 add_child(arena)
 var player := SpiderManScene.instantiate() as CharacterBody2D
 player.global_position = Vector2(420.0, 540.0)
 add_child(player)
 var boss := FiskBossScene.instantiate() as CharacterBody2D
 boss.global_position = Vector2(920.0, 540.0)
 add_child(boss)
 boss.begin_boss_fight(player, self, arena)
 await get_tree().process_frame

 var visual := boss.get_node_or_null("FiskVisual") as FiskVisual
 if not is_instance_valid(visual):
  _fail("Fisk boss must contain the shared articulated visual component.")
  return
 if not visual.is_head_connected():
  _fail("Fisk head/neck anchor contract must remain connected.")
  return

 # Keep the boss AI from replacing the explicit animation states under test.
 # FiskVisual remains independently animated by its own _process callback.
 boss.set_physics_process(false)
 visual.set_motion("walk")
 await get_tree().create_timer(0.35).timeout
 var walking := visual.get_motion_blends()
 if float(walking.get("walk", 0.0)) < 0.55:
  _fail("Walk animation should blend in smoothly rather than switch abruptly.")
  return
 visual.set_motion("run")
 await get_tree().create_timer(0.32).timeout
 var running := visual.get_motion_blends()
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

 var original_hp: int = boss.hp
 boss.take_hit(260, Vector2(-140.0, -110.0), false)
 if boss.hp != original_hp - 260:
  _fail("Fisk must receive damage through the standard enemy take_hit contract.")
  return
 boss.take_hit(620, Vector2(-220.0, -120.0), true)
 if boss.phase < 2:
  _fail("The second boss phase must activate below its health threshold.")
  return
 boss.take_hit(850, Vector2(-260.0, -140.0), true)
 if boss.phase != 3:
  _fail("The final boss phase must activate below the last health threshold.")
  return
 if boss.hp <= 0:
  _fail("The test should reach phase three before the final defeat check.")
  return
 boss.take_hit(9999, Vector2.ZERO, true)
 if not boss.is_dead:
  _fail("Fisk must emit a terminal defeat state when health reaches zero.")
  return

 print("FISK BOSS SMOKE PASSED: shared head/neck anchor, eased walk/run/attack/fall/landing blends, standard enemy damage contract and all three boss phases.")
 get_tree().quit(0)


func _fail(message: String) -> void:
 push_error(message)
 get_tree().quit(1)
