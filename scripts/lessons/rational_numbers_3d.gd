extends Node3D
## Standalone spectator lesson: Angel guides a short 3D Rational Numbers class.

const TOPIC_ID := "math.u01.rational-numbers"
const MENU_SCENE := "res://scenes/ui_menu.tscn"
const ATTEMPT_SAVE_PATH := "user://rational_numbers_attempt.json"
const ANGEL_SCENE: PackedScene = preload("res://scenes/angel.tscn")
const TUTOR_URL := "http://127.0.0.1:8080/v1/chat/completions"

const INK := Color("#493a58")
const MUTED := Color("#786d82")
const PINK := Color("#ef779b")
const PURPLE := Color("#a994e8")
const MINT := Color("#a9dfca")
const CREAM := Color("#fff9f0")

const LESSON_STAGES := [
	{
		"minutes": "0–1",
		"formula": "RATIONAL NUMBERS",
		"narration": "Let’s explore rational numbers. A rational number is one that can be written as p over q, where p and q are integers and q is not zero.",
		"target": Vector3(-4.0, 0.0, 1.0),
	},
	{
		"minutes": "1–3",
		"formula": "p / q",
		"narration": "Think of p over q as a fraction: p is the numerator, q is the denominator. The important rule is that the denominator cannot be zero.",
		"target": Vector3(-2.2, 0.0, 0.0),
	},
	{
		"minutes": "3–4",
		"formula": "q ≠ 0",
		"narration": "Why can’t q be zero? Division by zero is undefined, so a fraction with zero in the denominator does not name a rational number.",
		"target": Vector3(0.0, 0.0, -0.5),
		"question": "Which fraction has a valid denominator?",
		"choices": [
			{"text": "5 / 0", "correct": false,
				"feedback": "Not this one: its denominator is zero. A rational number needs q ≠ 0."},
			{"text": "0 / 5", "correct": true,
				"feedback": "That’s right! The numerator may be zero; the denominator is 5, not zero."},
			{"text": "0 / 0", "correct": false,
				"feedback": "Both entries are zero, so the denominator is still zero. It is not allowed."},
		],
	},
	{
		"minutes": "4–6",
		"formula": "1/4 = 0.25",
		"narration": "Some rational numbers have decimals that stop. One quarter is 0.25. We call this a terminating decimal, and the textbook lists it as a rational-number example.",
		"target": Vector3(2.2, 0.0, -0.5),
		"question": "Why is 0.25 rational?",
		"choices": [
			{"text": "It terminates and equals 1 / 4", "correct": true,
				"feedback": "Exactly! 0.25 stops, and it is equal to 1/4."},
			{"text": "It never ends", "correct": false,
				"feedback": "Look again: 0.25 has only two decimal digits. It terminates."},
		],
	},
	{
		"minutes": "6–8",
		"formula": "0.333… = 1/3",
		"narration": "A decimal can also repeat forever and still be rational. Here, 0.333 and so on is one third. Terminating or repeating: both patterns can represent rational numbers.",
		"target": Vector3(4.0, 0.0, 0.8),
		"question": "Is 0.333… rational or irrational?",
		"choices": [
			{"text": "Rational: the 3 repeats", "correct": true,
				"feedback": "Yes! It repeats, and 0.333… equals 1/3."},
			{"text": "Irrational: it has many digits", "correct": false,
				"feedback": "The number of digits isn’t the test. Here the 3 repeats, and 0.333… = 1/3."},
		],
	},
	{
		"minutes": "8–10",
		"formula": "3/8 = 0.375",
		"narration": "Final challenge! The book gives three eighths as 0.375. Decide why that makes it rational, then tell Angel another terminating or repeating decimal you remember.",
		"target": Vector3(1.0, 0.0, 1.1),
		"question": "Which statement correctly classifies 3/8 = 0.375?",
		"choices": [
			{"text": "Rational: 3/8 is p/q and 0.375 terminates", "correct": true,
				"feedback": "Brilliant! It has p/q form and its decimal terminates."},
			{"text": "Not rational: every decimal is irrational", "correct": false,
				"feedback": "Decimals can be rational. A terminating decimal like 0.375 is rational."},
		],
		"finish": true,
	},
]

var _angel: CharacterBody3D
var _lesson_data: Dictionary = {}
var _stage_index := 0
var _answered := false
var _tutor_request_pending := false
var _local_tutor_context := ""
var _voice: VoiceManager = VoiceManager.new()
var _equations: Array[Label3D] = []
var _angel_speech: Label
var _stage_label: Label
var _question_label: Label
var _answers: VBoxContainer
var _continue_button: Button
var _ask_line: LineEdit
var _tutor_status: Label
var _request: HTTPRequest
var _active_fraction_bar: Node3D
var _fraction_caption: Label3D
var _question_count := 0
var _correct_count := 0
var _pending_tutor_question := ""
var _attempt_answers: Dictionary = {}
var _attempt_recorded := false


func _ready() -> void:
	_load_topic()
	if _lesson_data.is_empty():
		call_deferred("_return_to_menu")
		return
	_build_world()
	_build_interface()
	_start_lesson()


func _load_topic() -> void:
	if not GameSession.has_topic_content(TOPIC_ID):
		push_error("Rational Numbers lesson data is missing.")
		return
	_lesson_data = GameSession.load_topic_data(TOPIC_ID)
	if _lesson_data.is_empty():
		push_error("Rational Numbers lesson data could not be parsed.")
		return
	_local_tutor_context = _build_tutor_context(_lesson_data)
	if GameSession.resume_pending and GameSession.last_topic_id == TOPIC_ID:
		_stage_index = clampi(GameSession.last_slide_index, 0, LESSON_STAGES.size() - 1)
		_load_attempt_results()
	else:
		_attempt_answers.clear()
		_attempt_recorded = false
		_save_attempt_results()
	_correct_count = _attempt_answers.size()
	GameSession.selected_topic_id = TOPIC_ID
	GameSession.resume_pending = false


func _build_world() -> void:
	var environment_node := WorldEnvironment.new()
	var world_environment := Environment.new()
	world_environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("#84c4ef")
	sky_material.sky_horizon_color = Color("#fce9d1")
	sky_material.ground_bottom_color = Color("#8ab89b")
	sky_material.ground_horizon_color = Color("#fce9d1")
	sky.sky_material = sky_material
	world_environment.sky = sky
	world_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world_environment.ambient_light_color = Color("#e2ecff")
	world_environment.ambient_light_energy = 0.65
	environment_node.environment = world_environment
	add_child(environment_node)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sun.light_color = Color("#fff0d9")
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	add_child(sun)

	_add_floor()
	_add_clouds()
	_add_fraction_bar()
	_add_equations()
	_add_camera()

	# Angel scene is 2D, wrap in Sprite3D for 3D world
	var angel_2d = ANGEL_SCENE.instantiate()
	_angel = Node3D.new()
	_angel.name = "AutonomousAngel"
	_angel.position = Vector3(-5.0, 1.0, 1.0)
	
	# Add 2D angel as Sprite3D with billboard
	var sprite3d = Sprite3D.new()
	sprite3d.texture = angel_2d.get_node_or_null("BodySprite").texture
	sprite3d.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	sprite3d.scale = Vector3(2.5, 2.5, 1.0)
	sprite3d.position = Vector3(0, 1.5, 0)
	_angel.add_child(sprite3d)
	
	# Keep reference to 2D angel for method calls
	_angel.add_child(angel_2d)
	angel_2d.position = Vector3(0, 0, 0)
	_angel.call_deferred("set_autonomous_mode", true)
	add_child(_angel)


func _add_floor() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#9bd6ba")
	material.roughness = 0.92
	var ground_mesh := BoxMesh.new()
	ground_mesh.size = Vector3(30.0, 0.6, 24.0)
	var ground := MeshInstance3D.new()
	ground.name = "FloatingLearningGarden"
	ground.position.y = -0.3
	ground.mesh = ground_mesh
	ground.material_override = material
	add_child(ground)

	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position.y = -0.3
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = ground_mesh.size
	collider.shape = shape
	body.add_child(collider)
	add_child(body)

	var rim_mesh := CylinderMesh.new()
	rim_mesh.top_radius = 12.8
	rim_mesh.bottom_radius = 12.3
	rim_mesh.height = 0.45
	var rim := MeshInstance3D.new()
	rim.position = Vector3(0.0, -0.68, 0.0)
	rim.mesh = rim_mesh
	rim.material_override = _material(Color("#72bb9a"))
	add_child(rim)


func _add_clouds() -> void:
	for index in range(10):
		var cloud := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		var radius := 0.3 + float((index * 7) % 4) * 0.08
		sphere.radius = radius
		sphere.height = radius * 2.0
		cloud.mesh = sphere
		cloud.material_override = _material(Color("#fffaf2"))
		cloud.position = Vector3(
			float((index * 13) % 23) - 11.0,
			2.5 + float(index % 3) * 0.45,
			float((index * 9) % 15) - 7.0)
		cloud.scale = Vector3(1.4, 0.55, 0.8)
		add_child(cloud)
		var tween := create_tween().set_loops()
		tween.tween_property(cloud, "position:y", cloud.position.y + 0.18, 1.8 + index * 0.04)
		tween.tween_property(cloud, "position:y", cloud.position.y, 1.8 + index * 0.04)


func _add_fraction_bar() -> void:
	_active_fraction_bar = Node3D.new()
	_active_fraction_bar.name = "FractionVisual"
	_active_fraction_bar.position = Vector3(2.7, 0.35, -1.3)
	add_child(_active_fraction_bar)
	for part in range(4):
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.72, 0.38, 0.32)
		var piece := MeshInstance3D.new()
		piece.mesh = mesh
		piece.position = Vector3(float(part) * 0.78, 0.0, 0.0)
		piece.material_override = _material(
			Color("#f2769d") if part == 0 else Color("#fff2df"))
		_active_fraction_bar.add_child(piece)
		var outline := MeshInstance3D.new()
		var outline_mesh := BoxMesh.new()
		outline_mesh.size = Vector3(0.76, 0.42, 0.35)
		outline.mesh = outline_mesh
		outline.position = piece.position
		outline.material_override = _material(Color("#fffaf3"))
		outline.scale = Vector3(1.03, 1.03, 1.03)
		outline.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_active_fraction_bar.add_child(outline)
		_active_fraction_bar.move_child(outline, 0)
	_fraction_caption = _add_world_text(
		"1/4 of the bar is filled", Vector3(3.9, 1.3, -1.8), 34, Color("#fffaf3"))
	_fraction_caption.visible = false


func _add_equations() -> void:
	var formulas := [
		{"text": "RATIONAL NUMBERS", "color": Color("#ffd978"), "at": Vector3(-0.2, 3.3, -2.4)},
		{"text": "p / q", "color": Color("#fff5d8"), "at": Vector3(-0.2, 3.25, -2.4)},
		{"text": "q ≠ 0", "color": Color("#ffb3c8"), "at": Vector3(0.1, 3.25, -2.4)},
		{"text": "1/4 = 0.25", "color": Color("#fff5d8"), "at": Vector3(1.5, 3.2, -2.6)},
		{"text": "0.333… = 1/3", "color": Color("#fff5d8"), "at": Vector3(1.1, 3.2, -2.6)},
		{"text": "3/8 = 0.375", "color": Color("#fff5d8"), "at": Vector3(0.8, 3.2, -2.6)},
	]
	for formula: Dictionary in formulas:
		var label := _add_world_text(
			String(formula["text"]), formula["at"], 72, formula["color"])
		label.visible = false
		_equations.append(label)


func _add_world_text(text: String, at: Vector3, size: int, color: Color) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.position = at
	label.font_size = size
	label.pixel_size = 0.01
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.modulate = color
	label.outline_size = 10
	label.outline_modulate = Color("#594566")
	add_child(label)
	return label


func _add_camera() -> void:
	var camera := Camera3D.new()
	camera.name = "SpectatorCamera"
	camera.position = Vector3(0.0, 8.0, 17.0)
	camera.fov = 49.0
	camera.current = true
	add_child(camera)
	camera.look_at(Vector3(0.0, 1.2, -0.6), Vector3.UP)


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.8
	return material


func _build_interface() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	var safe_area := MarginContainer.new()
	safe_area.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	safe_area.add_theme_constant_override("margin_left", 22)
	safe_area.add_theme_constant_override("margin_top", 16)
	safe_area.add_theme_constant_override("margin_right", 22)
	safe_area.add_theme_constant_override("margin_bottom", 16)
	layer.add_child(safe_area)

	var vertical := VBoxContainer.new()
	vertical.add_theme_constant_override("separation", 10)
	safe_area.add_child(vertical)
	var header := HBoxContainer.new()
	vertical.add_child(header)
	var title := _make_label("RATIONAL NUMBERS", 22, Color("#fffaf3"))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	_stage_label = _make_label("", 16, Color("#fffaf3"))
	header.add_child(_stage_label)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vertical.add_child(spacer)

	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _panel_style(CREAM))
	vertical.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	panel.add_child(content)
	_angel_speech = _make_label("", 18, INK)
	_angel_speech.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(_angel_speech)
	_question_label = _make_label("", 16, MUTED)
	_question_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(_question_label)
	_answers = VBoxContainer.new()
	_answers.add_theme_constant_override("separation", 6)
	content.add_child(_answers)

	var ask_row := HBoxContainer.new()
	ask_row.add_theme_constant_override("separation", 8)
	content.add_child(ask_row)
	_ask_line = LineEdit.new()
	_ask_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ask_line.placeholder_text = "Ask Angel about this topic…"
	_ask_line.add_theme_color_override("font_color", INK)
	_ask_line.text_submitted.connect(_on_question_submitted)
	ask_row.add_child(_ask_line)
	var ask_button := _make_button("Ask Angel", PURPLE)
	ask_button.pressed.connect(_ask_angel)
	ask_row.add_child(ask_button)
	_tutor_status = _make_label("", 13, MUTED)
	_tutor_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(_tutor_status)

	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 8)
	content.add_child(controls)
	var replay := _make_button("Replay Angel", MINT)
	replay.pressed.connect(_replay_stage)
	controls.add_child(replay)
	var controls_spacer := Control.new()
	controls_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_child(controls_spacer)
	_continue_button = _make_button("Continue  →", PINK)
	_continue_button.pressed.connect(_advance_stage)
	controls.add_child(_continue_button)
	var exit_button := _make_button("Menu", Color("#e8e0ef"))
	exit_button.pressed.connect(_return_to_menu)
	controls.add_child(exit_button)

	_request = HTTPRequest.new()
	_request.timeout = 20.0
	_request.request_completed.connect(_on_tutor_response)
	add_child(_request)


func _start_lesson() -> void:
	if _lesson_data.is_empty():
		return
	_show_stage(_stage_index)


func _show_stage(index: int) -> void:
	_stage_index = clampi(index, 0, LESSON_STAGES.size() - 1)
	_answered = false
	var stage: Dictionary = LESSON_STAGES[_stage_index]
	_voice.stop()
	GameSession.selected_topic_id = TOPIC_ID
	GameSession.save_resume_position(TOPIC_ID, _stage_index)
	_stage_label.text = "Part %d / %d  ·  %s min" % [
		_stage_index + 1, LESSON_STAGES.size(), String(stage["minutes"])]
	_angel_speech.text = String(stage["narration"])
	_tutor_status.text = ""
	_ask_line.clear()
	_voice.speak(String(stage["narration"]))

	for formula_index: int in _equations.size():
		_equations[formula_index].visible = formula_index == _stage_index
		_equations[formula_index].modulate.a = 0.0
		_equations[formula_index].scale = Vector3(0.82, 0.82, 0.82)
	var active_equation := _equations[_stage_index]
	var show_tween := create_tween()
	show_tween.tween_property(active_equation, "modulate:a", 1.0, 0.55)
	show_tween.parallel().tween_property(active_equation, "scale", Vector3.ONE, 0.65) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if _active_fraction_bar != null:
		_active_fraction_bar.visible = _stage_index == 3
	if _fraction_caption != null:
		_fraction_caption.visible = _stage_index == 3

	if _angel != null:
		_angel.call("set_mood", "happy" if _stage_index == 0 else "neutral")
		_angel.call("move_autonomously_to", stage["target"])

	_question_label.text = String(stage.get("question", ""))
	_clear_children(_answers)
	var choices: Array = stage.get("choices", [])
	var already_answered := _attempt_answers.has(str(_stage_index))
	for choice: Dictionary in choices:
		var answer_button := _make_button(String(choice["text"]), MINT)
		answer_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		answer_button.disabled = already_answered
		answer_button.pressed.connect(_choose_answer.bind(choice, answer_button))
		_answers.add_child(answer_button)
	_answered = already_answered
	if already_answered:
		_tutor_status.text = "You already solved this one. Continue whenever you’re ready."
	_continue_button.disabled = not choices.is_empty() and not already_answered
	_continue_button.text = "Finish lesson" if bool(stage.get("finish", false)) else "Continue  →"


func _choose_answer(choice: Dictionary, selected_button: Button) -> void:
	if _answered:
		return
	var is_correct := bool(choice["correct"])
	_tutor_status.text = String(choice["feedback"])
	_angel_speech.text = String(choice["feedback"])
	_voice.speak(String(choice["feedback"]))
	if not is_correct:
		_angel.call("set_mood", "thinking")
		_continue_button.disabled = true
		return
	_answered = true
	_attempt_answers[str(_stage_index)] = true
	_correct_count = _attempt_answers.size()
	_save_attempt_results()
	_angel.call("set_mood", "excited")
	var celebrate := selected_button.create_tween()
	celebrate.tween_property(selected_button, "scale", Vector2(1.04, 1.04), 0.16)
	celebrate.tween_property(selected_button, "scale", Vector2.ONE, 0.2)
	for answer_node: Node in _answers.get_children():
		if answer_node is Button:
			(answer_node as Button).disabled = true
	_continue_button.disabled = false


func _advance_stage() -> void:
	var current: Dictionary = LESSON_STAGES[_stage_index]
	if bool(current.get("finish", false)):
		_finish_lesson()
		return
	_show_stage(_stage_index + 1)


func _finish_lesson() -> void:
	_voice.stop()
	var question_total := _question_total()
	var percent := roundi(100.0 * float(_correct_count) / float(question_total))
	if not _attempt_recorded:
		var progress := LearningProgress.new()
		progress.load_progress()
		var scaled_quiz_score := roundi(float(_correct_count) * 3.0 / float(question_total))
		progress.record_attempt(TOPIC_ID, scaled_quiz_score)
		progress.record_understanding(TOPIC_ID, percent, percent, percent)
		_attempt_recorded = true
		_save_attempt_results()
	GameSession.save_resume_position(TOPIC_ID, _stage_index)
	_stage_label.text = "Adventure complete  ·  %d%% on answered checks" % percent
	_angel_speech.text = "Lovely work! You explored p/q, why q cannot be zero, and terminating and repeating decimals. Your answered checks are saved for review."
	_question_label.text = "Try explaining in your own words: what makes a number rational?"
	_clear_children(_answers)
	_continue_button.disabled = true
	_continue_button.text = "You did it!  ★"
	_angel.call("set_mood", "excited")
	_angel.call("move_autonomously_to", Vector3(0.0, 0.0, 1.0))
	_voice.speak(_angel_speech.text)


func _question_total() -> int:
	var total := 0
	for stage: Dictionary in LESSON_STAGES:
		if not (stage.get("choices", []) as Array).is_empty():
			total += 1
	return total


func _load_attempt_results() -> void:
	_attempt_answers.clear()
	if not FileAccess.file_exists(ATTEMPT_SAVE_PATH):
		return
	var file := FileAccess.open(ATTEMPT_SAVE_PATH, FileAccess.READ)
	if file == null:
		push_error("Rational Numbers lesson cannot read attempt progress.")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not (parsed is Dictionary):
		push_error("Rational Numbers attempt progress is malformed.")
		return
	var saved: Dictionary = parsed
	if String(saved.get("topic_id", "")) != TOPIC_ID:
		return
	var answers: Variant = saved.get("answers", {})
	if answers is Dictionary:
		for stage_index: Variant in (answers as Dictionary):
			var numeric_index := int(String(stage_index))
			if numeric_index >= 0 and numeric_index < LESSON_STAGES.size():
				_attempt_answers[String(stage_index)] = bool((answers as Dictionary)[stage_index])
	_attempt_recorded = bool(saved.get("recorded", false))


func _save_attempt_results() -> void:
	var data := {
		"topic_id": TOPIC_ID,
		"answers": _attempt_answers,
		"recorded": _attempt_recorded,
	}
	var temp_path := ATTEMPT_SAVE_PATH + ".tmp"
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		push_error("Rational Numbers lesson cannot write attempt progress.")
		return
	file.store_string(JSON.stringify(data))
	file.close()
	var directory := DirAccess.open("user://")
	if directory == null:
		push_error("Rational Numbers lesson cannot open the save directory.")
		return
	if directory.file_exists(ATTEMPT_SAVE_PATH):
		var remove_error := directory.remove(ATTEMPT_SAVE_PATH)
		if remove_error != OK:
			push_error("Rational Numbers lesson cannot replace attempt progress (%d)." % remove_error)
			return
	var rename_error := directory.rename(temp_path.get_file(), ATTEMPT_SAVE_PATH.get_file())
	if rename_error != OK:
		push_error("Rational Numbers lesson cannot save attempt progress (%d)." % rename_error)


func _replay_stage() -> void:
	_show_stage(_stage_index)


func _ask_angel() -> void:
	var question := _ask_line.text.strip_edges()
	if question.is_empty() or _tutor_request_pending:
		return
	_ask_line.clear()
	_tutor_status.text = "Angel is thinking…"
	_tutor_request_pending = true
	_pending_tutor_question = question
	var messages := [
		{
			"role": "system",
			"content": "You are Angel, a kind offline mathematics tutor. Answer the student's question in simple, friendly English. Use the local lesson notes below as the primary source; basic arithmetic reasoning is allowed. Do not invent textbook quotations or page citations. If uncertain, say so and give a safe hint. Keep answers under 90 words.\n\nLOCAL LESSON NOTES:\n" + _local_tutor_context,
		},
		{"role": "user", "content": question},
	]
	var body := {
		"model": "local-model",
		"messages": messages,
		"temperature": 0.25,
		"max_tokens": 160,
		"stream": false,
	}
	var headers := PackedStringArray(["Content-Type: application/json"])
	var error := _request.request(
		TUTOR_URL, headers, HTTPClient.METHOD_POST, JSON.stringify(body))
	if error != OK:
		_tutor_request_pending = false
		push_warning("Offline tutor server unavailable (%s); using the local topic helper." % error)
		_show_local_tutor_reply(question)


func _on_question_submitted(_submitted_text: String) -> void:
	_ask_angel()


func _on_tutor_response(
	result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray
) -> void:
	_tutor_request_pending = false
	if result != HTTPRequest.RESULT_SUCCESS or response_code < 200 or response_code >= 300:
		push_warning("Offline tutor returned request result %d / HTTP %d." % [result, response_code])
		_show_local_tutor_reply(_pending_tutor_question)
		return
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if not (parsed is Dictionary):
		push_error("Offline tutor returned malformed JSON.")
		_tutor_status.text = "Angel could not read that reply. Please try asking another way."
		return
	var choices: Variant = (parsed as Dictionary).get("choices", [])
	if not (choices is Array) or (choices as Array).is_empty():
		push_error("Offline tutor response has no choices.")
		_tutor_status.text = "Angel could not find a reply. Please try again."
		return
	var first_choice: Variant = (choices as Array)[0]
	if not (first_choice is Dictionary):
		push_error("Offline tutor response choice is malformed.")
		_tutor_status.text = "Angel could not read that reply."
		return
	var message: Variant = (first_choice as Dictionary).get("message", {})
	if not (message is Dictionary):
		push_error("Offline tutor response message is malformed.")
		_tutor_status.text = "Angel could not read that reply."
		return
	var answer := String((message as Dictionary).get("content", "")).strip_edges()
	if answer.is_empty():
		push_error("Offline tutor returned an empty answer.")
		_tutor_status.text = "Angel did not receive an answer. Please try again."
		return
	_tutor_status.text = answer
	_angel_speech.text = answer
	_voice.speak(answer)
	_angel.call("set_mood", "thinking")


func _show_local_tutor_reply(question: String) -> void:
	var normalized := question.to_lower()
	var reply := "Let’s look at our examples together: a rational number can be written as p/q, with integers p and q and q not equal to zero."
	if normalized.contains("zero") or normalized.contains("denominator") or normalized.contains("q = 0"):
		reply = "The denominator q cannot be zero because division by zero is undefined. The numerator may be zero, as in 0/5."
	elif normalized.contains("repeat") or normalized.contains("recurring") or normalized.contains("0.333"):
		reply = "A repeating decimal can be rational. For example, 0.333… repeats and equals 1/3."
	elif normalized.contains("0.25") or normalized.contains("terminat") or normalized.contains("decimal"):
		reply = "0.25 is rational: its decimal terminates, and 0.25 = 1/4."
	_tutor_status.text = reply + " (Angel's offline lesson helper)"
	_angel_speech.text = _tutor_status.text
	_voice.speak(_tutor_status.text)
	_angel.call("set_mood", "thinking")


func _build_tutor_context(data: Dictionary) -> String:
	var lines := PackedStringArray()
	lines.append("Topic: " + str(data.get("title", "")))
	var facts: Variant = data.get("verified_facts", [])
	if facts is Array:
		for fact: Variant in facts:
			if fact is String:
				lines.append("- " + fact)
	var objectives: Variant = data.get("learning_objectives", [])
	if objectives is Array:
		for objective: Variant in objectives:
			if objective is String:
				lines.append("- Objective: " + objective)
	var source_pages: Variant = data.get("source_pages", [])
	if source_pages is Array:
		for source: Variant in source_pages:
			if source is Dictionary:
				lines.append("- Reference: PCTB Mathematics-9, printed page %s, %s."
					% [str((source as Dictionary).get("printed_page", "?")),
					str((source as Dictionary).get("sections", ""))])
	return "\n".join(lines)


func _make_label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _make_button(text: String, color: Color) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 46)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", INK)
	button.add_theme_stylebox_override("normal", _panel_style(color))
	button.add_theme_stylebox_override("hover", _panel_style(color.lightened(0.06)))
	button.add_theme_stylebox_override("pressed", _panel_style(color.darkened(0.06)))
	return button


func _panel_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(18)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	style.shadow_color = Color("#33244038")
	style.shadow_size = 5
	style.shadow_offset = Vector2(0, 2)
	return style


func _clear_children(parent: Node) -> void:
	for child: Node in parent.get_children():
		child.queue_free()


func _return_to_menu() -> void:
	_voice.stop()
	var error := get_tree().change_scene_to_file(MENU_SCENE)
	if error != OK:
		push_error("Rational Numbers lesson could not return to menu (%d)." % error)
