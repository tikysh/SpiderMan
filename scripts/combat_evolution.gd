extends Node

const StaggerMeterScript := preload("res://scripts/stagger_meter.gd")
const SupportAuraScript := preload("res://scripts/support_aura.gd")
const ComicPopupScript := preload("res://scripts/comic_popup.gd")

var _tracked_targets: Dictionary = {}
var _scan_accumulator: float = 0.0


func _process(delta: float) -> void:
	_scan_accumulator += delta
	if _scan_accumulator < 0.10:
		return
	var step_delta := minf(0.25, _scan_accumulator)
	_scan_accumulator = 0.0
	var now := Time.get_ticks_msec()
	for instance_id in _tracked_targets.keys():
		var entry: Dictionary = _tracked_targets[instance_id]
		var reference: WeakRef = entry.get("target")
		var target := reference.get_ref() as Node2D if reference != null else null
		if not is_instance_valid(target) or target.is_queued_for_deletion():
			_tracked_targets.erase(instance_id)
			continue

		var meter_value := float(target.get_meta("combat_stagger", 0.0))
		var meter_max := maxf(1.0, float(target.get_meta("combat_stagger_max", 100.0)))
		var last_hit := int(target.get_meta("combat_stagger_last_hit", now))
		if now - last_hit > 850 and not bool(target.get_meta("combat_staggered", false)):
			meter_value = move_toward(meter_value, 0.0, meter_max * 0.38 * step_delta)
			target.set_meta("combat_stagger", meter_value)

		var meter := target.get_node_or_null("StaggerMeter")
		if is_instance_valid(meter):
			meter.set("progress", clampf(meter_value / meter_max, 0.0, 1.0))
			var max_hp_value: Variant = target.get("max_hp")
			meter.set("is_boss", meter_max >= 90.0 and max_hp_value != null and int(max_hp_value) >= 400)
			meter.set("active", meter_value > 0.5 or bool(target.get_meta("combat_staggered", false)))
		if bool(target.get_meta("combat_staggered", false)):
			if now >= int(target.get_meta("combat_stagger_until", 0)):
				target.set_meta("combat_staggered", false)
				if is_instance_valid(meter):
					meter.set("active", meter_value > 0.5)
		var support_until := int(target.get_meta("combat_support_until", 0))
		if support_until > 0 and now >= support_until:
			target.set_meta("combat_support_until", 0)
			var aura := target.get_node_or_null("TechSupportAura")
			if is_instance_valid(aura):
				aura.queue_free()


func register_hit(target: Node, damage: int, heavy: bool = false) -> void:
	if not is_instance_valid(target) or damage <= 0 or bool(target.get("is_dead")):
		return
	var now := Time.get_ticks_msec()
	if now < int(target.get_meta("combat_stagger_lock_until", 0)):
		return
	if bool(target.get_meta("combat_staggered", false)):
		return

	var max_hp_value := 100.0
	var hp_value: Variant = target.get("max_hp")
	if hp_value != null:
		max_hp_value = maxf(1.0, float(hp_value))
	var is_boss := max_hp_value >= 400.0
	var threshold := maxf(52.0, max_hp_value * (0.21 if is_boss else 0.78))
	var amount := float(damage) * (0.94 if heavy else 0.62)
	if heavy:
		amount += 12.0
	var meter_value := float(target.get_meta("combat_stagger", 0.0)) + amount
	target.set_meta("combat_stagger", meter_value)
	target.set_meta("combat_stagger_max", threshold)
	target.set_meta("combat_stagger_last_hit", now)
	_track_target(target)

	if meter_value < threshold:
		return

	var duration := 1.45 if is_boss else 0.92
	target.set_meta("combat_stagger", 0.0)
	target.set_meta("combat_staggered", true)
	target.set_meta("combat_stagger_until", now + int(duration * 1000.0))
	target.set_meta("combat_stagger_lock_until", now + int((duration + 1.8) * 1000.0))
	if target.has_method("enter_combat_stagger"):
		target.call("enter_combat_stagger", duration)
	elif target is CharacterBody2D:
		var body := target as CharacterBody2D
		body.velocity.x *= 0.18
		body.velocity.y = minf(body.velocity.y, 0.0)
		var state_property := _find_property(target, "_state")
		if not state_property.is_empty():
			target.set("_state", 3)
		var timer_property := _find_property(target, "_state_timer")
		if not timer_property.is_empty():
			target.set("_state_timer", duration)

	var popup := ComicPopupScript.new()
	var popup_text := "BOSS EXPOSED!" if is_boss else "STAGGER!  •  J: FINISH"
	popup.setup(target.global_position + Vector2(0.0, -158.0), popup_text, Color(1.0, 0.79, 0.22) if is_boss else Color(0.45, 0.96, 1.0), false, 0.88)
	target.get_parent().add_child(popup)
	SoundFX.play_sfx("heavy", 0.02)


func _track_target(target: Node) -> void:
	var instance_id := target.get_instance_id()
	if _tracked_targets.has(instance_id):
		return
	_tracked_targets[instance_id] = {"target": weakref(target)}
	if target.get_node_or_null("StaggerMeter") == null:
		var meter := StaggerMeterScript.new()
		meter.name = "StaggerMeter"
		meter.position = Vector2(0.0, -142.0)
		target.add_child(meter)


func modify_incoming_damage(target: Node, damage: int) -> int:
	var result := float(maxi(1, damage))
	var now := Time.get_ticks_msec()
	if bool(target.get_meta("combat_staggered", false)) and now < int(target.get_meta("combat_stagger_until", 0)):
		result *= 1.28
	if now < int(target.get_meta("combat_support_until", 0)):
		result *= 0.82
	return maxi(1, int(round(result)))


func apply_support(target: Node, duration: float = 4.0) -> void:
	if not is_instance_valid(target) or bool(target.get("is_dead")):
		return
	var until := Time.get_ticks_msec() + int(maxf(0.5, duration) * 1000.0)
	target.set_meta("combat_support_until", until)
	if target.get_node_or_null("TechSupportAura") == null:
		var aura := SupportAuraScript.new()
		aura.name = "TechSupportAura"
		aura.position = Vector2(0.0, -58.0)
		target.add_child(aura)


func is_perfect_dodge_window(player: Node2D) -> bool:
	if not is_instance_valid(player):
		return false
	for enemy in player.get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or enemy == player or bool(enemy.get("is_dead")):
			continue
		if not enemy.has_method("is_winding_up") or not enemy.is_winding_up():
			continue
		if player.global_position.distance_to(enemy.global_position) > 230.0:
			continue
		var timer := 0.28
		var state_timer_property := _find_property(enemy, "_state_timer")
		if not state_timer_property.is_empty():
			timer = float(enemy.get("_state_timer"))
		elif not _find_property(enemy, "state_timer").is_empty():
			timer = float(enemy.get("state_timer"))
		if timer >= 0.0 and timer <= 0.38:
			return true
	return false


func trigger_perfect_dodge(player: Node2D) -> void:
	if not is_instance_valid(player):
		return
	var main_scene: Node = player.get("main_scene")
	if is_instance_valid(main_scene) and main_scene.has_method("trigger_perfect_dodge_slowmo"):
		main_scene.call("trigger_perfect_dodge_slowmo")
	var popup := ComicPopupScript.new()
	popup.setup(player.global_position + Vector2(0.0, -154.0), "PERFECT DODGE!", Color(0.45, 0.96, 1.0), false, 0.72)
	player.get_parent().add_child(popup)
	SoundFX.play_sfx("thwip", 0.04)


func _find_property(target: Object, property_name: String) -> Dictionary:
	for property in target.get_property_list():
		if str(property.get("name", "")) == property_name:
			return property
	return {}
