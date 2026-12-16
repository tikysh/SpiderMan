extends Node

const MainScene := preload("res://scenes/main.tscn")
const FiskEndScript := preload("res://scripts/acts/act_eight/fisk_end_campaign.gd")


func _ready() -> void:
 call_deferred("_run_test")


func _run_test() -> void:
 var main := MainScene.instantiate()
 add_child(main)
 await get_tree().process_frame
 main._start_with_hero("spider_man")
 await get_tree().process_frame
 main._activate_open_world()
 main._act_seven_campaign_complete = true
 GameProgress.begin_new_game(1)

 var original_player = main.player
 var manager = main._act_eight_campaign_manager
 if not is_instance_valid(manager):
  _fail("Main scene must install the Act VIII campaign manager.")
  return
 manager._check_resume_from_save()
 await get_tree().process_frame
 if not manager._active or not main._act_eight_active:
  _fail("Act VIII should begin automatically after Act VII completes.")
  return
 if main.player != original_player or manager.player != original_player:
  _fail("Fisk End must keep the original Spider-Man player instance.")
  return
 if FiskEndScript.EPISODE_TITLES.size() != 25:
  _fail("Fisk End must preserve the complete 25-part chapter structure.")
  return
 if not manager.is_headless_testable():
  _fail("Act VIII manager health check failed.")
  return

 var expected_return_position: Vector2 = manager._saved_player_position
 var snapshot: Dictionary = GameProgress.active_snapshot
 if not snapshot.has("fisk_end_return_x") or not snapshot.has("fisk_end_return_camera_x"):
  _fail("Act VIII checkpoints must persist the original city return position and camera.")
  return
 if not is_equal_approx(float(snapshot["fisk_end_return_x"]), expected_return_position.x):
  _fail("The initial Fisk End checkpoint must preserve the original city return X coordinate.")
  return

 manager._begin_archive()
 await get_tree().process_frame
 if not is_instance_valid(manager._active_world):
  _fail("The Fisk security archive must instantiate as a playable world-space level.")
  return
 if get_tree().get_nodes_in_group("fisk_cameras").size() != 3:
  _fail("The archive infiltration must have three active security cameras.")
  return

 # Play through the six archive interactions. The first clip is Fisk with
 # Scorpion; the second is the killing of Fisk's subordinate.
 for archive_step in range(6):
  var target_x := 6200.0 + 300.0
  if archive_step == 1:
   target_x = 6200.0 + 1110.0
  elif archive_step >= 2:
   target_x = 6200.0 + 2180.0
  original_player.global_position = Vector2(target_x, 580.0)
  Input.action_press("investigate")
  manager._process_archive(0.016)
  Input.action_release("investigate")
  var expected_episode := 8 + archive_step
  if manager.mode != FiskEndScript.Mode.STORY or manager._episode_index != expected_episode:
   _fail("Archive interaction %d must play story episode %d." % [archive_step + 1, expected_episode + 1])
   return
  if archive_step == 4:
   if int(manager._active_world.get("_recording_stage")) != 1:
    _fail("The first CCTV clip must show Fisk giving Scorpion orders.")
    return
  if archive_step == 5:
   if int(manager._active_world.get("_recording_stage")) != 2:
    _fail("The second CCTV clip must show Fisk killing his subordinate.")
    return
  while manager._line_index < manager._lines.size():
   manager._advance_dialogue()

 if manager._archive_step != 6 or manager.mode != FiskEndScript.Mode.ARCHIVE:
  _fail("Completing both CCTV recordings must unlock original DVD extraction.")
  return
 original_player.global_position = Vector2(6200.0 + 2180.0, 580.0)
 Input.action_press("investigate")
 manager._process_archive(0.016)
 Input.action_release("investigate")
 await get_tree().process_frame
 if not bool(manager._active_world.get("_recording_interrupted")):
  _fail("Extracting the DVD must interrupt the CCTV display and show SIGNAL LOST.")
  return
 if not is_instance_valid(manager._boss):
  _fail("Removing the original archive disc must trigger Fisk's pursuit actor.")
  return
 if not original_player.has_node("FiskEvidenceDisc"):
  _fail("The original DVD must be carried by the existing Spider-Man actor.")
  return
 if manager._boss.target_player != original_player:
  _fail("Fisk's pursuit must target the same existing Spider-Man actor.")
  return
 if manager._boss.is_physics_processing():
  _fail("Fisk must hold back during the archive dialogue, then chase when the escape starts.")
  return

 while manager._line_index < manager._lines.size():
  manager._advance_dialogue()
 if manager.mode != FiskEndScript.Mode.WINDOW_ESCAPE or not manager._boss.is_physics_processing():
  _fail("Fisk's pursuit must begin when the playable window escape starts.")
  return

 manager._restore_city()
 await get_tree().process_frame
 if main._act_eight_active:
  _fail("Leaving the campaign must release the city gameplay lock.")
  return
 if not main._act_seven_campaign_complete:
  _fail("Act VII must remain completed after the Fisk chapter handoff.")
  return
 if not original_player.global_position.is_equal_approx(expected_return_position):
  _fail("Finishing Act VIII must return Spider-Man to his original city position.")
  return
 print("FISK END CAMPAIGN SMOKE PASSED: auto-start after Act VII, same player instance, 25 story beats, persisted return point, two CCTV clips, interrupted DVD extraction, Fisk pursuit and city restoration.")
 get_tree().quit(0)


func _fail(message: String) -> void:
 push_error(message)
 get_tree().quit(1)
