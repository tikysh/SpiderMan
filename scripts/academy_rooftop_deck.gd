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
	var surface := Color(0.18, 0.23, 0.29).lerp(Color(0.075, 0.11, 0.17), night * 0.78)
	surface = surface.lerp(Color(0.35, 0.22, 0.20), warm * 0.18)
	var edge := surface.darkened(0.34)
	var panel := surface.lightened(0.10)
	var metal := Color(0.39, 0.50, 0.59).lerp(Color(0.22, 0.32, 0.46), night * 0.62)
	var amber := Color(1.0, 0.66, 0.22, 0.38 + night * 0.46 + warm * 0.12)

	# Deep concrete fascia and the heavy inked roof lip.
	draw_rect(Rect2(-260.0, 560.0, 2420.0, 600.0), edge, true)
	draw_rect(Rect2(-260.0, 560.0, 2420.0, 13.0), metal.lightened(0.10), true)
	draw_rect(Rect2(-260.0, 571.0, 2420.0, 9.0), INK, true)
	draw_line(Vector2(-260.0, 560.0), Vector2(2160.0, 560.0), Color(0.015, 0.025, 0.04), 5.0)
	draw_line(Vector2(-260.0, 574.0), Vector2(2160.0, 574.0), Color(0.52, 0.64, 0.72, 0.46), 2.0)

	# The roof surface is built from concrete bays, expansion joints and service panels.
	draw_rect(Rect2(-260.0, 580.0, 2420.0, 150.0), surface, true)
	for x in range(-240, 2180, 160):
		var bay_x := float(x)
		draw_line(Vector2(bay_x, 582.0), Vector2(bay_x + 22.0, 730.0), Color(0.015, 0.027, 0.044, 0.44), 2.0)
		draw_line(Vector2(bay_x + 5.0, 590.0), Vector2(bay_x + 25.0, 714.0), Color(0.55, 0.65, 0.72, 0.07), 1.0)
		draw_rect(Rect2(bay_x + 42.0, 604.0, 92.0, 92.0), panel.darkened(0.08), false, 1.5)
		draw_line(Vector2(bay_x + 52.0, 615.0), Vector2(bay_x + 124.0, 615.0), metal.darkened(0.25), 1.2)
		draw_circle(Vector2(bay_x + 51.0, 684.0), 2.4, metal)
		draw_circle(Vector2(bay_x + 125.0, 684.0), 2.4, metal)

	# Long drainage channels, cable trays and recessed access plates.
	for seam in range(-180, 2140, 240):
		var sx := float(seam)
		draw_rect(Rect2(sx, 704.0, 166.0, 7.0), Color(0.025, 0.042, 0.062), true)
		draw_line(Vector2(sx + 9.0, 707.0), Vector2(sx + 156.0, 707.0), metal.darkened(0.3), 1.0)
	for plate_x in [520.0, 840.0, 1160.0, 1480.0]:
		draw_rect(Rect2(plate_x, 588.0, 118.0, 14.0), Color(0.035, 0.055, 0.08), true)
		draw_rect(Rect2(plate_x, 588.0, 118.0, 14.0), INK, false, 2.0)
		for bolt in range(5):
			draw_circle(Vector2(plate_x + 12.0 + float(bolt) * 23.0, 595.0), 2.0, metal)

	# Yellow-black maintenance markings at the two safe practice edges.
	for hazard_x in [210.0, 1430.0]:
		draw_rect(Rect2(hazard_x, 552.0, 210.0, 8.0), Color(0.88, 0.55, 0.17), true)
		for stripe in range(8):
			var stripe_x: float = float(hazard_x) + float(stripe) * 27.0
			draw_line(Vector2(stripe_x, 552.0), Vector2(stripe_x + 15.0, 560.0), INK, 4.0)
		draw_rect(Rect2(hazard_x, 548.0, 210.0, 3.0), Color(1.0, 0.78, 0.38, 0.66), true)

	# Low edge parapet bolts and a continuous comic-book ink shadow.
	for x in range(-230, 2160, 120):
		draw_circle(Vector2(float(x), 568.0), 2.2, Color(0.60, 0.71, 0.79, 0.64))
	draw_line(Vector2(-250.0, 720.0), Vector2(2150.0, 720.0), INK, 4.0)

	# The night lighting changes on the roof itself, not only in the skyline.
	var puddle_glint := 0.035 + 0.025 * (0.5 + 0.5 * sin(_time * 2.5))
	for puddle_x in [520.0, 1110.0, 1760.0]:
		draw_line(Vector2(puddle_x, 646.0), Vector2(puddle_x + 72.0, 646.0), Color(0.36, 0.76, 0.92, puddle_glint * (3.0 + night * 4.0)), 3.0)
		draw_line(Vector2(puddle_x + 15.0, 652.0), Vector2(puddle_x + 48.0, 652.0), Color(1.0, 0.68, 0.34, warm * 0.22 + night * 0.10), 1.0)

	# Tiny status lamps on the parapet pulse in the evening and at night.
	var lamp_glow := clampf(night * 0.72 + warm * 0.22, 0.0, 1.0)
	for lamp_x in [18.0, 650.0, 1260.0, 1880.0]:
		draw_circle(Vector2(lamp_x, 555.0), 6.0, Color(1.0, 0.35, 0.16, 0.10 + lamp_glow * 0.22))
		draw_circle(Vector2(lamp_x, 555.0), 2.8, Color(1.0, 0.66, 0.32, 0.26 + lamp_glow * 0.68))
