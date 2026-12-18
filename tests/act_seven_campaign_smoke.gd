extends Node

const MainScene := preload("res://scenes/main.tscn")
const StoryScene := preload("res://scenes/story_sequence.tscn")

func _ready() -> void:
	call_deferred("_run_test")

func _run_test() -> void:
	var main := MainScene.instantiate()
	add_child(main)
	await get_tree().process_frame
	main._start_with_hero("spider_man")
	await get_tree().process_frame
	main._activate_open_world()
	await get_tree().process_frame
	main._act_six_campaign_complete = true
	var original_player = main.player
	main._start_act_seven_story("opening")
	await get_tree().process_frame
	if main.player != original_player:
		_fail("Act VII must use the existing Spider-Man player instance.")
		return
	if not is_instance_valid(main._street_story) or main._street_story._stage != main._street_story.Stage.ACT_SEVEN_OPENING:
		_fail("The Act VII opening must start in the real campaign scene.")
		return
	if main._street_story.DEBUG_STAGE_ORDER.size() != 153:
		_fail("The F9 story catalogue must retain 102 old entries and append six Act VII stages.")
		return

	main._on_act_seven_story_finished()
	if not main._act_seven_campaign_active or main._act_seven_stage != 1:
		_fail("The opening must hand off into open-world Fisk security encounters.")
		return

	main._start_act_seven_security_encounter(0)
	var first_bystander = main._act_seven_bystander
	if not is_instance_valid(first_bystander) or first_bystander.get_health() != 3:
		_fail("Mission two must create a vulnerable civilian in the real city fight.")
		return
	var civilian_guard = null
	for guard in get_tree().get_nodes_in_group("fisk_security"):
		if guard.protected_civilian == first_bystander:
			civilian_guard = guard
			break
	if not is_instance_valid(civilian_guard):
		_fail("One Fisk contractor must actively target the bystander, not only Spider-Man.")
		return
	civilian_guard.global_position = first_bystander.global_position + Vector2(-58.0, 0.0)
	civilian_guard._attack_cooldown = 0.0
	civilian_guard._update_approach(0.016)
	if not civilian_guard._attack_target_civilian:
		_fail("A contractor in reach must telegraph an attack against the bystander.")
		return
	civilian_guard._resolve_attack()
	if first_bystander.get_health() != 2 or not first_bystander.is_safe():
		_fail("Civilian attack must reduce bystander health without instantly killing them.")
		return
	for guard in get_tree().get_nodes_in_group("fisk_security"):
		if is_instance_valid(guard):
			guard.take_hit(9999, Vector2.ZERO, true)
	if not first_bystander.is_rescued() or main._act_seven_civilians_rescued != 1:
		_fail("Clearing the first street encounter must safely evacuate the protected civilian.")
		return

	main._start_act_seven_security_encounter(1)
	var second_bystander = main._act_seven_bystander
	if not is_instance_valid(second_bystander):
		_fail("The second Fisk street encounter must also include a civilian protection objective.")
		return
	for guard in get_tree().get_nodes_in_group("fisk_security"):
		if is_instance_valid(guard):
			guard.take_hit(9999, Vector2.ZERO, true)
	await get_tree().process_frame
	if main._act_seven_civilians_rescued != 2 or main._act_seven_civilians_lost != 0:
		_fail("Rescuing civilians in both mission-two encounters must improve city trust.")
		return
	if not main._act_seven_story_active or not is_instance_valid(main._street_story) or main._street_story._stage != main._street_story.Stage.ACT_SEVEN_INVESTIGATION:
		_fail("Clearing the two city-security encounters must advance to Fisk's investigation.")
		return
	main._on_act_seven_story_finished()
	await get_tree().process_frame
	if not main._act_seven_infiltration_active or not is_instance_valid(main._act_seven_facility):
		_fail("Mission three must create a physical Fisk archive facility.")
		return
	if get_tree().get_nodes_in_group("fisk_cameras").size() != 3 or get_tree().get_nodes_in_group("fisk_evidence").size() != 3:
		_fail("The stealth archive must contain three cameras and three evidence items.")
		return

	for marker in get_tree().get_nodes_in_group("fisk_evidence"):
		if not is_instance_valid(marker):
			continue
		main.player.global_position = marker.global_position
		Input.action_press("investigate")
		main._process_act_seven_infiltration(0.05)
		Input.action_release("investigate")
	if main._act_seven_evidence_collected != 3:
		_fail("The G interaction must collect all three pieces of Fisk evidence.")
		return
	if main._act_seven_infiltration_active or not main._scorpion_hunt_active:
		_fail("Collecting the archive must hand off to the first real Scorpion hunt.")
		return
	if main.player != original_player or not is_instance_valid(main._scorpion_boss) or not main._scorpion_boss.is_in_group("enemies"):
		_fail("The first Scorpion chase must reuse the live player and spawn a world enemy.")
		return
	main._scorpion_boss._retreat_from_hunt()
	await get_tree().process_frame
	if not main._act_seven_story_active or not is_instance_valid(main._street_story) or main._street_story._stage != main._street_story.Stage.ACT_SEVEN_COUNTERMEASURE:
		_fail("Scorpion's retreat must lead to Harry's tail countermeasure briefing.")
		return
	main._on_act_seven_story_finished()
	if not main._act_seven_campaign_active or main._act_seven_stage != 3:
		_fail("Harry's countermeasure briefing must unlock the two remaining Fisk security contracts.")
		return
	main._start_act_seven_security_encounter(1)
	for guard in get_tree().get_nodes_in_group("fisk_security"):
		if is_instance_valid(guard):
			guard.take_hit(9999, Vector2.ZERO, true)
	await get_tree().process_frame
	if main._act_seven_encounters_cleared != 1 or main._act_seven_story_active:
		_fail("The first post-briefing security encounter must clear without starting the final fight early.")
		return
	# A stale delayed Act II-V story must not be allowed to cover the boss gate.
	main._pending_city_story_part = "eddie"
	main._pending_city_story_timer = 3.0
	main._start_act_seven_security_encounter(2)
	for guard in get_tree().get_nodes_in_group("fisk_security"):
		if is_instance_valid(guard):
			guard.take_hit(9999, Vector2.ZERO, true)
	await get_tree().process_frame
	if not main._act_seven_story_active or not is_instance_valid(main._street_story) or main._street_story._stage != main._street_story.Stage.ACT_SEVEN_BOSS_GATE:
		_fail("The second post-briefing contract must launch the Scorpion boss-gate story.")
		return
	if not main._act_seven_final_boss_pending or not main._pending_city_story_part.is_empty():
		_fail("Opening the boss gate must claim the handoff and cancel stale delayed city stories.")
		return
	var boss_gate_story = main._street_story
	# Advance the real boss-gate dialogue into its final card, then use the same
	# completion method reached by Enter/J/Space in live play.
	if not boss_gate_story._dialogue_active or boss_gate_story._dialogue_lines.is_empty():
		_fail("The boss-gate story must be showing its authored dialogue before the final card.")
		return
	boss_gate_story._dialogue_index = boss_gate_story._dialogue_lines.size() - 1
	boss_gate_story._advance_dialogue()
	if boss_gate_story._stage != boss_gate_story.Stage.ACT_SEVEN_CARD:
		_fail("Finishing the boss-gate dialogue must enter the final Act VII card.")
		return
	# Recreate stale ambush flags to prove the final launch clears them.
	main._scorpion_hunt_active = true
	main._scorpion_boss_active = true
	boss_gate_story._complete_act_seven_card()
	await get_tree().process_frame
	if main.player != original_player or not is_instance_valid(main._scorpion_boss):
		_fail("Completing the real boss-gate card must preserve Player and spawn Scorpion.")
		return
	if not main._scorpion_boss_active or main._scorpion_hunt_active:
		_fail("The final hunt must clear stale ambush flags and leave only the final boss active.")
		return
	if not is_instance_valid(main._scorpion_arena_backdrop) or not main._scorpion_boss is CharacterBody2D:
		_fail("The final hunt must use the open world-space arena and a physical Scorpion boss.")
		return
	if main._act_seven_final_boss_pending or not main._act_seven_final_boss_launched:
		_fail("A successful spawn must consume the pending handoff and lock the launch as complete.")
		return
	var launched_boss = main._scorpion_boss
	# Duplicate callback/watchdog deliveries must never delete or respawn a live boss.
	main._on_act_seven_boss_requested()
	main._on_act_seven_story_finished()
	main._start_scheduled_city_story("eddie")
	if main._scorpion_boss != launched_boss or not main._scorpion_boss_active:
		_fail("Duplicate handoff callbacks must leave the same live Scorpion boss in place.")
		return
	if is_instance_valid(main._street_story):
		_fail("A queued city story must not replace the live final boss encounter.")
		return
	main._scorpion_boss.take_hit(3000, Vector2.ZERO, true)
	await get_tree().process_frame
	if not main._act_seven_story_active or not is_instance_valid(main._street_story) or main._street_story._stage != main._street_story.Stage.ACT_SEVEN_EPILOGUE:
		_fail("A non-lethal Scorpion defeat must transition to the completed campaign epilogue.")
		return
	if main._act_seven_campaign_complete:
		_fail("The campaign may only be marked complete after the epilogue is acknowledged.")
		return

	# Run a second isolated campaign handoff with the dedicated signal
	# disconnected. Main's watchdog must still launch the world boss after
	# StorySequence hides its final card.
	main.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	var recovery_main := MainScene.instantiate()
	add_child(recovery_main)
	await get_tree().process_frame
	recovery_main._start_with_hero("spider_man")
	await get_tree().process_frame
	recovery_main._activate_open_world()
	recovery_main._act_seven_campaign_active = true
	recovery_main._act_seven_stage = 4
	recovery_main._pending_city_story_part = "eddie"
	recovery_main._pending_city_story_timer = 2.0
	recovery_main._start_act_seven_story("boss_gate")
	await get_tree().process_frame
	var recovery_story = recovery_main._street_story
	if not is_instance_valid(recovery_story) or not recovery_main._act_seven_final_boss_pending:
		_fail("The recovery scenario must begin with a pending boss-gate handoff.")
		return
	var boss_callback := Callable(recovery_main, "_on_act_seven_boss_requested")
	if recovery_story.act_seven_boss_requested.is_connected(boss_callback):
		recovery_story.act_seven_boss_requested.disconnect(boss_callback)
	var visibility_callback := Callable(recovery_main, "_on_act_seven_boss_gate_visibility_changed")
	if recovery_story.visibility_changed.is_connected(visibility_callback):
		recovery_story.visibility_changed.disconnect(visibility_callback)
	recovery_story._dialogue_index = recovery_story._dialogue_lines.size() - 1
	recovery_story._advance_dialogue()
	if recovery_story._stage != recovery_story.Stage.ACT_SEVEN_CARD:
		_fail("The watchdog scenario must reach the same final story card.")
		return
	recovery_story._complete_act_seven_card()
	var watchdog_story_valid: bool = is_instance_valid(recovery_main._street_story)
	var watchdog_story_visible: bool = watchdog_story_valid and recovery_main._street_story.visible
	var watchdog_story_finished: bool = watchdog_story_valid and bool(recovery_main._street_story.get("_act_seven_finished_emitted"))
	print("ACT VII WATCHDOG BEFORE WAIT: game=%s paused=%s debug_story=%s debug_boss=%s pending=%s launched=%s campaign=%s story_active=%s story_valid=%s story_visible=%s story_finished=%s timer=%s scale=%s" % [
		recovery_main._game_started, get_tree().paused, recovery_main._debug_story_preview,
		recovery_main._debug_boss_preview, recovery_main._act_seven_final_boss_pending,
		recovery_main._act_seven_final_boss_launched, recovery_main._act_seven_campaign_active,
		recovery_main._act_seven_story_active, watchdog_story_valid, watchdog_story_visible,
		watchdog_story_finished, recovery_main._act_seven_final_boss_watchdog, Engine.time_scale
	])
	# Headless CI can advance 60 frames in less than the 0.55s watchdog
	# threshold, so allow enough frames for actual elapsed time to exceed it.
	for frame_index in range(180):
		await get_tree().process_frame
		if is_instance_valid(recovery_main._scorpion_boss):
			break
	if not recovery_main._scorpion_boss_active or not is_instance_valid(recovery_main._scorpion_boss) or not is_instance_valid(recovery_main._scorpion_arena_backdrop):
		_fail("Main's watchdog must launch the final world-space boss when the dedicated signal is lost.")
		return
	if recovery_main._act_seven_final_boss_pending or not recovery_main._act_seven_final_boss_launched:
		_fail("Watchdog recovery must finish the same pending/launch state transition.")
		return
	recovery_main._start_scheduled_city_story("eddie")
	if is_instance_valid(recovery_main._street_story):
		_fail("A delayed city chapter must not start over the watchdog-recovered boss fight.")
		return
	print("ACT VII CAMPAIGN TEST PASSED: full story handoff, stale-state recovery, duplicate callback idempotency, lost-signal watchdog recovery, delayed-story isolation, Fisk archive stealth and real Scorpion world boss.")
	get_tree().quit(0)

func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
