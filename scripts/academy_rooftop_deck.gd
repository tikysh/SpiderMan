extends Node2D

var palette: Dictionary = {
	"night": 0.0,
	"warm": 0.0,
	"mid": Color(0.35, 0.66, 0.94),
}
var phase := 0.22
var _time := 0.0
var _redraw_timer := 0.0

const INK := Color(0.006, 0.013, 0.025, 1.0)


func set_environment(next_palette: Dictionary, next_phase: float) -> void:
	palette = next_palette.duplicate(true)
	phase = fposmod(next_phase, 1.0)
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	_redraw_timer -= delta
	if _redraw_timer <= 0.0:
		_redraw_timer = 1.0 / 15.0
		queue_redraw()


func _draw() -> void:
	var night := clampf(float(palette.get("night", 0.0)), 0.0, 1.0)
	var warm := clampf(float(palette.get("warm", 0.0)), 0.0, 1.0)

	# Plain poured-concrete rooftop: broad, quiet surfaces with only a few
	# believable expansion joints, hairline cracks and weather stains.
	var concrete := Color(0.34, 0.35, 0.37)
	concrete = concrete.lerp(Color(0.15, 0.17, 0.21), night * 0.62)
	concrete = concrete.lerp(Color(0.40, 0.30, 0.27), warm * 0.14)
	var concrete_dark := concrete.darkened(0.18)
	var edge := concrete.darkened(0.40)

	# Heavy roof edge and a single simple concrete walking surface.
	draw_rect(Rect2(-260.0, 560.0, 2420.0, 600.0), edge, true)
	draw_rect(Rect2(-260.0, 560.0, 2420.0, 18.0), concrete_dark, true)
	draw_rect(Rect2(-260.0, 578.0, 2420.0, 152.0), concrete, true)
	draw_line(Vector2(-260.0, 560.0), Vector2(2160.0, 560.0), INK, 4.0)
	draw_line(Vector2(-260.0, 580.0), Vector2(2160.0, 580.0), Color(0.06, 0.075, 0.09, 0.42), 2.0)

	# Sparse expansion joints: long, straight construction seams rather than
	# repeated square plates or technical-looking floor graphics.
	for seam_x in [-120.0, 620.0, 1370.0, 1980.0]:
		draw_line(
			Vector2(seam_x, 590.0),
			Vector2(seam_x + 8.0, 724.0),
			Color(0.035, 0.045, 0.06, 0.34),
			2.0
		)
		draw_line(
			Vector2(seam_x + 3.0, 592.0),
			Vector2(seam_x + 11.0, 722.0),
			Color(0.78, 0.80, 0.79, 0.09),
			1.0
		)

	# Small hairline cracks and scuffs break up the concrete without becoming
	# a repeating pattern. They remain low-contrast in every lighting phase.
	var crack_col := Color(0.055, 0.064, 0.075, 0.38 + night * 0.08)
	var crack_light := Color(0.78, 0.80, 0.79, 0.12)
	draw_polyline(PackedVector2Array([
		Vector2(270.0, 626.0), Vector2(286.0, 631.0),
		Vector2(292.0, 642.0), Vector2(307.0, 647.0)
	]), crack_col, 1.5)
	draw_line(Vector2(292.0, 642.0), Vector2(287.0, 652.0), crack_col, 1.2)
	draw_polyline(PackedVector2Array([
		Vector2(930.0, 688.0), Vector2(944.0, 681.0),
		Vector2(956.0, 685.0), Vector2(970.0, 674.0)
	]), crack_col, 1.4)
	draw_line(Vector2(944.0, 681.0), Vector2(941.0, 671.0), crack_col, 1.0)
	draw_polyline(PackedVector2Array([
		Vector2(1588.0, 612.0), Vector2(1601.0, 619.0),
		Vector2(1611.0, 616.0), Vector2(1624.0, 628.0)
	]), crack_col, 1.3)
	draw_line(Vector2(1601.0, 619.0), Vector2(1597.0, 629.0), crack_col, 1.0)
	draw_line(Vector2(270.0, 625.0), Vector2(286.0, 630.0), crack_light, 1.0)
	draw_line(Vector2(930.0, 687.0), Vector2(944.0, 680.0), crack_light, 1.0)

	# Very soft wear marks and concrete discoloration; no LEDs, grilles,
	# circuit-like rectangles, metal floor panels or glowing markings.
	for stain in range(12):
		var stain_x := 80.0 + float(stain) * 181.0
		var stain_y := 604.0 + float((stain * 37) % 93)
		var pulse := 0.018 + 0.006 * sin(_time * 0.45 + float(stain))
		draw_circle(Vector2(stain_x, stain_y), 18.0 + float(stain % 4) * 4.0, Color(0.035, 0.043, 0.052, pulse))
		draw_line(
			Vector2(stain_x - 17.0, stain_y + 12.0),
			Vector2(stain_x + 22.0, stain_y + 15.0),
			Color(0.82, 0.83, 0.81, 0.035),
			1.0
		)

	# A restrained light response ties the concrete to sunset and night.
	var reflected_warmth := Color(1.0, 0.67, 0.48, warm * 0.08)
	var reflected_cool := Color(0.39, 0.64, 0.88, night * 0.075)
	draw_rect(Rect2(-260.0, 579.0, 2420.0, 3.0), reflected_warmth, true)
	draw_rect(Rect2(-260.0, 727.0, 2420.0, 3.0), reflected_cool, true)
