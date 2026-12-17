extends Node

const StyleSystemScript := preload("res://scripts/combat_style_system.gd")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var style = StyleSystemScript.new()
	if not _expect(style.register_action("ground_attack", 1, true), "A confirmed ground combo must add style score"):
		return
	if not _expect(style.get_rank() == "NICE" and style.get_score() >= 120, "A clean opening move should reach NICE"):
		return
	var first_score: int = style.get_score()
	if not _expect(not style.register_action("ground_attack", 1, false), "Unconfirmed attacks must never award style"):
		return
	style.register_action("ground_attack", 1, true)
	if not _expect(style.get_score() > first_score and style.get_score() - first_score < first_score, "Repeating the exact same move should award diminishing style"):
		return
	style.register_action("air_attack", 3, true)
	if not _expect(style.get_variety_count() == 2 and style.get_rank() in ["AWESOME", "SPECTACULAR", "LEGENDARY"], "A varied aerial finisher should rank higher than repeated ground attacks"):
		return
	style.register_action("web_swing_trick", 1, true)
	style.register_action("combat_finisher", 1, true)
	style.register_action("spider_web_counter", 1, true)
	style.register_action("environment_throw", 2, true)
	if not _expect(style.get_variety_count() == 6 and style.get_score() > first_score, "Traversal, finishers, web counters and environmental throws must all count as distinct style actions"):
		return
	style.tick(StyleSystemScript.CHAIN_WINDOW + 0.1)
	if not _expect(style.get_score() == 0 and style.get_rank().is_empty() and style.get_variety_count() == 0, "Style chains must expire cleanly without infinite carry-over"):
		return

	print("COMBAT STYLE TEST PASSED: confirmed actions, diminishing repeats, aerial finishers, traversal tricks, variety bonuses, four rank tiers and timed reset.")
	get_tree().quit(0)


func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("COMBAT STYLE TEST FAILED: " + message)
	get_tree().quit(1)
	return false
