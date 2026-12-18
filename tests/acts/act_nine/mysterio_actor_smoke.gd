extends Node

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
	if float(probe.get("body_height", 0.0)) < 160.0 or float(probe.get("helmet_radius", 0.0)) < 20.0:
		_fail("Mysterio's character proportions or signature glass helmet are missing.")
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
	if not bool(real.call("probe_with_web")) or not bool(real.get("deactivated")):
		_fail("Webbing must deactivate real stage machinery.")
		return

	var mixed: Node2D = load("res://scenes/acts/act_nine/mysterio_illusion.tscn").instantiate() as Node2D
	add_child(mixed)
	mixed.call("configure", 2, "ПРОЕКЦИЯ И МЕХАНИКА")
	if not bool(mixed.call("probe_with_web")) or not bool(mixed.get("revealed")):
		_fail("A mixed illusion must expose the physical device without pretending the whole scene is real.")
		return

	print("MYSTERIO ACT IX ACTOR / ILLUSION TEST PASSED: cel-shaded model, animated cape, gestures, jump and combat, pure projections, real devices, mixed threats and Spider-Sense response.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
