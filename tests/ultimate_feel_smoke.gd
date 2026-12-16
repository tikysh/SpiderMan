extends Node

const StyleSystemScript := preload("res://scripts/combat_style_system.gd")

const CORE_THEMES := [
	"spider_main",
	"heroic_city",
	"street_combat",
	"iron_man",
	"venom_hunt",
	"venom_battle",
	"echo",
	"shocker_story",
	"shocker_battle",
	"kingpin",
]


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var signatures: Dictionary = {}
	for theme_name in CORE_THEMES:
		var stream: AudioStreamWAV = SoundFX.get_music_theme_stream(theme_name)
		if not _expect(stream != null, "A distinct original music stream must exist for " + theme_name):
			return
		if not _expect(stream.data.size() > 100000 and stream.loop_mode == AudioStreamWAV.LOOP_FORWARD, "Music must be a substantial loop-safe composition: " + theme_name):
			return
		var signature: String = SoundFX.get_music_theme_signature(theme_name)
		if not _expect(not signature.is_empty() and not signatures.has(signature), "Each OST theme needs its own chord path and melodic motif: " + theme_name):
			return
		signatures[signature] = true

	if not _expect(CORE_THEMES.size() >= 10 and SoundFX.get_music_theme_names().size() >= CORE_THEMES.size(), "The soundtrack must expose the full set of independent themes"):
		return

	SoundFX.set_music_theme("spider_main")
	if not _expect(SoundFX.get_current_music_theme() == "spider_main", "The Spider-Man main theme must be selectable"):
		return
	SoundFX.boost_music(1.0, 0.35)
	if not _expect(SoundFX.is_music_intensity_active(), "Combat intensity must activate a rhythm layer without replacing the main cue"):
		return
	await get_tree().create_timer(0.48).timeout
	if not _expect(not SoundFX.is_music_intensity_active(), "The extra combat layer must naturally fall back after combat"):
		return
	SoundFX.set_music_theme("none")
	var style = StyleSystemScript.new()
	style.register_action("ground_attack", 1, true)
	style.register_action("air_attack", 3, true)
	style.register_action("web_swing_trick", 1, true)
	if not _expect(style.get_variety_count() == 3 and style.get_rank() in ["AWESOME", "SPECTACULAR", "LEGENDARY"], "A mixed ground/aerial/traversal chain should reach a high style tier"):
		return

	print("ULTIMATE FEEL TEST PASSED: ten independent loop-safe OST cues, unique chord/melody signatures, synchronized combat rhythm layer, automatic intensity return and varied style chains.")
	get_tree().quit(0)


func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("ULTIMATE FEEL TEST FAILED: " + message)
	get_tree().quit(1)
	return false
