extends Node

const MainScene := preload("res://scenes/main.tscn")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var main := MainScene.instantiate()
	add_child(main)
	await get_tree().process_frame
	main.call("_start_with_hero", "spider_man")
	await get_tree().physics_frame

	# Reproduce the same entry point as F9: Main hides the city player, then
	# embeds a StorySequence used to jump directly to a selected story stage.
	main.call("_open_openworld_debug_panel")
	await get_tree().process_frame
	var story = main.get("_street_story")
	if not is_instance_valid(story) or not bool(main.get("_debug_story_preview")):
		_fail("F9 must create the hosted developer StorySequence before jumping to an Act VI scene.")
		return

	story.call("_debug_jump_to_stage", story.Stage.ACT_SIX_CHASE)
	await get_tree().physics_frame
	var player := main.get("player") as CharacterBody2D
	var venom := main.get("_act_six_world_venom") as CharacterBody2D
	var environment := main.get("_act_six_environment") as Node2D
	if player == null or venom == null or environment == null:
		_fail("F9 Act VI chase must spawn Peter and Venom beside the K-7 setpiece.")
		return
	if not player.visible or not player.is_physics_processing() or not venom.visible or not venom.is_physics_processing():
		_fail("F9 Act VI chase must unhide and activate both real world-space characters.")
		return
	if player.get_parent() != main or venom.get_parent() != main:
		_fail("F9 preview actors must be children of the gameplay world, not the HUD.")
		return
	if not bool(story.get("_act_six_world_space_active")) or bool(story.call("_should_draw_act_six_screen_simulation")):
		_fail("F9 preview must switch to the real world renderer and suppress the old screen-space simulation.")
		return

	# Jump directly from the F9 list to the boss scene. Main must build the
	# physical arena even though the player did not come through the chase.
	story.call("_debug_jump_to_stage", story.Stage.ACT_SIX_BOSS_FIGHT)
	await get_tree().physics_frame
	venom = main.get("_act_six_world_venom") as CharacterBody2D
	if venom == null or venom.get("mode") != "boss" or not venom.visible or not venom.is_physics_processing():
		_fail("A direct F9 jump to the Venom boss scene must configure and activate the real boss.")
		return
	if not player.visible or not player.is_physics_processing():
		_fail("Peter must be present and controllable in the directly selected Venom boss scene.")
		return
	if not is_instance_valid(main.get("_act_six_boss_hud")):
		_fail("A directly selected Venom boss scene must create its health HUD.")
		return

	story.call("_debug_jump_to_stage", story.Stage.ACT_SIX_NIGHTMARE)
	await get_tree().physics_frame
	venom = main.get("_act_six_world_venom") as CharacterBody2D
	environment = main.get("_act_six_environment") as Node2D
	if venom == null or venom.get("mode") != "boss" or not venom.visible or int(venom.get("phase")) != 2:
		_fail("The direct nightmare-transformation scene must show the real Venom actor entering its third-form transformation.")
		return
	if not player.visible or not player.is_physics_processing():
		_fail("Peter must remain a live world actor while Venom transforms in the nightmare preview.")
		return

	story.call("_debug_jump_to_stage", story.Stage.ACT_SIX_TRAPPED)
	await get_tree().physics_frame
	if not bool(environment.get("trap_active")) or player.is_physics_processing():
		_fail("The direct Peter-surrounded scene must place him in the real physical tendril cage.")
		return
	if not bool(main.get("_debug_story_preview")):
		_fail("The Peter-surrounded scene must not auto-exit to the city.")
		return

	story.emit_signal("act_six_part_two_finished")
	await get_tree().process_frame
	if not bool(main.get("_debug_story_preview")) or story.get("_stage") != story.Stage.ACT_SIX_LIMITER:
		_fail("The Act VI nightmare cliffhanger must continue into the limiter finale, not return to the city.")
		return
	if bool(story.get("_act_six_world_space_active")):
		_fail("The part-three close-up must draw over the persistent K-7 world instead of leaving a blank overlay.")
		return

	main.call("exit_developer_preview", "act_six_f9_worldspace_test")
	await get_tree().process_frame
	if bool(main.get("_act_six_world_scene_active")) or not player.visible:
		_fail("Leaving the F9 preview must remove the K-7 world and restore the city player.")
		return

	main.queue_free()
	await get_tree().process_frame
	print("ACT VI F9 PREVIEW TEST PASSED: real Peter/Venom chase actors, direct boss-stage setup, boss HUD and clean sandbox exit.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
