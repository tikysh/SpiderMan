extends Node2D
class_name FiskWitness

const PedestrianScene := preload("res://scenes/pedestrian.tscn")

var rescued := false
var health := 4
var _human: Pedestrian
var _clock := 0.0


func _ready() -> void:
	z_index = 13
	_human = PedestrianScene.instantiate() as Pedestrian
	_human.name = "LinaOrtizHuman"
	_human.position = Vector2.ZERO
	add_child(_human)
	_human.configure_named_character("lina_ortiz")
	queue_redraw()


func get_health() -> int:
	return health


func is_safe() -> bool:
	return health > 0


func take_damage(amount: int) -> void:
	health = maxi(0, health - maxi(1, amount))
	queue_redraw()


func _process(delta: float) -> void:
	_clock += delta
	queue_redraw()


func mark_rescued() -> void:
	rescued = true
	queue_redraw()


func _draw() -> void:
	if rescued:
		var pulse := 0.5 + 0.5 * sin(_clock * 3.0)
		draw_arc(Vector2(0.0, -119.0), 25.0 + pulse * 2.0, PI, TAU, 28, Color(0.42, 0.94, 0.72, 0.72), 2.6)
