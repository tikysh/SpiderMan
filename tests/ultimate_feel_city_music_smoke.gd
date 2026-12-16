extends Node

const MainScene := preload("res://scenes/main.tscn")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var main := MainScene.instantiate()
	add_child(main)
	await get_tree().process_frame
	main._start_with_hero("spider_man")
	await get_tree().process_frame
	main._activate_open_world()
	if not _expect(SoundFX.get_current_music_theme() == "spider_main", "Spider-Man free roam should use the hero theme"):
		return

	main._spawn_gang_encounter(0)
	if not _expect(SoundFX.get_current_music_theme() == "street_combat", "A regular gang encounter should switch into the original street-combat composition"):
		return
	_clear_enemies()
	main._finish_gang_encounter()
	if not _expect(SoundFX.get_current_music_theme() == "spider_main", "Finishing a regular gang fight should restore the active hero's free-roam theme"):
		return

	main._spawn_hero("iron_man", Vector2(980.0, 580.0), 1.0, 0)
	if not _expect(SoundFX.get_current_music_theme() == "iron_man", "Switching to Iron Man in the city should select his own theme"):
		return
	main._on_city_event_started("TEST ROBBERY", 2150.0)
	if not _expect(SoundFX.get_current_music_theme() == "street_combat", "A police-response event should use the combat arrangement"):
		return
	main._on_city_event_failed("TEST ROBBERY")
	if not _expect(SoundFX.get_current_music_theme() == "iron_man", "A failed city event should restore Iron Man's free-roam music"):
		return

	main._start_act_seven_story("opening")
	if not _expect(SoundFX.get_current_music_theme() == "kingpin", "Act VII's opening should establish the Kingpin musical identity"):
		return
	main._on_act_seven_story_finished()
	if not _expect(main._act_seven_campaign_active and SoundFX.get_current_music_theme() == "kingpin", "Act VII free-roam patrols should retain the Kingpin score"):
		return
	main._start_act_seven_security_encounter(0)
	if not _expect(SoundFX.get_current_music_theme() == "kingpin", "Fisk security encounters should keep the Kingpin score"):
		return
	_clear_enemies()
	main._finish_gang_encounter()
	if not _expect(SoundFX.get_current_music_theme() == "kingpin", "Clearing a Fisk security contract should not incorrectly fall back to generic city music"):
		return

	print("CITY MUSIC HANDOFF TEST PASSED: Spider-Man/Iron Man free roam, regular street combat, event failure return and persistent Kingpin patrol identity.")
	SoundFX.set_music_theme("none")
	get_tree().quit(0)


func _clear_enemies() -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy):
			enemy.queue_free()
	await get_tree().process_frame


func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("CITY MUSIC HANDOFF TEST FAILED: " + message)
	get_tree().quit(1)
	return false
