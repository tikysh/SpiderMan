extends Node

func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var previous_profile := GameProgress.profile.duplicate(true)
	var previous_slot := GameProgress.active_slot
	var previous_snapshot := GameProgress.active_snapshot.duplicate(true)
	var previous_action := GameProgress.session_action

	GameProgress.profile = GameProgress._default_profile()
	GameProgress.active_slot = 0
	GameProgress.active_snapshot = {}
	GameProgress.session_action = "legacy"

	GameProgress.add_experience(120)
	if int(GameProgress.profile.get("level",0)) != 2 or int(GameProgress.profile.get("skill_points",0)) != 1:
		_fail("The first level-up must award exactly one skill point.")
		return
	if GameProgress.can_unlock_skill("acrobat_web_zip"):
		_fail("A dependent skill must remain locked before its prerequisite.")
		return
	if not GameProgress.unlock_skill("acrobat_air_combo"):
		_fail("The first acrobat skill should be purchasable.")
		return
	if not GameProgress.has_skill("acrobat_air_combo"):
		_fail("Purchased skills must be persisted in the active profile.")
		return

	GameProgress.add_experience(1050)
	if not GameProgress.can_unlock_skill("acrobat_web_zip"):
		_fail("The next acrobat skill should unlock after its prerequisite and earned points.")
		return
	if not GameProgress.unlock_skill("acrobat_web_zip"):
		_fail("The second acrobat skill should be purchasable.")
		return
	if not GameProgress.has_skill("acrobat_web_zip"):
		_fail("The second skill purchase did not update the profile.")
		return

	if not GameProgress.begin_new_game(3):
		_fail("A new save slot should be created successfully.")
		return
	GameProgress.add_experience(260)
	var snapshot := {"mission":"TEST CHECKPOINT","hero_id":"spider_man","position_x":3210.0,"position_y":580.0,"open_world":true}
	if not GameProgress.save_game(snapshot):
		_fail("Manual save should write the current snapshot.")
		return
	var info := GameProgress.get_slot_info(3)
	if not bool(info.get("exists",false)) or int(info.get("level",0)) < 2:
		_fail("Save metadata must contain level and mission information.")
		return
	if not GameProgress.load_game_slot(3):
		_fail("A valid save slot must load.")
		return
	if str(GameProgress.active_snapshot.get("mission","")) != "TEST CHECKPOINT":
		_fail("The world checkpoint must survive a save/load round trip.")
		return
	if GameProgress.get_latest_slot() != 3:
		_fail("Continue must locate the most recently saved slot.")
		return

	GameProgress.profile = previous_profile
	GameProgress.active_slot = previous_slot
	GameProgress.active_snapshot = previous_snapshot
	GameProgress.session_action = previous_action
	print("GAME PROGRESSION TEST PASSED: XP levels, skill prerequisites and purchases, three-slot save/load and Continue slot detection.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
