extends RefCounted
class_name CombatStyleSystem

const CHAIN_WINDOW := 5.2
const MAX_SCORE := 2200
const ACTION_BASE: Dictionary = {
	"ground_attack": 82,
	"air_attack": 112,
	"web_pull": 108,
	"web_hit": 126,
	"web_swing_trick": 132,
	"spider_counter": 164,
	"symbiote_tendril": 154,
	"launcher": 146,
	"dive_slam": 178,
	"gadget_web_burst": 96,
	"gadget_web_bomb": 164,
	"gadget_impact_web": 148,
	"gadget_drone_hit": 64,
	"combat_finisher": 192,
	"spider_web_counter": 176,
	"environment_throw": 148,
	"ultimate": 240,
	"jet_dash_hit": 126,
	"unibeam_hit": 240,
}

var _score := 0
var _remaining := 0.0
var _seen_actions: Dictionary = {}
var _last_action_id := ""


func register_action(action_id: String, step: int, confirmed: bool) -> bool:
	if not confirmed or not ACTION_BASE.has(action_id):
		return false
	if _remaining <= 0.0:
		reset()

	var action_key := "%s:%d" % [action_id, maxi(1, step)]
	var is_new_variant := not _seen_actions.has(action_key)
	var base_points := int(ACTION_BASE[action_id])
	var points := int(round(float(base_points) * (1.0 if is_new_variant else 0.34)))
	if is_new_variant:
		points += 72 + mini(_seen_actions.size() * 14, 70)
	if step >= 3:
		points += 46
	if action_id == _last_action_id:
		points = int(round(float(points) * 0.68))

	_score = mini(MAX_SCORE, _score + points)
	_seen_actions[action_key] = true
	_last_action_id = action_id
	_remaining = CHAIN_WINDOW
	return true


func tick(delta: float) -> bool:
	if _remaining <= 0.0:
		return false
	_remaining = maxf(0.0, _remaining - maxf(0.0, delta))
	if _remaining > 0.0:
		return false
	reset()
	return true


func reset() -> void:
	_score = 0
	_remaining = 0.0
	_seen_actions.clear()
	_last_action_id = ""


func get_score() -> int:
	return _score


func get_variety_count() -> int:
	return _seen_actions.size()


func get_remaining_time() -> float:
	return _remaining


func get_rank() -> String:
	if _score >= 1100:
		return "LEGENDARY"
	if _score >= 700:
		return "SPECTACULAR"
	if _score >= 360:
		return "AWESOME"
	if _score >= 120:
		return "NICE"
	return ""


func get_rank_color() -> Color:
	match get_rank():
		"LEGENDARY":
			return Color(1.0, 0.34, 0.20)
		"SPECTACULAR":
			return Color(1.0, 0.75, 0.20)
		"AWESOME":
			return Color(0.46, 0.88, 1.0)
		"NICE":
			return Color(0.88, 0.96, 1.0)
		_:
			return Color.WHITE
