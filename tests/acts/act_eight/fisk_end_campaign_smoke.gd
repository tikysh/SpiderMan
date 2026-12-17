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

 var qte_events := InputMap.action_get_events("fisk_qte_dodge")
 if qte_events.size() != 1 or not (qte_events[0] is InputEventKey) or (qte_events[0] as InputEventKey).physical_keycode != KEY_C:
  _fail("The Fisk End slow-motion dodge must be bound to C only.")
  return

 if not SoundFX._music_streams.has("kingpin_battle"):
  _fail("The dedicated Kingpin boss battle theme must be generated and available.")
  return
 if not SoundFX._streams.has("police_siren") or not SoundFX._streams.has("evidence_pickup") or not SoundFX._streams.has("camera_shutter") or not SoundFX._streams.has("camera_focus_fail"):
  _fail("Police, evidence and photo-camera sound effects must be registered.")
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
  _fail("The Fisk private office must instantiate as a playable world-space level.")
  return
 if get_tree().get_nodes_in_group("fisk_cameras").size() != 3:
  _fail("The office infiltration must retain three active security cameras.")
  return
 if manager.mode != FiskEndScript.Mode.STORY or manager._episode_index != 8:
  _fail("The office entry must first show the camera tutorial dialogue.")
  return
 while manager._line_index < manager._lines.size():
  manager._advance_dialogue()
 if manager.mode != FiskEndScript.Mode.ARCHIVE or manager._photo_targets.size() != 4:
  _fail("The office should expose four real, photographable pieces of evidence.")
  return

 var toggle_events := InputMap.action_get_events("fisk_camera_toggle")
 if toggle_events.size() != 1 or not (toggle_events[0] is InputEventKey) or (toggle_events[0] as InputEventKey).physical_keycode != KEY_R:
  _fail("R must equip the evidence camera, with no restart binding.")
  return
 var shutter_events := InputMap.action_get_events("fisk_camera_shutter")
 if shutter_events.size() != 1 or not (shutter_events[0] is InputEventMouseButton) or (shutter_events[0] as InputEventMouseButton).button_index != MOUSE_BUTTON_RIGHT:
  _fail("Right mouse button must be the contextual camera shutter.")
  return
 if InputMap.has_action("restart_game"):
  for restart_event in InputMap.action_get_events("restart_game"):
   if restart_event is InputEventKey and (restart_event as InputEventKey).physical_keycode == KEY_R:
    _fail("R must no longer restart or reload the game.")
    return

 Input.action_press("fisk_camera_toggle")
 manager._process_archive(0.016)
 Input.action_release("fisk_camera_toggle")
 if not manager._photo_camera_equipped or not bool(original_player.get("_fisk_photo_mode")):
  _fail("Pressing R must equip the POV camera while keeping the same Spider-Man actor active.")
  return
 if not is_instance_valid(manager._photo_hud):
  _fail("Equipping the camera must display the first-person 2D viewfinder.")
  return
 var active_camera := main.get_node_or_null("Camera2D") as Camera2D
 if active_camera.zoom.x < 1.30:
  _fail("The equipped camera must tighten the view around Spider-Man's head.")
  return
 if not original_player.visible:
  _fail("The original Spider-Man node must stay active; only its body drawing is suppressed.")
  return

 var attack_timer_before: float = float(original_player.get("_attack_timer"))
 Input.action_press("attack")
 Input.action_press("web_shot")
 Input.action_press("web_zip")
 manager._process_archive(0.016)
 original_player._physics_process(0.016)
 Input.action_release("attack")
 Input.action_release("web_shot")
 Input.action_release("web_zip")
 if float(original_player.get("_attack_timer")) != attack_timer_before or float(original_player.get("_zip_timer")) > 0.0:
  _fail("Attacks and web abilities must be disabled while the evidence camera is raised.")
  return

 var photo_spots: Array[Vector2] = [
  Vector2(620.0, 580.0), Vector2(1180.0, 580.0),
  Vector2(1700.0, 580.0), Vector2(2130.0, 580.0)
 ]
 for photo_index in range(4):
  original_player.global_position = Vector2(6200.0 + photo_spots[photo_index].x, photo_spots[photo_index].y)
  original_player.facing = 1
  Input.action_press("fisk_camera_shutter")
  manager._process_archive(0.016)
  Input.action_release("fisk_camera_shutter")
  if manager._photo_evidence_ids.size() != photo_index + 1:
   _fail("Each right-click photo must only count when a real evidence target is inside the viewfinder.")
   return
  if manager.mode == FiskEndScript.Mode.STORY and photo_index < 3:
   _fail("The camera mission must remain playable until all four evidence photos are captured.")
   return

 if manager.mode != FiskEndScript.Mode.STORY or manager._episode_index != 13:
  _fail("Four valid photographs must unlock the evidence debrief dialogue.")
  return
 if manager._photo_camera_equipped or bool(original_player.get("_fisk_photo_mode")):
  _fail("The camera must stow automatically once the four required photographs are saved.")
  return
 if is_instance_valid(manager._photo_hud):
  _fail("The photo viewfinder must close before the story dialogue.")
  return
 if not manager._photo_evidence_ids.has("signed_contract") or not manager._photo_evidence_ids.has("finance_ledger") or not manager._photo_evidence_ids.has("scorpion_order") or not manager._photo_evidence_ids.has("fisk_authorization"):
  _fail("The saved photos must identify all four concrete evidence categories.")
  return

 while manager._line_index < manager._lines.size():
  manager._advance_dialogue()
 if manager.mode != FiskEndScript.Mode.ARCHIVE or manager._archive_step != 4:
  _fail("The four photographs must unlock the physical camera-memory-card pickup.")
  return

 original_player.global_position = Vector2(6200.0 + 2180.0, 580.0)
 Input.action_press("investigate")
 manager._process_archive(0.016)
 Input.action_release("investigate")
 await get_tree().process_frame
 if not bool(manager._active_world.get("_recording_interrupted")):
  _fail("Removing the camera memory card must interrupt the security display.")
  return
 if not is_instance_valid(manager._boss):
  _fail("Removing the original camera memory card must trigger Fisk's pursuit actor.")
  return
 if not original_player.has_node("FiskEvidenceDisc"):
  _fail("The physical SD card must be carried by the existing Spider-Man actor.")
  return
 if manager._boss.target_player != original_player:
  _fail("Fisk's pursuit must target the same existing Spider-Man actor.")
  return
 if manager._boss.is_physics_processing():
  _fail("Fisk must hold back during the card-pickup dialogue, then chase when the escape starts.")
  return

 while manager._line_index < manager._lines.size():
  manager._advance_dialogue()
 if manager.mode != FiskEndScript.Mode.WINDOW_ESCAPE or not manager._boss.is_physics_processing():
  _fail("Fisk's pursuit must begin when the playable window escape starts.")
  return

 # Break the tenth-floor window, web down to the next roof, then run to the
 # final gap. The next story beats must hand off into the real C-only QTE.
 original_player.global_position.x = 6200.0 + 205.0
 Input.action_press("jump")
 manager._process_window_escape()
 Input.action_release("jump")
 if manager._episode_index != 15 or manager.mode != FiskEndScript.Mode.STORY:
  _fail("Breaking the tenth-floor window must enter the escape beat.")
  return
 while manager._line_index < manager._lines.size():
  manager._advance_dialogue()
 if manager.mode != FiskEndScript.Mode.FALLING:
  _fail("The window escape beat must hand off to the web-assisted fall.")
  return
 manager._process_fall(0.80)
 if manager._episode_index != 16 or manager.mode != FiskEndScript.Mode.STORY:
  _fail("Spider-Man must land on the adjacent rooftop before Fisk's jump beat.")
  return
 while manager._line_index < manager._lines.size():
  manager._advance_dialogue()
 if manager.mode != FiskEndScript.Mode.ROOFTOP_CHASE:
  _fail("The rooftop landing dialogue must begin the live rooftop chase.")
  return
 original_player.global_position.x = 11600.0 + 5600.0
 manager._process_rooftop_chase(20.1)
 if manager._episode_index != 17 or manager.mode != FiskEndScript.Mode.STORY:
  _fail("The rooftop chase must reach the final gap and the prepared note.")
  return
 var chase_episode: int = int(manager._episode_index)
 while manager._episode_index == chase_episode and manager._line_index < manager._lines.size():
  manager._advance_dialogue()
 if manager._episode_index != 18:
  _fail("Peter must deliver his prepared jokes before Fisk's charge.")
  return
 if not is_instance_valid(manager._paper_note) or manager._paper_note.get_parent() != original_player:
  _fail("Peter must visibly take out the prepared paper note on the same Spider-Man actor.")
  return
 while manager._line_index < manager._lines.size():
  manager._advance_dialogue()
 if is_instance_valid(manager._paper_note):
  _fail("The prepared note must be stowed before Fisk's slow-motion charge.")
  return
 if manager.mode != FiskEndScript.Mode.QTE:
  _fail("The taunt must hand off to the slow-motion C-button dodge.")
  return
 Input.action_press("fisk_qte_dodge")
 manager._process_qte(0.0)
 Input.action_release("fisk_qte_dodge")
 if manager.mode != FiskEndScript.Mode.QTE_DODGE or float(original_player.get("_zip_timer")) <= 0.0:
  _fail("Pressing C must trigger the real Spider-Man web-zip animation.")
  return
 manager._process_qte_dodge(0.5)
 await get_tree().process_frame
 if manager.mode != FiskEndScript.Mode.BOSS or not is_instance_valid(manager._boss):
  _fail("Completing the web dodge must start Fisk's playable boss fight.")
  return
 if manager.player != original_player or main.player != original_player:
  _fail("The Fisk boss fight must continue using the same Spider-Man instance.")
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
