extends Node

class DamageProbe:
	extends Node2D
	var damage_received := 0
	var hit_count := 0
	var last_knockback := Vector2.ZERO

	func take_damage(amount: int, knockback: Vector2) -> void:
		damage_received += amount
		hit_count += 1
		last_knockback = knockback


const ActorScene := preload("res://scenes/acts/act_nine/mysterio_actor.tscn")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var actor := ActorScene.instantiate() as Node2D
	add_child(actor)
	await get_tree().process_frame
	if not actor.has_method("get_animation_probe") or not actor.has_method("set_performance"):
		_fail("Mysterio must use the authored animated character scene.")
		return
	var probe: Dictionary = actor.call("get_animation_probe")
	if float(probe.get("body_height", 0.0)) < 160.0 or float(probe.get("helmet_radius", 0.0)) < 26.0:
		_fail("Mysterio's athletic proportions or signature fishbowl helmet are missing.")
		return
	var glass_tint: Color = probe.get("helmet_glass_tint", Color.BLACK)
	if glass_tint.a > 0.5 or glass_tint.b < glass_tint.r or str(probe.get("cape_palette", "")) != "MAROON" or str(probe.get("suit_palette", "")) != "EMERALD":
		_fail("Mysterio's glass must read translucent ice-blue over an emerald suit and maroon cape.")
		return
	if str(probe.get("style", "")) != "CEL_SHADED_COMIC":
		_fail("Mysterio must stay in the game's black-ink cel-shaded comic style.")
		return
	if absf(float(probe.get("world_scale", 0.0)) - 0.52) > 0.001 or float(probe.get("world_body_height", 0.0)) > 100.0:
		_fail("Mysterio must be human-sized beside Spider-Man, not almost twice his height.")
		return
	actor.call("set_performance", "walk")
	actor.call("_process", 0.55)
	probe = actor.call("get_animation_probe")
	if str(probe.get("performance", "")) != "WALK" or float(probe.get("cape_motion", 0.0)) < 0.0:
		_fail("Mysterio's walk and cape animation state must be available.")
		return
	actor.call("set_performance", "gesture")
	if str(actor.call("get_animation_probe").get("performance", "")) != "GESTURE":
		_fail("Mysterio's public-hero gesture animation must be available.")
		return
	actor.call("set_performance", "jump")
	if str(actor.call("get_animation_probe").get("performance", "")) != "JUMP":
		_fail("Mysterio's jump animation must be available.")
		return
	actor.call("set_performance", "combat")
	if str(actor.call("get_animation_probe").get("performance", "")) != "COMBAT":
		_fail("Mysterio's combat animation must be available.")
		return
	actor.call("set_performance", "run")
	actor.call("_process", 0.35)
	probe = actor.call("get_animation_probe")
	if str(probe.get("performance", "")) != "RUN" or float(probe.get("body_tilt", 0.0)) >= -0.04 or float(probe.get("body_bob", 0.0)) >= 0.0:
		_fail("Mysterio's run must lean forward and use a visible body bounce.")
		return
	actor.call("set_performance", "jump")
	actor.call("_process", 0.22)
	probe = actor.call("get_animation_probe")
	if float(probe.get("body_bob", 0.0)) > -8.0 or float(probe.get("body_tilt", 0.0)) <= 0.0:
		_fail("Mysterio's jump must lift and angle the full body, not only bend the legs.")
		return
	actor.call("set_performance", "rescue")
	actor.call("_process", 0.18)
	if str(actor.call("get_animation_probe").get("performance", "")) != "RESCUE":
		_fail("Mysterio's two-handed public rescue pose must be available.")
		return

	var fake: Node2D = load("res://scenes/acts/act_nine/mysterio_illusion.tscn").instantiate() as Node2D
	add_child(fake)
	fake.call("configure", 0, "ПРОЕКЦИЯ")
	if bool(fake.call("is_real_threat")) or float(fake.call("get_spider_sense_strength")) > 0.2:
		_fail("A pure illusion must not behave like a physical threat.")
		return
	if bool(fake.call("get_contact_hazard_probe").get("active", false)):
		_fail("A pure projection must have no physical contact area.")
		return
	if bool(fake.call("probe_with_web")):
		_fail("A pure holographic projection must disappear without taking damage.")
		return
	if not bool(fake.get("resolved")):
		_fail("A pure illusion must be cleared by the web probe.")
		return

	var real: Node2D = load("res://scenes/acts/act_nine/mysterio_illusion.tscn").instantiate() as Node2D
	add_child(real)
	real.call("configure", 1, "ДРОН")
	if not bool(real.call("is_real_threat")) or float(real.call("get_spider_sense_strength")) < 0.9:
		_fail("A real mechanical device must create a clear Spider-Sense response.")
		return
	var real_hazard: Dictionary = real.call("get_contact_hazard_probe")
	if not bool(real_hazard.get("active", false)) or int(real_hazard.get("collision_mask", 0)) != 2 or float(real_hazard.get("radius", 0.0)) < 25.0:
		_fail("A real mechanical device must create a physical contact-damage area.")
		return
	real.global_position = Vector2(100.0, 0.0)
	var real_damage_probe := DamageProbe.new()
	add_child(real_damage_probe)
	real_damage_probe.global_position = Vector2(80.0, 0.0)
	if not bool(real.call("apply_contact_damage", real_damage_probe)) or real_damage_probe.damage_received != 8 or real_damage_probe.hit_count != 1:
		_fail("A real mechanical device must apply contact damage to the player.")
		return
	if real_damage_probe.last_knockback.x >= 0.0:
		_fail("Physical contact must knock Spider-Man away from the real device.")
		return
	if not bool(real.call("probe_with_web")) or not bool(real.get("deactivated")):
		_fail("Webbing must deactivate real stage machinery.")
		return
	if bool(real.call("get_contact_hazard_probe").get("active", false)):
		_fail("Deactivated real machinery must stop damaging contact.")
		return

	var media: Node2D = load("res://scenes/acts/act_nine/mysterio_illusion.tscn").instantiate() as Node2D
	add_child(media)
	media.call("configure", 1, "НОСИТЕЛЬ ДАННЫХ", false)
	if not bool(media.call("is_real_threat")) or bool(media.call("can_damage_player")):
		_fail("A real data carrier must remain tangible without hurting Spider-Man.")
		return
	if bool(media.call("get_contact_hazard_probe").get("active", false)):
		_fail("A harmless physical data carrier must not create an invisible damage radius.")
		return
	if float(media.call("get_spider_sense_strength")) < 0.9:
		_fail("Spider-Sense must still identify harmless real equipment as physical.")
		return
	if not bool(media.call("probe_with_web")):
		_fail("Spider-Man must be able to collect/verify a real data carrier with webbing.")
		return
	var media_state: Dictionary = media.call("get_probe_state")
	if bool(media_state.get("deactivated", true)) or not bool(media_state.get("resolved", false)):
		_fail("Inspecting harmless evidence must resolve the objective without switching off the original data carrier.")
		return
	if bool(media.call("probe_with_web")):
		_fail("An already inspected data carrier must not count twice.")
		return

	var mixed: Node2D = load("res://scenes/acts/act_nine/mysterio_illusion.tscn").instantiate() as Node2D
	add_child(mixed)
	mixed.call("configure", 2, "ПРОЕКЦИЯ И МЕХАНИКА")
	if not bool(mixed.call("probe_with_web")) or not bool(mixed.get("revealed")):
		_fail("A mixed illusion must expose the physical device without pretending the whole scene is real.")
		return
	if not bool(mixed.call("get_contact_hazard_probe").get("active", false)):
		_fail("Revealing a mixed projection must leave its real physical hazard active.")
		return
	var mixed_damage_probe := DamageProbe.new()
	add_child(mixed_damage_probe)
	mixed.call("_on_contact_hazard_body_entered", mixed_damage_probe)
	if mixed_damage_probe.damage_received != 8 or mixed_damage_probe.hit_count != 1:
		_fail("A revealed mixed projection must keep its real contact hazard damaging.")
		return
	real_damage_probe.queue_free()
	mixed_damage_probe.queue_free()

	print("MYSTERIO ACT IX ACTOR / ILLUSION TEST PASSED: cel-shaded model, animated cape, gestures, jump and combat, pure projections, hazardous machinery, harmless physical evidence, mixed threats and Spider-Sense response.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
