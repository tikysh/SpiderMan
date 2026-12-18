extends Node

const MainScene := preload("res://scenes/main.tscn")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var main = MainScene.instantiate()
	add_child(main)
	await get_tree().process_frame
	var screen := main.street_art.get_node_or_null("DailyBugleBroadcast") as Sprite2D
	var headline := main.street_art.get_node_or_null("DailyBugleBroadcast/BroadcastHeadline") as Label
	var ticker := main.street_art.get_node_or_null("DailyBugleBroadcast/BroadcastTicker") as Label
	var lower_plate := main.street_art.get_node_or_null("DailyBugleBroadcast/BroadcastLowerThirdPlate") as ColorRect
	var nameplate := main.street_art.get_node_or_null("DailyBugleBroadcast/JamesonNameplate") as Label
	if screen == null or headline == null or ticker == null or lower_plate == null or nameplate == null:
		_fail("Daily Bugle requires a world-space broadcast, headline, ticker and lower-third plate.")
		return
	if screen.get_parent() != main.street_art or screen.z_index <= 0:
		_fail("The Daily Bugle must remain a world-space object attached to StreetArt.")
		return
	if nameplate.text != "ДЖЕЙ ДЖЕЙ ДЖЕЙ":
		_fail("The lower-third must display the requested words: ДЖЕЙ ДЖЕЙ ДЖЕЙ.")
		return
	var font := nameplate.get_theme_font("font")
	if font == null or not font.get_font_name().begins_with("Rubik"):
		_fail("The lower-third must use the included Rubik font.")
		return
	if nameplate.get_theme_color("font_color") != Color.WHITE:
		_fail("The lower-third must be white.")
		return
	if lower_plate.color.a < 0.8:
		_fail("The lower-third needs a strong dark translucent plate for legibility.")
		return
	main.street_art._cycle_daily_bugle_headline()
	if headline.text == "НОВОСТИ НЬЮ-ЙОРКА":
		_fail("The Daily Bugle headline must rotate instead of remaining a static placeholder.")
		return

	main.queue_free()
	await get_tree().process_frame
	print("DAILY BUGLE SCREEN TEST PASSED: dynamic world-space news, Rubik headline and white Cyrillic J.J.J. lower-third.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
