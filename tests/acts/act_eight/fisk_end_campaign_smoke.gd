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
 if not original_player.has_method("try_say_combat_quip") or FiskEndScript.FISK_BOSS_QUIPS.size() != 3:
  _fail("Spider-Man must expose cooldown-aware Fisk boss banter for all three phases.")
  return

 if not is_instance_valid(manager._ui_panel):
  _fail("Fisk End dialogue must use the established in-game dialogue window.")
  return
 var panel_style := manager._ui_panel.get_theme_stylebox("panel") as StyleBoxFlat
 if panel_style == null:
  _fail("Fisk End dialogue panel must expose its comic-style theme.")
  return
 var dialogue_rule := manager._ui_panel.find_child("DialogueRedRule", true, false) as ColorRect
 if not is_instance_valid(dialogue_rule):
  _fail("Fisk End dialogue must retain the red comic-style top rule.")
  return
 var speaker_color: Color = manager._speaker_label.get_theme_color("font_color")
 if not speaker_color.is_equal_approx(Color(1.0, 0.82, 0.28)):
  _fail("Fisk End dialogue speaker names must use the established golden dialogue color.")
  return

 var qte_events := InputMap.action_get_events("fisk_qte_dodge")
 if qte_events.size() != 1 or not (qte_events[0] is InputEventKey) or (qte_events[0] as InputEventKey).physical_keycode != KEY_C:
  _fail("The Fisk End slow-motion dodge must be bound to C only.")
  return

 if not SoundFX._music_streams.has("kingpin_battle"):
  _fail("The dedicated Kingpin boss battle theme must be generated and available.")
  return
 if not SoundFX._streams.has("police_siren") or not SoundFX._streams.has("evidence_pickup"):
  _fail("Police arrival and DVD evidence pickup must have registered sound effects.")
  return

 var expected_return_position: Vector2 = manager._saved_player_position
 var snapshot: Dictionary = GameProgress.active_snapshot
 if not snapshot.has("fisk_end_return_x") or not snapshot.has("fisk_end_return_camera_x"):
  _fail("Act VIII checkpoints must persist the original city return position and camera.")
  return
 if not is_equal_approx(float(snapshot["fisk_end_return_x"]), expected_return_position.x):
  _fail("The initial Fisk End checkpoint must preserve the original city return X coordinate.")
  return

 # F10 must suspend the current Fisk chapter instead of routing it through the
 # city-reset path used by the earlier campaigns.
 var episode_before_f10: int = int(manager._episode_index)
 var line_before_f10: int = int(manager._line_index)
 var player_visible_before_f10: bool = original_player.visible
 var player_physics_before_f10: bool = original_player.is_physics_processing()
 var camera_before_f10: Vector2 = main.camera.global_position
 main._open_openworld_debug_panel()
 await get_tree().process_frame
 if main._debug_paused_kind != "act_eight" or not main._debug_story_preview:
  _fail("F10 must identify Act VIII as a live campaign and open its story picker.")
  return
 if manager.is_processing() or original_player.visible:
  _fail("F10 must pause the Fisk manager and hide the live Spider-Man actor underneath the preview.")
  return
 main.exit_developer_preview("Act VIII F10 smoke")
 if not main.camera.global_position.is_equal_approx(camera_before_f10):
  _fail("F10 must preserve the active Fisk world camera instead of snapping back to city coordinates.")
  return
 await get_tree().process_frame
 if not manager.is_processing() or not manager._active or not main._act_eight_active:
  _fail("F10 must resume Act VIII without cancelling the active campaign.")
  return
 if manager._episode_index != episode_before_f10 or manager._line_index != line_before_f10:
  _fail("F10 must restore the exact Act VIII episode and dialogue position.")
  return
 if original_player.visible != player_visible_before_f10 or original_player.is_physics_processing() != player_physics_before_f10:
  _fail("F10 must restore the Spider-Man visibility and physics state from before the overlay.")
  return
 manager._begin_archive()
 await get_tree().process_frame
 if not is_instance_valid(manager._active_world) or not manager._active_world.has_method("is_open_archive_world"):
  _fail("Fisk infiltration must use the new standalone open-world archive scene.")
  return
 var open_floor := manager._active_world.get_node_or_null("OpenArchiveFloor") as StaticBody2D
 var old_city_floor := main.get_node_or_null("FloorBody") as StaticBody2D
 if not is_instance_valid(open_floor) or open_floor.collision_layer != 1:
  _fail("The new archive must create its own walkable floor.")
  return
 if not is_instance_valid(old_city_floor) or old_city_floor.collision_layer != 0:
  _fail("The old city floor must be removed from physics while the archive is active.")
  return
 var archive_solid_count := 0
 for world_child in manager._active_world.get_children():
  if world_child is StaticBody2D:
   archive_solid_count += 1
 if archive_solid_count != 1:
  _fail("The open archive must contain exactly one solid body: its continuous floor.")
  return
 if get_tree().get_nodes_in_group("fisk_cameras").size() != 3:
  _fail("The archive infiltration must have three active security cameras.")
  return
 if original_player.collision_mask != 1 or original_player.collision_layer != 2:
  _fail("Entering the isolated archive must restore Spider-Man's world-only collision profile.")
  return
 if bool(original_player.get("menu_showcase_mode")) or bool(original_player.get("_cinematic_injured")) or bool(original_player.get("_web_swing_active")):
  _fail("Entering the isolated archive must clear inherited movement locks.")
  return

 # Trigger the same alarm reinforcements used in live play. They must enter
 # behind Spider-Man, remain non-blocking, and let him cross their spawn lane
 # with ordinary movement input (no teleports during the traversal).
 original_player.global_position = Vector2(42000.0 + 1600.0, 600.0)
 original_player.velocity = Vector2.ZERO
 manager._archive_alarm = 2.6
 manager._archive_alarm_spawned = false
 manager._process_archive(0.016)
 await get_tree().process_frame
 if manager._guards.size() != 2:
  _fail("The archive alarm must spawn both security reinforcements.")
  return
 var movement_start_x: float = original_player.global_position.x
 for guard_node in manager._guards:
  var archive_guard := guard_node as CharacterBody2D
  if not is_instance_valid(archive_guard):
   _fail("Archive reinforcements must remain valid chase actors.")
   return
  if archive_guard.global_position.x >= movement_start_x:
   _fail("Archive reinforcements must spawn behind Spider-Man, never as a roadblock ahead.")
   return
  if not archive_guard.get_collision_exceptions().has(original_player):
   _fail("Archive reinforcements must not physically block Spider-Man's route.")
   return
 Input.action_press("move_right")
 for frame in range(150):
  await get_tree().physics_frame
 Input.action_release("move_right")
 if original_player.global_position.x <= movement_start_x + 900.0:
  _fail("Spider-Man must cross the open archive records hall under real input without any invisible city or room barrier.")
  return
 manager._clear_mission_guards()
 manager._archive_alarm = 0.0
 manager._archive_alarm_spawned = false
 original_player.global_position = Vector2(42000.0 + 340.0, 600.0)
 original_player.velocity = Vector2.ZERO
 await get_tree().process_frame

 # A second F10 pass happens inside the isolated archive world, with live
 # cameras and a world-space camera limit. The world must survive unchanged.
 var archive_world = manager._active_world
 var archive_step_before_f10: int = int(manager._archive_step)
 var archive_camera_before_f10: Vector2 = main.camera.global_position
 main._open_openworld_debug_panel()
 await get_tree().process_frame
 if manager.is_processing() or original_player.visible or archive_world.visible:
  _fail("F10 must hide and suspend the active archive actors under the developer preview.")
  return
 main.exit_developer_preview("Act VIII archive-world F10 smoke")
 if not main.camera.global_position.is_equal_approx(archive_camera_before_f10):
  _fail("F10 must preserve the isolated archive camera position and limits.")
  return
 await get_tree().process_frame
 if not manager.is_processing() or manager.mode != FiskEndScript.Mode.ARCHIVE or manager._archive_step != archive_step_before_f10:
  _fail("F10 must return to the same live archive stealth step.")
  return
 if not is_instance_valid(archive_world) or not archive_world.visible or get_tree().get_nodes_in_group("fisk_cameras").size() != 3:
  _fail("F10 must restore the archive floor and its three active security cameras.")
  return

 # Play through the six archive interactions. The first clip is Fisk with
 # Scorpion; the second is the killing of Fisk's subordinate.
 for archive_step in range(6):
  var target_x := 42000.0 + 720.0
  if archive_step == 1:
   target_x = 42000.0 + 2500.0
  elif archive_step >= 2:
   target_x = 42000.0 + 4480.0
  original_player.global_position = Vector2(target_x, 600.0)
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
 original_player.global_position = Vector2(42000.0 + 4480.0, 600.0)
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

 # Break the tenth-floor window, web down to the next roof, then run to the
 # final gap. The next story beats must hand off into the real C-only QTE.
 original_player.global_position = Vector2(42000.0 + 205.0, 600.0)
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
 var fall_boss_landing_position: Vector2 = manager._boss.global_position
 while manager._line_index < manager._lines.size():
  manager._advance_dialogue()
 if manager.mode != FiskEndScript.Mode.ROOFTOP_CHASE:
  _fail("The rooftop landing dialogue must begin the live rooftop chase.")
  return
 if not manager._boss.global_position.is_equal_approx(fall_boss_landing_position):
  _fail("Fisk must continue from his actual tenth-floor landing instead of teleporting to a rooftop spawn point.")
  return

 # Fisk, not Spider-Man, must clear all seven roof gaps. Freeze the player
 # at the final roof and let Fisk's real CharacterBody2D traverse the full route.
 manager.set_process(false)
 original_player.set_process_input(false)
 original_player.set_physics_process(false)
 original_player.global_position = Vector2(11600.0 + 6380.0, 555.0)
 original_player.velocity = Vector2.ZERO
 manager._boss.global_position = Vector2(11600.0 + 150.0, 580.0)
 manager._boss.velocity = Vector2.ZERO
 manager._boss.configure_rooftop_route(manager._active_world)
 manager._boss.start_pursuit(original_player)
 var rooftop_physics_frames := 0
 var saw_rooftop_jump_pose := false
 var saw_rooftop_fall_pose := false
 var fisk_visual: FiskVisual = manager._boss.get_node("FiskVisual") as FiskVisual
 while manager._boss.get_rooftop_jump_count() < 7 and rooftop_physics_frames < 1800:
  await get_tree().physics_frame
  rooftop_physics_frames += 1
  saw_rooftop_jump_pose = saw_rooftop_jump_pose or fisk_visual.motion == "jump"
  saw_rooftop_fall_pose = saw_rooftop_fall_pose or fisk_visual.motion == "fall"
 if not saw_rooftop_jump_pose or not saw_rooftop_fall_pose:
  _fail("Each rooftop jump must show a deliberate takeoff pose followed by an airborne falling pose.")
  return
 if manager._boss.get_rooftop_jump_count() != 7 or manager._boss.get_rooftop_platform_index() != 7 or not manager._boss.is_on_floor():
  _fail("Fisk must physically jump and land across all seven gaps, reaching the final rooftop without teleport corrections.")
  return
 if original_player.global_position.x != 11600.0 + 6380.0 or absf(original_player.velocity.y) > 0.1:
  _fail("The rooftop chase must not launch Spider-Man automatically.")
  return
 manager._process_rooftop_chase(20.1)
 if manager.mode != FiskEndScript.Mode.STORY or manager._episode_index != 17:
  _fail("The chase must hand off only after Fisk has actually cleared the rooftop route.")
  return
 manager.set_process(true)
 var chase_episode: int = int(manager._episode_index)
 while manager._episode_index == chase_episode and manager._line_index < manager._lines.size():
  manager._advance_dialogue()
 if manager._episode_index != 18:
  _fail("Peter must deliver his prepared jokes before Fisk's charge.")
  return
 if not is_instance_valid(manager._paper_note) or manager._paper_note.get_parent() != original_player:
  _fail("Peter must visibly take out the prepared paper note on the same Spider-Man actor.")
  return
 var note_standoff_position: Vector2 = manager._boss.global_position
 var note_standoff_distance := absf(manager._boss.global_position.x - original_player.global_position.x)
 if manager._boss.is_physics_processing() or manager._boss.global_position.x >= original_player.global_position.x or note_standoff_distance < 235.0 or note_standoff_distance > 265.0:
  _fail("Fisk must stop 250 game pixels to Peter's left and remain still while he reads the prepared note.")
  return
 for frame in range(20):
  await get_tree().physics_frame
 if not manager._boss.global_position.is_equal_approx(note_standoff_position) or manager._boss.velocity.length() > 0.1:
  _fail("Fisk must remain completely still at his standoff position throughout Peter's note dialogue.")
  return
 var held_gait: Dictionary = manager._boss.get_node("FiskVisual").get_gait_debug_pose()
 if float(held_gait.get("speed", 1.0)) > 0.1:
  _fail("Fisk's procedural footsteps must stop while he is frozen beside Peter's note scene.")
  return
 while manager._line_index < manager._lines.size():
  manager._advance_dialogue()
 if is_instance_valid(manager._paper_note):
  _fail("The prepared note must be stowed before Fisk's slow-motion charge.")
  return
 if manager.mode != FiskEndScript.Mode.QTE:
  _fail("The taunt must hand off to the slow-motion C-button dodge.")
  return
 if not manager._boss.is_physics_processing() or not manager._boss.pursuit_mode:
  _fail("Fisk must resume his charge immediately after Peter finishes reading the note.")
  return

 # Slow-motion QTE time is frozen while F10 is open, then resumes with the
 # same remaining reaction window instead of expiring behind the picker.
 var qte_scale_before_f10: float = Engine.time_scale
 var qte_remaining_before_f10: int = manager._qte_deadline_ms - Time.get_ticks_msec()
 main._open_openworld_debug_panel()
 await get_tree().process_frame
 if Engine.time_scale != 1.0 or manager.is_processing():
  _fail("F10 must use normal time while pausing the Fisk slow-motion QTE.")
  return
 main.exit_developer_preview("Act VIII QTE F10 smoke")
 var qte_remaining_after_f10: int = manager._qte_deadline_ms - Time.get_ticks_msec()
 if not is_equal_approx(Engine.time_scale, qte_scale_before_f10) or abs(qte_remaining_after_f10 - qte_remaining_before_f10) > 160:
  _fail("F10 must restore both Fisk slow motion and the remaining C-dodge reaction window.")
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
 var boss_camera := main.get_node_or_null("Camera2D") as Camera2D
 if not is_instance_valid(boss_camera) or boss_camera.zoom.x < 0.94 or boss_camera.zoom.x > 1.02 or absf(boss_camera.global_position.x - (manager.player.global_position.x + manager._boss.global_position.x) * 0.5) > 1.0:
  _fail("The Fisk arena must open on a close, balanced world-space shot framing both fighters.")
  return
 if not is_instance_valid(manager._active_world) or not manager._active_world.has_method("get_billboard_local_rect"):
  _fail("The boss arena must expose its world-space media facade geometry.")
  return
 var billboard_rect: Rect2 = manager._active_world.call("get_billboard_local_rect")
 var billboard_host: Rect2 = manager._active_world.call("get_billboard_host_rect")
 if billboard_rect.size.x < billboard_rect.size.y * 2.5 or not billboard_host.encloses(billboard_rect):
  _fail("The Daily Bugle billboard must be a wide screen mounted on the new left skyscraper.")
  return
 if not billboard_rect.has_point(billboard_rect.get_center()):
  _fail("The JJJ media facade must remain anchored in the world-space establishing shot.")
  return
 if float(manager._active_world.call("get_background_draw_height")) < 900.0:
  _fail("The boss arena must paint the lower camera area instead of showing a grey void.")
  return
 if absf(manager._boss.global_position.x - manager.player.global_position.x) > 1000.0:
  _fail("The opening boss framing must not need an excessively distant camera.")
  return
 if not SoundFX._streams.has("thunder"):
  _fail("The boss lightning must have its own thunder audio effect.")
  return
 if SoundFX.get_current_music_theme() != "fisk_finale":
  _fail("The three-phase Fisk boss fight must use its own original finale score, not the generic Kingpin battle loop.")
  return
 if not is_equal_approx(SoundFX.get_music_phase_intensity(), 0.34):
  _fail("The Fisk theme must start with its own restrained first-phase arrangement.")
  return
 manager._on_boss_phase_changed(2)
 if SoundFX.get_music_phase_intensity() < 0.70:
  _fail("The second phase must permanently raise the Fisk score's intensity layer.")
  return
 manager._on_boss_phase_changed(3)
 if SoundFX.get_music_phase_intensity() < 0.99:
  _fail("The final phase must hold the score at maximum intensity through the end of the fight.")
  return
 if manager.player != original_player or main.player != original_player:
  _fail("The Fisk boss fight must continue using the same Spider-Man instance.")
  return

 # Defeat Kingpin and verify the cracked original DVD reaches the police.
 manager._on_boss_defeated(manager._boss)
 await get_tree().process_frame
 if manager.mode != FiskEndScript.Mode.STORY or manager._episode_index != 20:
  _fail("Defeating Fisk must begin the post-boss police-call scene.")
  return
 if not is_instance_valid(manager._disc) or not manager._disc.cracked:
  _fail("The defeated Fisk must leave a visibly cracked but recoverable original DVD.")
  return
 if not manager._police_arrived or not is_instance_valid(manager._police_car):
  _fail("The post-boss scene must bring the police to the rooftop.")
  return

 while manager._episode_index == 20 and manager._line_index < manager._lines.size():
  manager._advance_dialogue()
 if manager._episode_index != 21 or manager._dialogue_resume != "after_police_call":
  _fail("The police-call dialogue must hand off into the damaged-DVD exchange.")
  return
 while manager._episode_index == 21 and manager._line_index < manager._lines.size():
  manager._advance_dialogue()
 if manager._episode_index != 22 or manager._dialogue_resume != "after_disc_line":
  _fail("The cracked-DVD exchange must be a separate story beat.")
  return
 while manager._episode_index == 22 and manager._line_index < manager._lines.size():
  manager._advance_dialogue()
 if manager.mode != FiskEndScript.Mode.POLICE_PICKUP:
  _fail("The damaged DVD must become a real pickup objective after the police dialogue.")
  return

 original_player.global_position = manager._disc.global_position
 Input.action_press("investigate")
 manager._process_police_pickup()
 Input.action_release("investigate")
 if not manager._disc_collected or is_instance_valid(manager._disc):
  _fail("Peter must physically hand the cracked DVD to the police.")
  return
 if manager._episode_index != 23 or manager._dialogue_resume != "final_briefing":
  _fail("The police evidence handoff must unlock the final Fisk network briefing.")
  return

 while manager._episode_index == 23 and manager._line_index < manager._lines.size():
  manager._advance_dialogue()
 if manager.mode != FiskEndScript.Mode.FINAL_MISSION or not is_instance_valid(manager._witness):
  _fail("The final briefing must launch the playable mission to protect Lina.")
  return
 manager._clear_mission_guards()
 await get_tree().process_frame
 if manager._mission_guards_remaining() != 0:
  _fail("The final Fisk security wave must be clear before copying the archive.")
  return
 original_player.global_position = Vector2(25400.0 + 2210.0, 580.0)
 Input.action_press("investigate")
 manager._process_final_mission()
 Input.action_release("investigate")
 if manager.mode != FiskEndScript.Mode.STORY or manager._episode_index != 24 or not manager._witness.rescued:
  _fail("Protecting Lina and copying the last archive must unlock the final epilogue.")
  return

 var ending_dialogue := ""
 for line in manager._episode_lines(24):
  ending_dialogue += str(line.get("text", "")) + " "
 if not ending_dialogue.contains("тюрьму"):
  _fail("The epilogue must explicitly confirm that Fisk is imprisoned after the corroborating evidence is secured.")
  return
 while manager._episode_index == 24 and manager._line_index < manager._lines.size():
  manager._advance_dialogue()
 await get_tree().process_frame
 if manager._active or manager.mode != FiskEndScript.Mode.COMPLETE or not bool(GameProgress.profile.get("fisk_end_completed", false)):
  _fail("Completing the epilogue must finish Act VIII and persist the Fisk conviction.")
  return
 if main._act_eight_active or main._act_eight_world_active:
  _fail("Completing Act VIII must restore the playable New York city.")
  return
 if not main._act_seven_campaign_complete:
  _fail("Act VII must remain completed after the Fisk chapter handoff.")
  return
 if not original_player.global_position.is_equal_approx(expected_return_position):
  _fail("Finishing Act VIII must return Spider-Man to his original city position.")
  return
 if not bool(GameProgress.active_snapshot.get("fisk_end_completed", false)):
  _fail("The final save slot must record the completed Fisk campaign.")
  return
 if old_city_floor.collision_layer != 1:
  _fail("Completing the Fisk chapter must restore the original city collision layer.")
  return

 # Exercise checkpoint restoration in the same scene using the real campaign
 # start path, then cleanly hand each temporary resumed world back to the city.
 var resume_cases: Array[Dictionary] = [
  {"episode":13, "resume_mode":"archive", "archive_step":5, "x":42000.0 + 4480.0, "assert":"archive"},
  {"episode":14, "resume_mode":"after_disk", "archive_step":6, "x":42000.0 + 4480.0, "assert":"carried_disc"},
  {"episode":16, "resume_mode":"after_landing", "archive_step":6, "x":11600.0 + 470.0, "assert":"rooftop"},
  {"episode":20, "resume_mode":"after_boss", "archive_step":6, "x":20200.0 + 560.0, "assert":"police_disc"},
  {"episode":23, "resume_mode":"final_briefing", "archive_step":6, "x":25400.0 + 340.0, "assert":"final_briefing"},
  {"episode":24, "resume_mode":"ending", "archive_step":6, "x":25400.0 + 340.0, "assert":"ending"}
 ]
 for resume_case in resume_cases:
  GameProgress.profile["fisk_end_completed"] = false
  var resume_snapshot: Dictionary = GameProgress.active_snapshot.duplicate(true)
  resume_snapshot["open_world"] = true
  resume_snapshot["fisk_end_active"] = true
  resume_snapshot["fisk_end_completed"] = false
  resume_snapshot["fisk_end_episode"] = int(resume_case["episode"])
  resume_snapshot["fisk_end_resume_mode"] = str(resume_case["resume_mode"])
  resume_snapshot["fisk_end_archive_step"] = int(resume_case["archive_step"])
  resume_snapshot["position_x"] = float(resume_case["x"])
  resume_snapshot["position_y"] = 600.0
  resume_snapshot["fisk_end_return_x"] = expected_return_position.x
  resume_snapshot["fisk_end_return_y"] = expected_return_position.y
  resume_snapshot["fisk_end_return_camera_x"] = main.camera.global_position.x
  resume_snapshot["fisk_end_return_camera_y"] = main.camera.global_position.y
  resume_snapshot["fisk_end_return_zoom_x"] = main.camera.zoom.x
  resume_snapshot["fisk_end_return_zoom_y"] = main.camera.zoom.y
  resume_snapshot["fisk_end_return_limits"] = [main.camera.limit_left, main.camera.limit_top, main.camera.limit_right, main.camera.limit_bottom]
  GameProgress.active_snapshot = resume_snapshot
  manager.start_campaign(int(resume_case["episode"]))
  await get_tree().process_frame
  if not manager._active or manager.mode != FiskEndScript.Mode.STORY or manager._episode_index != int(resume_case["episode"]):
   _fail("Fisk checkpoint %s must restore its exact story episode." % str(resume_case["resume_mode"]))
   return
  match str(resume_case["assert"]):
   "archive":
    if not is_instance_valid(manager._active_world) or manager._archive_step != 5 or get_tree().get_nodes_in_group("fisk_cameras").size() != 3:
     _fail("An archive checkpoint must restore the recording station, step and security cameras.")
     return
   "carried_disc":
    if not is_instance_valid(manager._disc) or manager._disc.get_parent() != original_player or not is_instance_valid(manager._boss) or manager._boss.is_physics_processing():
     _fail("An after-disk checkpoint must restore the carried DVD and paused Fisk pursuit.")
     return
   "rooftop":
    if not is_instance_valid(manager._active_world) or not is_instance_valid(manager._boss) or not str(manager._active_world.name).contains("11600"):
     _fail("An after-landing checkpoint must restore the rooftop chase world and Fisk actor.")
     return
   "police_disc":
    if not is_instance_valid(manager._disc) or not manager._disc.cracked or not is_instance_valid(manager._police_car):
     _fail("An after-boss checkpoint must restore the cracked DVD and police arrival.")
     return
   "final_briefing":
    if not is_instance_valid(manager._active_world) or not str(manager._active_world.name).contains("25400"):
     _fail("A final briefing checkpoint must restore the last Fisk network location.")
     return
   "ending":
    if not is_instance_valid(manager._witness) or not manager._witness.rescued:
     _fail("An ending checkpoint must restore Lina as already rescued.")
     return
  manager._restore_city()
  manager._active = false
  manager.mode = FiskEndScript.Mode.IDLE
  for ui_node in [manager._ui_panel, manager._objective_label]:
   if is_instance_valid(ui_node):
    ui_node.queue_free()
  manager._ui_panel = null
  manager._objective_label = null
  manager.set_process(false)
  await get_tree().process_frame

 manager.set_process(true)

 # Every Act VIII chapter entry must open its actual world-space context from
 # the same developer-preview path used by the game's F10 picker. The real
 # player save snapshot must remain byte-for-byte equivalent across preview.
 var saved_snapshot_before_debug: Dictionary = GameProgress.active_snapshot.duplicate(true)
 for episode_index in range(FiskEndScript.EPISODE_TITLES.size()):
  if not manager.debug_jump_to_episode(episode_index):
   _fail("F10 could not launch Fisk End episode %d." % (episode_index + 1))
   return
  await get_tree().process_frame
  if not manager._active or not main._act_eight_active or manager._episode_index != episode_index:
   _fail("F10 episode %d did not remain active in the Fisk campaign manager." % (episode_index + 1))
   return
  if episode_index == 17:
   if manager.mode != FiskEndScript.Mode.ROOFTOP_CHASE:
    _fail("F10 episode 18 must launch the playable rooftop chase, not its post-chase dialogue.")
    return
   if not is_instance_valid(manager._boss) or not manager._boss.pursuit_mode:
    _fail("The F10 rooftop chase must spawn Fisk in real pursuit mode.")
    return
   if manager._boss.get_rooftop_platform_index() != 0 or manager._boss.get_rooftop_jump_count() != 0:
    _fail("The F10 rooftop chase must start Fisk on the first physical roof with its route configured.")
    return
  elif manager.mode != FiskEndScript.Mode.STORY:
   _fail("F10 episode %d must start on its story/dialogue beat." % (episode_index + 1))
   return
  var expected_origin := -1.0
  if episode_index == 5:
   expected_origin = 7200.0
   if not is_instance_valid(manager._witness) or manager._guards.size() != 3:
    _fail("The Last Cargo F10 entry must create Lina and her three security attackers.")
    return
  elif episode_index >= 7 and episode_index <= 15:
   expected_origin = FiskEndScript.ARCHIVE_ORIGIN
   if not is_instance_valid(manager._active_world) or not manager._active_world.has_method("is_open_archive_world"):
    _fail("F10 archive entries must load the real open archive world.")
    return
  elif episode_index >= 16 and episode_index <= 19:
   expected_origin = FiskEndScript.ROOFTOP_ORIGIN
  elif episode_index >= 20 and episode_index <= 22:
   expected_origin = FiskEndScript.BOSS_ORIGIN
   if not is_instance_valid(manager._disc) or not manager._disc.cracked or not is_instance_valid(manager._police_car):
    _fail("The Fisk aftermath entries must restore the real cracked DVD and police arrival.")
    return
   var expected_resume := "after_boss"
   if episode_index == 21:
    expected_resume = "after_police_call"
   elif episode_index == 22:
    expected_resume = "after_disc_line"
   if manager._dialogue_resume != expected_resume:
    _fail("Fisk aftermath episode %d must resume from its own distinct story beat." % (episode_index + 1))
    return
  elif episode_index >= 23:
   expected_origin = FiskEndScript.FINAL_ORIGIN
  if expected_origin >= 0.0:
   if not is_instance_valid(manager._active_world):
    _fail("F10 episode %d must load its dedicated world-space scene." % (episode_index + 1))
    return
   var actual_origin: float = float(manager._active_world.global_position.x)
   if not is_equal_approx(actual_origin, expected_origin):
    _fail("F10 episode %d loaded world origin %.1f instead of %.1f." % [episode_index + 1, actual_origin, expected_origin])
    return

 # Exercise the real Main -> StorySequence signal -> campaign-manager route,
 # not just the manager's direct test helper.
 main._open_openworld_debug_panel()
 await get_tree().process_frame
 var f10_story = main._street_story
 if not main._debug_story_preview or not is_instance_valid(f10_story) or f10_story._debug_stage_picker.get_item_count() != 153:
  _fail("Main F10 must expose the full 153-entry catalogue while Act VIII is active.")
  return
 var selected_episode := 12
 f10_story._debug_stage_picker.select(153 + selected_episode)
 f10_story._on_debug_jump_pressed()
 await get_tree().process_frame
 if main._debug_story_preview or not manager._active or manager._episode_index != selected_episode or not main._act_eight_active:
  _fail("Selecting an Act VIII entry in Main F10 must hand off to the real recording world at episode 13.")
  return
 if not is_instance_valid(manager._active_world) or not manager._active_world.has_method("is_open_archive_world"):
  _fail("Selecting the CCTV episode from Main F10 must load the open archive scene.")
  return
 if GameProgress.active_snapshot != saved_snapshot_before_debug:
  _fail("F10 episode previews must never overwrite the owner's saved campaign snapshot.")
  return

 # F10 must provide a clean exit from a developer-selected Act VIII
 # episode. It restores the city, does not resume an older saved episode, and
 # does not mutate the owner's saved snapshot.
 main._open_openworld_debug_panel()
 await get_tree().process_frame
 if not main._debug_story_preview or manager.is_processing():
  _fail("F10 must be reopenable while an Act VIII developer episode is active and must pause the Fisk manager.")
  return
 main.exit_developer_preview("Act VIII F10 developer-preview exit")
 await get_tree().process_frame
 if main._debug_story_preview or main._act_eight_active or manager._active:
  _fail("Leaving an Act VIII F10 developer preview must restore the live city.")
  return
 if not main.player.global_position.is_equal_approx(expected_return_position):
  _fail("Leaving an Act VIII developer preview must restore the original city player position.")
  return
 if GameProgress.active_snapshot != saved_snapshot_before_debug:
  _fail("Leaving the F10 developer preview must not rewrite the owner's saved campaign.")
  return
 GameProgress.profile["fisk_end_completed"] = true
 var completed_snapshot: Dictionary = GameProgress.active_snapshot.duplicate(true)
 completed_snapshot["fisk_end_active"] = false
 completed_snapshot["fisk_end_completed"] = true
 completed_snapshot["fisk_end_episode"] = 25
 var completed_flags: Dictionary = completed_snapshot.get("act_flags", {}).duplicate(true)
 completed_flags["_act_eight_active"] = false
 completed_flags["_act_eight_world_active"] = false
 completed_snapshot["act_flags"] = completed_flags
 GameProgress.save_game(completed_snapshot)
 if not main.player.global_position.is_equal_approx(expected_return_position) or main._act_eight_active or main._act_eight_world_active:
  _fail("Checkpoint verification must finish in the restored playable city.")
  return
 print("FISK END CAMPAIGN SMOKE PASSED: full 25-beat finale, all 25 Act VIII F10 launches and world routes, Main F10 signal handoff, save-resume checkpoints, police evidence handoff and city restoration.")
 get_tree().quit(0)


func _fail(message: String) -> void:
 push_error(message)
 get_tree().quit(1)
