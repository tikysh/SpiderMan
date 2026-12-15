extends Node2D

const SecurityCameraScene := preload("res://scenes/fisk_security_camera.tscn")
const EvidenceMarkerScene := preload("res://scenes/fisk_evidence_marker.tscn")

var _clock := 0.0
var _ambient_phase := 0.0

func _ready() -> void:
	z_index = -7
	for index in range(3):
		var camera := SecurityCameraScene.instantiate() as Node2D
		camera.name = "SecurityCamera_%d" % index
		camera.position = Vector2(480.0 + float(index) * 720.0, 198.0)
		add_child(camera)
	for index in range(3):
		var evidence := EvidenceMarkerScene.instantiate() as Node2D
		evidence.name = "Evidence_%d" % index
		evidence.position = Vector2([270.0, 1180.0, 2225.0][index], 538.0)
		add_child(evidence)
	# Physical side walls keep the stealth route inside the facility.
	for side_x in [0.0, 2480.0]:
		var wall := StaticBody2D.new()
		wall.position = Vector2(side_x, 350.0)
		wall.collision_layer = 1
		wall.collision_mask = 0
		var shape := RectangleShape2D.new()
		shape.size = Vector2(38.0, 700.0)
		var collision := CollisionShape2D.new()
		collision.shape = shape
		wall.add_child(collision)
		add_child(wall)

func _process(delta: float) -> void:
	_clock += delta
	_ambient_phase += delta
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0.0, 0.0, 2500.0, 720.0), Color(0.012, 0.024, 0.040))
	# High steel rafters and the ceiling grid give the warehouse a readable scale.
	for beam in range(13):
		var bx := float(beam) * 208.0
		draw_line(Vector2(bx, 0.0), Vector2(bx + 88.0, 475.0), Color(0.08, 0.13, 0.17), 8.0)
		draw_line(Vector2(bx + 88.0, 475.0), Vector2(bx + 168.0, 0.0), Color(0.08, 0.13, 0.17), 8.0)
		draw_line(Vector2(bx - 30.0, 80.0), Vector2(bx + 220.0, 80.0), Color(0.18, 0.24, 0.27), 3.0)
	for panel in range(18):
		var px := float(panel) * 142.0
		draw_rect(Rect2(px, 104.0, 132.0, 344.0), Color(0.022, 0.042, 0.057))
		draw_rect(Rect2(px, 104.0, 132.0, 344.0), Color(0.14, 0.21, 0.24, 0.7), false, 2.0)
		for seam in range(4):
			draw_line(Vector2(px + 10.0 + float(seam) * 34.0, 122.0), Vector2(px + 10.0 + float(seam) * 34.0, 434.0), Color(0.08, 0.13, 0.16), 2.0)
	# Upper windows, office glass and a raised control mezzanine.
	for window in range(8):
		var wx := 190.0 + float(window) * 300.0
		draw_rect(Rect2(wx, 122.0, 178.0, 92.0), Color(0.055, 0.13, 0.16, 0.8))
		draw_rect(Rect2(wx, 122.0, 178.0, 92.0), Color(0.38, 0.53, 0.56, 0.7), false, 3.0)
		draw_line(Vector2(wx + 89.0, 122.0), Vector2(wx + 89.0, 214.0), Color(0.20, 0.32, 0.36), 3.0)
	draw_rect(Rect2(1800.0, 250.0, 600.0, 198.0), Color(0.025, 0.042, 0.056, 0.95))
	draw_rect(Rect2(1800.0, 250.0, 600.0, 198.0), Color(0.33, 0.44, 0.47), false, 4.0)
	draw_rect(Rect2(1830.0, 278.0, 540.0, 134.0), Color(0.045, 0.105, 0.12))
	for monitor in range(4):
		var mx := 1850.0 + float(monitor) * 126.0
		draw_rect(Rect2(mx, 296.0, 105.0, 74.0), Color(0.012, 0.028, 0.037))
		draw_rect(Rect2(mx, 296.0, 105.0, 74.0), Color(0.27, 0.64, 0.58, 0.65), false, 2.0)
		draw_line(Vector2(mx + 12.0, 354.0), Vector2(mx + 90.0, 314.0), Color(0.38, 0.79, 0.69, 0.5), 2.0)
	# Storage racks and stacked shipping cases in the middle distance.
	for rack in range(7):
		var rx := 88.0 + float(rack) * 350.0
		draw_line(Vector2(rx, 338.0), Vector2(rx, 510.0), Color(0.18, 0.27, 0.30), 8.0)
		draw_line(Vector2(rx + 160.0, 338.0), Vector2(rx + 160.0, 510.0), Color(0.18, 0.27, 0.30), 8.0)
		for shelf in range(3):
			var sy := 370.0 + float(shelf) * 56.0
			draw_line(Vector2(rx - 8.0, sy), Vector2(rx + 168.0, sy), Color(0.36, 0.44, 0.43), 6.0)
			for crate in range(2):
				var cx := rx + 10.0 + float(crate) * 83.0
				draw_rect(Rect2(cx, sy - 41.0, 68.0, 38.0), Color(0.09, 0.14, 0.16))
				draw_rect(Rect2(cx, sy - 41.0, 68.0, 38.0), Color(0.30, 0.39, 0.39), false, 2.0)
				draw_line(Vector2(cx + 7.0, sy - 34.0), Vector2(cx + 60.0, sy - 10.0), Color(0.46, 0.55, 0.50), 2.0)
	# Amber industrial lamps and their soft pools.
	for lamp in range(10):
		var lx := 108.0 + float(lamp) * 250.0
		var pulse := 0.78 + 0.14 * sin(_ambient_phase * 1.8 + float(lamp))
		draw_circle(Vector2(lx, 246.0), 9.0, Color(1.0, 0.68, 0.33, pulse))
		draw_circle(Vector2(lx, 246.0), 42.0, Color(1.0, 0.50, 0.18, 0.06))
	# Concrete floor and foreground rails.
	draw_rect(Rect2(0.0, 580.0, 2500.0, 140.0), Color(0.030, 0.045, 0.055))
	draw_line(Vector2(0.0, 582.0), Vector2(2500.0, 582.0), Color(0.33, 0.43, 0.44), 5.0)
	for seam in range(28):
		var sx := float(seam) * 92.0
		draw_line(Vector2(sx, 590.0), Vector2(sx - 42.0, 720.0), Color(0.14, 0.21, 0.23, 0.7), 2.0)
	for puddle in range(12):
		var px := float(puddle) * 202.0 + 34.0
		draw_line(Vector2(px, 630.0), Vector2(px + 75.0, 630.0), Color(0.27, 0.58, 0.64, 0.16), 3.0)
	# Fisk Security sign: polished exterior, coercive machinery inside.
	draw_rect(Rect2(950.0, 30.0, 500.0, 58.0), Color(0.018, 0.030, 0.039, 0.94))
	draw_rect(Rect2(950.0, 30.0, 500.0, 58.0), Color(0.65, 0.54, 0.36, 0.8), false, 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(977.0, 68.0), "WILSON FISK  /  PRIVATE SECURITY OPERATIONS", HORIZONTAL_ALIGNMENT_LEFT, 450.0, 17, Color(0.90, 0.80, 0.62))
