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

 manager._begin_archive()
 await get_tree().process_frame
 if not is_instance_valid(manager._active_world):
  _fail("The Fisk security archive must instantiate as a playable world-space level.")
  return
 if get_tree().get_nodes_in_group("fisk_cameras").size() != 3:
  _fail("The archive infiltration must have three active security cameras.")
  return

 manager._take_archive_disc()
 await get_tree().process_frame
 if not is_instance_valid(manager._boss):
  _fail("Removing the original archive disc must trigger Fisk's pursuit actor.")
  return
 if not original_player.has_node("FiskEvidenceDisc"):
  _fail("The original DVD must be carried by the existing Spider-Man actor.")
  return
 if manager._boss.target_player != original_player:
  _fail("Fisk's pursuit must target the same existing Spider-Man actor.")
  return

 manager._restore_city()
 await get_tree().process_frame
 if main._act_eight_active:
  _fail("Leaving the campaign must release the city gameplay lock.")
  return
 if not main._act_seven_campaign_complete:
  _fail("Act VII must remain completed after the Fisk chapter handoff.")
  return
 print("FISK END CAMPAIGN SMOKE PASSED: auto-start after Act VII, same player instance, 25 story beats, playable security archive, original DVD pickup, Fisk pursuit and city restoration.")
 get_tree().quit(0)


func _fail(message: String) -> void:
 push_error(message)
 get_tree().quit(1)
