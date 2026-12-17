extends Node

const GadgetLabScript := preload("res://scripts/gadget_lab.gd")
const SpiderManScene := preload("res://scenes/spider_man.tscn")
const StyleSystemScript := preload("res://scripts/combat_style_system.gd")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var previous_profile := GameProgress.profile.duplicate(true)
	var previous_slot := GameProgress.active_slot
	var previous_snapshot := GameProgress.active_snapshot.duplicate(true)
	var previous_action := GameProgress.session_action
	GameProgress.active_slot = 0
	GameProgress.profile = GameProgress._default_profile()
	GameProgress.active_snapshot = {}
	GameProgress.session_action = "legacy"
	GameProgress._ensure_profile()

	if GameProgress.get_bandit_tokens() != 0:
		_fail("A fresh profile must start without bandit tokens.")
		return
	var quick_player := SpiderManScene.instantiate() as CharacterBody2D
	add_child(quick_player)
	if not quick_player.call("_select_gadget_slot", 0) or GameProgress.get_selected_gadget() != "web_shooters":
		_fail("Quick slot one must select the free web shooters.")
		return
	if not GameProgress.is_gadget_owned("web_shooters") or GameProgress.is_gadget_owned("web_bomb"):
		_fail("Web shooters should be free and web bomb should start locked.")
		return
	if GameProgress.get_gadget_purchase_cost("web_bomb") != 5:
		_fail("The web bomb must cost exactly five tokens.")
		return
	if GameProgress.purchase_gadget("web_bomb"):
		_fail("The web bomb must not be purchasable without five tokens.")
		return

	GameProgress.add_bandit_tokens(5)
	if not GameProgress.purchase_gadget("web_bomb"):
		_fail("The web bomb must unlock with five tokens.")
		return
	if not quick_player.call("_select_gadget_slot", 0) or GameProgress.get_selected_gadget() != "web_shooters":
		_fail("Quick slot one must switch back to owned web shooters.")
		return
	if not quick_player.call("_select_gadget_slot", 1) or GameProgress.get_selected_gadget() != "web_bomb":
		_fail("Quick slot two must switch to an owned web bomb.")
		return
	if GameProgress.get_bandit_tokens() != 0 or GameProgress.get_selected_gadget() != "web_bomb":
		_fail("Purchasing a gadget must spend its price and equip it.")
		return

	for expected_cost in [1, 2, 3, 4, 5]:
		if GameProgress.get_gadget_upgrade_cost("web_bomb") != expected_cost:
			_fail("The upgrade cost must increase from one to five tokens.")
			return
		GameProgress.add_bandit_tokens(expected_cost)
		if not GameProgress.upgrade_gadget("web_bomb"):
			_fail("A fully funded gadget upgrade should succeed.")
			return
	if GameProgress.get_gadget_level("web_bomb") != 5 or GameProgress.get_gadget_upgrade_cost("web_bomb") != -1:
		_fail("Gadget upgrades must stop at level five.")
		return
	if GameProgress.get_gadget_stat("web_bomb", "damage") <= 21.0 or GameProgress.get_gadget_stat("web_bomb", "radius") <= 142.0:
		_fail("Web-bomb upgrades must improve damage and radius.")
		return

	GameProgress.add_bandit_tokens(1)
	if not GameProgress.upgrade_gadget("web_shooters"):
		_fail("The free web shooters should also be upgradeable.")
		return
	if GameProgress.get_gadget_stat("web_shooters", "damage") <= 4.0 or GameProgress.get_gadget_stat("web_shooters", "speed") <= 1100.0 or GameProgress.get_gadget_stat("web_shooters", "cooldown") >= 0.38:
		_fail("Web-shooter upgrades must improve damage and speed and reduce cooldown.")
		return

	var legacy_profile := GameProgress._default_profile()
	legacy_profile.erase("gadgets")
	legacy_profile.erase("bandit_tokens")
	legacy_profile.erase("selected_gadget")
	legacy_profile["level"] = 4
	GameProgress.profile = legacy_profile
	GameProgress._ensure_profile()
	if not GameProgress.is_gadget_owned("web_shooters") or GameProgress.get_bandit_tokens() != 0 or int(GameProgress.profile["level"]) != 4:
		_fail("Older save profiles must migrate without losing progress.")
		return

	var style = StyleSystemScript.new()
	style.register_action("launcher", 1, true)
	style.register_action("dive_slam", 1, true)
	style.register_action("gadget_web_bomb", 1, true)
	if style.get_variety_count() != 3:
		_fail("Launchers, dive slams and gadget actions must register as distinct style moves.")
		return

	GameProgress.profile = GameProgress._default_profile()
	GameProgress._ensure_profile()
	var lab := GadgetLabScript.new()
	add_child(lab)
	var atlas_texture := load("res://assets/gadgets/gadget_atlas.svg") as Texture2D
	if not is_instance_valid(atlas_texture):
		_fail("The pixel-art gadget sprite atlas must load.")
		return
	var atlas_image := atlas_texture.get_image()
	if atlas_image.is_empty():
		_fail("The gadget atlas must import into a readable image.")
		return
	for origin in [Vector2i(0, 0), Vector2i(256, 0), Vector2i(0, 256), Vector2i(256, 256)]:
		if not _atlas_quadrant_has_colour(atlas_image, origin):
			_fail("Every gadget atlas quadrant must contain coloured sprite pixels, not a black placeholder.")
			return
	var icon_texture: Variant = lab.call("_get_gadget_texture", "web_bomb")
	if not icon_texture is Texture2D:
		_fail("The Gadget Lab must create an AtlasTexture for each gadget.")
		return
	if lab.get_child_count() < 15:
		_fail("The Gadget Lab must build its tabs, item list, preview and upgrade controls.")
		return
	lab.queue_free()

	GameProgress.profile = previous_profile
	GameProgress.active_slot = previous_slot
	GameProgress.active_snapshot = previous_snapshot
	GameProgress.session_action = previous_action
	GameProgress._ensure_profile()
	print("GADGET SYSTEM TEST PASSED: save migration, five-token bomb, upgrade prices, gadget stats, style actions, sprite atlas and Gadget Lab UI.")
	get_tree().quit(0)


func _atlas_quadrant_has_colour(image: Image, origin: Vector2i) -> bool:
	for y in range(origin.y + 8, origin.y + 248, 5):
		for x in range(origin.x + 8, origin.x + 248, 5):
			var pixel := image.get_pixel(x, y)
			var brightest := maxf(pixel.r, maxf(pixel.g, pixel.b))
			var darkest := minf(pixel.r, minf(pixel.g, pixel.b))
			if pixel.a > 0.65 and brightest > 0.58 and brightest - darkest > 0.18:
				return true
	return false


func _fail(message: String) -> void:
	push_error("GADGET SYSTEM TEST FAILED: " + message)
	get_tree().quit(1)
