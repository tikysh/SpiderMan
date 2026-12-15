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
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy):
			enemy.queue_free()
	await get_tree().process_frame

	main.set("_act_five_campaign_complete", true)
	main.set("_act_six_campaign_complete", false)
	main.call("_start_act_six_segment")
	await get_tree().process_frame
	var story = main.get("_street_story")
	if not is_instance_valid(story):
		_fail("Main must create the Act VI StorySequence before the live world sequence.")
		return

	# Force the chase stage through the real Main -> StorySequence signal route.
	story.call("_enter_stage", story.Stage.ACT_SIX_CHASE)
	await get_tree().physics_frame
	var player := main.get("player") as CharacterBody2D
	var venom := main.get("_act_six_world_venom") as CharacterBody2D
	var environment := main.get("_act_six_environment") as Node2D
	if player == null or venom == null or environment == null:
		_fail("The chase must instantiate Peter, Venom and the K-7 environment as world nodes.")
		return
	if not player.visible or not player.is_physics_processing() or not venom.is_physics_processing():
		_fail("Both world-space characters must be visible and physically active during the chase.")
		return
	if player.get_parent() != main or venom.get_parent() != main:
		_fail("Peter and Venom must live in Main's gameplay world, not in the StorySequence HUD.")
		return
	if story.get("_act_six_world_space_active") != true:
		_fail("StorySequence must stop drawing screen-space Peter and Venom when Main owns the real world actors.")
		return
	if bool(story.call("_should_draw_act_six_screen_simulation")):
		_fail("A live world-space sequence must not draw the full-screen simulated corridor over the actual actors.")
		return
	var chapter_label := story.get("_chapter_label") as Label
	if chapter_label == null or not chapter_label.text.begins_with("АКТ VI"):
		_fail("Act VI chase must show the correct Act VI chapter heading, not a stale Act I title.")
		return

	var start_position := player.global_position
	Input.action_press("move_right")
	for _i in range(5):
		await get_tree().physics_frame
	Input.action_release("move_right")
	if player.global_position.x <= start_position.x + 8.0:
		_fail("Peter must move through the corridor with CharacterBody2D physics and the live camera.")
		return
	if not player.is_on_floor():
		_fail("Peter must stand on the actual K-7 floor collision, not a drawn floor.")
		return

	# Run through each door first, then turn around and press Y to seal it.
	var door_positions: Array[float] = [560.0, 1160.0, 1760.0]
	if not InputMap.has_action("act_six_close_door"):
		_fail("The Act VI door-seal action must be registered in the input map.")
		return
	var y_key_mapped := false
	for event in InputMap.action_get_events("act_six_close_door"):
		if event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_Y:
			y_key_mapped = true
	if not y_key_mapped:
		_fail("The Act VI door-seal action must be bound to the physical Y key.")
		return
	for x in door_positions:
		player.global_position = Vector2(x + 76.0, 560.0)
		player.velocity = Vector2.ZERO
		player.facing = -1
		Input.action_press("act_six_close_door")
		await get_tree().physics_frame
		Input.action_release("act_six_close_door")
		await get_tree().physics_frame
	var closed: Array = environment.get("doors_closed")
	if closed.size() != 3 or not bool(closed[0]) or not bool(closed[1]) or not bool(closed[2]):
		_fail("All three blast doors must be registered as webbed shut.")
		return
	for i in range(3):
		var shape := environment.get_node("BlastDoor%d/CollisionShape2D" % (i + 1)) as CollisionShape2D
		if shape == null or shape.disabled:
			_fail("A webbed blast door must become a real solid collision barrier.")
			return

	# The corridor exit hands the same live Spider-Man and Venom into the arena.
	story.call("_enter_stage", story.Stage.ACT_SIX_BOSS_INTRO)
	await get_tree().physics_frame
	if main.get("_act_six_world_phase") != "arena":
		_fail("The completed chase must enter the resonance hall in the same world.")
		return
	story.call("_enter_stage", story.Stage.ACT_SIX_BOSS_FIGHT)
	await get_tree().physics_frame
	venom = main.get("_act_six_world_venom") as CharacterBody2D
	if venom == null or venom.get("mode") != "boss" or not venom.visible or not venom.is_physics_processing():
		_fail("Venom must become a visible, active world-space boss with its own movement and attacks.")
		return
	if not player.visible or not player.is_physics_processing():
		_fail("Peter must remain visible and physically active during the real Venom boss fight.")
		return
	if bool(story.call("_should_draw_act_six_screen_simulation")):
		_fail("The boss-fight story overlay must leave the live arena and both world actors unobscured.")
		return
	if not is_instance_valid(main.get("_act_six_boss_hud")):
		_fail("The real boss fight must have a separate health HUD.")
		return

	# Exercise the boss health phases using the same web vulnerability and hit API.
	venom.call("set_frozen", true)
	venom.call("apply_web", 3.0, false)
	venom.call("take_hit", 190, Vector2.ZERO, true)
	if int(venom.get("phase")) != 2:
		_fail("A successful webbed heavy hit must move the world boss into phase two.")
		return
	venom.call("apply_web", 3.0, false)
	venom.call("take_hit", 220, Vector2.ZERO, true)
	var controller = venom.get("_controller")
	if int(controller.get("state")) != 12:
		_fail("The phase-two health threshold must begin the full-body transformation.")
		return
	var environment_wall_breached := bool(environment.get("wall_breached"))
	if not environment_wall_breached or not bool(venom.get("_courtward_movement")):
		_fail("Venom's transformation must physically breach the courtyard partition and advance him into the yard.")
		return
	controller.update(4.4)
	await get_tree().process_frame
	if int(venom.get("phase")) != 3:
		_fail("The world boss must finish the transformation into his huge third form.")
		return

	# The cliffhanger uses physical tendril walls around Peter, not HUD artwork.
	main.call("_on_act_six_world_cliffhanger_reached")
	await get_tree().physics_frame
	if not bool(environment.get("trap_active")):
		_fail("The third-form mass must build a physical tendril cage around Peter.")
		return
	for node_name in ["TendrilTrapLeft", "TendrilTrapRight", "TendrilTrapRoof"]:
		var body := environment.get_node_or_null(node_name) as StaticBody2D
		if body == null or body.collision_layer == 0:
			_fail("The tentacle cage must use real collision bodies: " + node_name)
			return

	# Part three reuses the same physical setpiece; the tuned pulse destroys it.
	story.call("_enter_stage", story.Stage.ACT_SIX_PART_TWO_CARD)
	main.call("_on_act_six_part_two_finished")
	await get_tree().process_frame
	if story.get("_stage") != story.Stage.ACT_SIX_LIMITER:
		_fail("The part-two cliffhanger must hand the existing world arena to the finale.")
		return
	main.call("_on_act_six_final_impulse")
	await get_tree().process_frame
	if main.get("player").get("hp") != 1:
		_fail("The resonator pulse must leave Peter at exactly one health.")
		return
	if not bool(environment.get("symbiote_destroyed")) or is_instance_valid(main.get("_act_six_world_venom")):
		_fail("The tuned resonator must remove Venom and leave only inert, charred remains.")
		return

	main.call("_on_act_six_final_finished")
	await get_tree().process_frame
	main.queue_free()
	await get_tree().process_frame
	print("ACT VI WORLD-SPACE TEST PASSED: real Peter and Venom actors, corridor physics, Y-key blast doors, live three-phase boss, physical breach, physical tendril cage and final destruction.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
