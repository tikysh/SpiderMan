extends Node

const StorySequenceScene := preload("res://scenes/story_sequence.tscn")


func _ready() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var story := StorySequenceScene.instantiate()
	add_child(story)
	await get_tree().process_frame

	if not story._dialogue_active or story._dialogue_lines.size() != story.PLAZA_LINES.size():
		_fail("Story must begin with the Oscorp plaza conversation.")
		return
	if story._stage != story.Stage.PLAZA:
		_fail("Story must begin outside Oscorp, not on a roof.")
		return
	if story.DEBUG_STAGE_LABELS.size() != 153:
		_fail("Developer scene picker must list all 153 current story stages, including Acts VIII and IX.")
		return
	var f10 := InputEventKey.new()
	f10.keycode = KEY_F10
	f10.pressed = true
	story._input(f10)
	if not story._debug_panel.visible:
		_fail("F10 must open the developer scene panel.")
		return
	story._debug_stage_picker.select(5)
	story._on_debug_jump_pressed()
	if story._stage != story.Stage.OFFICE or not story._dialogue_active:
		_fail("Developer panel must jump directly to the office conversation.")
		return
	if story._debug_panel.visible:
		_fail("Developer panel should close after selecting a scene.")
		return
	story._debug_jump_to_stage(story.Stage.PLAZA)
	var plaza_text := ""
	for line in story.PLAZA_LINES:
		plaza_text += String(line["text"]) + " "
	if plaza_text.contains("образец") or plaza_text.contains("симбиот") or plaza_text.contains("посмотреть") or plaza_text.contains("покажу"):
		_fail("Spider-Man must not be invited to Norman's private sample.")
		return

	var sound_fx := get_node_or_null("/root/SoundFX")
	if sound_fx == null or sound_fx._kenney_loaded_assets < 7:
		_fail("Kenney CC0 story audio files did not all decode.")
		return

	story._enter_stage(story.Stage.PETER_ROOFTOP)
	if story._dialogue_active or story._stage != story.Stage.PETER_ROOFTOP:
		_fail("Peter's rooftop costume change should be an animated scene.")
		return
	story._enter_stage(story.Stage.RETURN_TO_OSCORP)
	if story._dialogue_active or story._stage != story.Stage.RETURN_TO_OSCORP:
		_fail("Peter's civilian web-swing return to Oscorp did not initialize.")
		return

	story._enter_stage(story.Stage.OFFICE)
	if not story._dialogue_active or story._dialogue_lines.size() < 6:
		_fail("Norman's private invitation must happen in his office with Peter.")
		return
	story._advance_dialogue()
	story._advance_dialogue()
	if not story._office_peter_entry_started:
		_fail("Peter's office entrance should begin when his first line starts.")
		return
	story._process(0.35)
	var peter_entry_before_next_line: float = story._office_peter_entry_progress
	story._advance_dialogue()
	story._process(0.25)
	if story._office_peter_entry_progress <= peter_entry_before_next_line:
		_fail("Peter's office entrance should continue once, not reset on Enter.")
		return
	story._advance_dialogue()
	if not story._office_harry_exit_started:
		_fail("Harry should begin leaving when his farewell line starts.")
		return
	story._process(1.0)
	if story._office_peter_entry_progress < 0.99 or story._office_harry_exit_progress < 0.99:
		_fail("Peter's entrance and Harry's exit should finish and stay complete.")
		return
	var peter_entry_finished: float = story._office_peter_entry_progress
	var harry_exit_finished: float = story._office_harry_exit_progress
	story._advance_dialogue()
	story._process(0.2)
	if not is_equal_approx(story._office_peter_entry_progress, peter_entry_finished) or not is_equal_approx(story._office_harry_exit_progress, harry_exit_finished):
		_fail("Office character blocking must not replay on later Enter presses.")
		return
	story._enter_stage(story.Stage.LAB)
	if not story._dialogue_active or story._dialogue_lines.size() < 8:
		_fail("Research lab conversation did not initialize.")
		return

	story._enter_stage(story.Stage.STEALTH)
	if not story._mission_label.visible or not story._alert_back.visible:
		_fail("Stealth objective or security alert meter is missing.")
		return
	story._scanner_time = 0.0
	var next_scanner_time := 0.34
	story._peter_x = 270.0 + (sin(next_scanner_time * 1.22) + 1.0) * 355.0
	story._process_stealth(next_scanner_time)
	if story._scanner_cooldown <= 0.0 or not story._notice_label.visible:
		_fail("Security scanner should detect an exposed player quickly.")
		return
	story._peter_x = 1080.0
	story._process_stealth(0.016)
	if not story._tank_near:
		_fail("Peter should be able to reach the containment tank.")
		return

	story._enter_stage(story.Stage.TANK_BREAK)
	if story._stage != story.Stage.TANK_BREAK:
		_fail("Tank break story beat did not initialize.")
		return
	story._symbiote_attached = true
	story._enter_stage(story.Stage.PANIC)
	if not story._dialogue_active or not story._symbiote_attached:
		_fail("Symbiote infection aftermath did not initialize.")
		return

	story._enter_stage(story.Stage.ACT_ONE)
	if story._dialogue_active or not story._dialogue_panel.visible:
		_fail("Act I title card did not initialize.")
		return

	story._enter_stage(story.Stage.NIGHT_FLIGHT_HOME)
	if story._stage != story.Stage.NIGHT_FLIGHT_HOME:
		_fail("Night-time flight after the symbiote escape did not initialize.")
		return
	story._enter_stage(story.Stage.HOME_WINDOW)
	if story._stage != story.Stage.HOME_WINDOW:
		_fail("Apartment window entry scene did not initialize.")
		return
	story._enter_stage(story.Stage.HOME_ROOM)
	if not story._dialogue_active or story._dialogue_lines.size() != story.HOME_LINES.size():
		_fail("Peter's home reaction and attempt to shake off the symbiote did not initialize.")
		return
	story._enter_stage(story.Stage.BEDTIME)
	story._process(4.1)
	if story._stage != story.Stage.MORNING_FLIGHT:
		_fail("Sleep-to-morning transition did not initialize.")
		return
	story._enter_stage(story.Stage.SCHOOL_ENTRY)
	story._enter_stage(story.Stage.SCHOOL_CORRIDOR)
	if not story._stealth_hint_label.visible:
		_fail("Interactive school corridor controls were not shown.")
		return
	var school_start: float = story._school_x
	Input.action_press("move_right")
	story._process_school_corridor(0.35, false)
	Input.action_release("move_right")
	if story._school_x <= school_start:
		_fail("Peter must be directly controllable in the school corridor.")
		return
	story._school_x = 720.0
	story._process_school_corridor(0.016, false)
	if not story._dialogue_active or story._stage != story.Stage.FLASH_CONFRONTATION:
		_fail("Flash should confront Peter when he reaches him.")
		return
	for i in range(story.FLASH_LINES.size()):
		story._advance_dialogue()
	if story._stage != story.Stage.FLASH_DODGE:
		_fail("Peter's Spider-Sense dodge beat did not initialize.")
		return
	story._enter_stage(story.Stage.FLASH_DODGE)
	story._process(1.2)
	if story._stage != story.Stage.FLASH_PROMPT:
		_fail("The player punch prompt did not appear after the dodge.")
		return
	Input.action_press("attack")
	story._process(0.016)
	Input.action_release("attack")
	if story._stage != story.Stage.FLASH_HIT or not story._flash_hit_landed:
		_fail("Player attack input did not trigger the Flash knockback scene.")
		return
	story._enter_stage(story.Stage.FLASH_HIT)
	story._process(1.6)
	if story._stage != story.Stage.FLASH_REACTION:
		_fail("School corridor reaction beat did not initialize.")
		return
	story._enter_stage(story.Stage.SCHOOL_AFTER_FLASH)
	story._school_x = 1140.0
	story._process_school_corridor(0.016, true)
	if story._stage != story.Stage.SCHOOL_DISMISSAL:
		_fail("The post-Flash school exit did not initialize.")
		return
	story._enter_stage(story.Stage.ROOFTOP_SUIT)
	story._process(5.1)
	if story._stage != story.Stage.BLACK_SUIT_REVEAL or not story._dialogue_active:
		_fail("Black symbiote suit reveal scene did not initialize.")
		return
	for i in range(story.BLACK_SUIT_LINES.size()):
		story._advance_dialogue()
	if story._stage != story.Stage.PATROL_START:
		_fail("Black suit ability introduction did not initialize.")
		return
	story._process(3.1)
	if not story._patrol_started_emitted:
		_fail("Story did not hand off to playable symbiote patrol.")
		return

	story.start_venom_bugle_story()
	if story._stage != story.Stage.VENOM_LAST_STAND or not story._dialogue_active:
		_fail("The first Venom kill confrontation should start with the last gang member.")
		return
	for i in range(story.VENOM_LAST_LINES.size()):
		story._advance_dialogue()
	if story._stage != story.Stage.VENOM_PROMPT:
		_fail("The Venom kill choice prompt should appear after the confrontation.")
		return
	Input.action_press("attack")
	story._process(0.016)
	Input.action_release("attack")
	if story._stage != story.Stage.VENOM_KILL:
		_fail("J/left click should resolve the player's choice to attack.")
		return
	story._process(1.7)
	if story._stage != story.Stage.VENOM_REALIZATION or not story._dialogue_active:
		_fail("Peter should react to what he has done before going to the Bugle.")
		return
	for i in range(story.VENOM_REALIZATION_LINES.size()):
		story._advance_dialogue()
	if story._stage != story.Stage.BUGLE_ENTRY:
		_fail("Peter should transition from the alley to the Daily Bugle.")
		return
	story._process(2.9)
	if story._stage != story.Stage.BUGLE_SCENE or not story._dialogue_active:
		_fail("The Daily Bugle conversation with Jameson and Eddie should initialize.")
		return
	var bugle_dialogue := ""
	for line in story.BUGLE_LINES:
		bugle_dialogue += String(line["speaker"]) + " " + String(line["text"]) + " "
	if not bugle_dialogue.contains("ЭДДИ БРОК") or not bugle_dialogue.contains("ДЖЕЙ ДЖОНА ДЖЕЙМСОН") or not bugle_dialogue.contains("Брок, отныне ты ведёшь тему"):
		_fail("Daily Bugle scene must show Eddie taking the Spider-Man assignment from Peter.")
		return
	for i in range(story.BUGLE_LINES.size()):
		story._advance_dialogue()
	if story._stage != story.Stage.BUGLE_EXIT:
		_fail("Daily Bugle scene should conclude with Peter leaving the newsroom.")
		return
	story._process(3.3)
	if not story._venom_bugle_finished_emitted:
		_fail("Daily Bugle story should return control to the open city.")
		return
	print("STORY TEST PASSED: Oscorp, school, symbiote infection, first Venom kill choice, Peter's remorse, Daily Bugle and Eddie Brock taking the Spider-Man assignment.")
	get_tree().quit(0)


func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
