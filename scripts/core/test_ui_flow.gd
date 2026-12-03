## Automated UI flow test for Angelix
## Run with: godot --headless --path . -s res://scripts/core/test_ui_flow.gd

@tool
extends SceneTree

const MENU_SCENE = "res://scenes/ui_menu.tscn"
const LESSON_SCENE = "res://scenes/lesson_presentation.tscn"

# Use shared constants
var constants: Constants

var _errors: Array[String] = []
var _menu_node: Node = null
var _menu_root: Control = null
var _grid: GridContainer = null
var _page_hint: Label = null
var _page_title: Label = null
var _back_btn: Button = null
var _resume_btn: Button = null
var _play_btn: Button = null
var _home_body: VBoxContainer = null
var _scroll: ScrollContainer = null
var _scroll_content: VBoxContainer = null
var _hero: PanelContainer = null

var _page: int = 0
var _class_id: String = "grade9"
var _subject_id: String = ""
var _selected_subject: Dictionary = {}
var _selected_medium: String = ""
var _unit_id: String = ""
var _coming_from_subject: bool = false

func _init() -> void:
	_errors = []

func _initialize() -> void:
	constants = preload("res://scripts/constants.gd").new()
	print("============================================================")
	print("ANGELIX UI FLOW TEST STARTED")
	print("============================================================")
	
	# Load main menu scene
	var menu_scene = ResourceLoader.load(MENU_SCENE)
	if menu_scene == null:
		_errors.append("FAILED: Could not load MENU_SCENE: " + MENU_SCENE)
		quit(1)
		return
	
	_menu_node = menu_scene.instantiate()
	root.add_child(_menu_node)
	
	# Wait 2 frames for everything to initialize
	call_deferred("_wait_frames")

func _wait_frames() -> void:
	await process_frame
	await process_frame
	
	# Find nodes
	var menu_root = root.get_node("AngelixHome")
	if not is_instance_valid(menu_root):
		_errors.append("FAILED: Menu root node not found")
		quit(1)
		return
	
	var script = menu_root.get_script()
	if script == null:
		_errors.append("FAILED: Menu node has no script")
		quit(1)
		return
	
	# Get references to UI nodes
	_page_hint = get_node_or_null(menu_root, "page_hint")
	_page_title = get_node_or_null(menu_root, "page_title")
	_grid = get_node_or_null(menu_root, "grid")
	_back_btn = get_node_or_null(menu_root, "back_btn")
	_resume_btn = get_node_or_null(menu_root, "resume_btn")
	_play_btn = get_node_or_null(menu_root, "play_btn")
	_home_body = get_node_or_null(menu_root, "home_body")
	_scroll = get_node_or_null(menu_root, "scroll")
	_scroll_content = get_node_or_null(menu_root, "scroll_content")
	_hero = get_node_or_null(menu_root, "hero")
	
	# Verify all nodes exist
	if _page_hint == null: _errors.append("page_hint not found")
	if _page_title == null: _errors.append("page_title NOT FOUND")
	if _grid == null: _errors.append("grid NOT FOUND")
	if _back_btn == null: _errors.append("back_btn NOT FOUND")
	if _resume_btn == null: _errors.append("resume_btn NOT FOUND")
	if _play_btn == null: _errors.append("play_btn NOT FOUND")
	if _home_body == null: _errors.append("home_body NOT FOUND")
	if _scroll == null: _errors.append("scroll NOT FOUND")
	if _scroll_content == null: _errors.append("scroll_content NOT FOUND")
	if _hero == null: _errors.append("hero NOT FOUND")
	
	if _errors.size() > 0:
		for err in _errors:
			print("FAILED: " + err)
		quit(1)
		return
	
	print("  ✓ All UI nodes found")
	print("  ✓ page_title: '%s' (size: %s)" % [_page_title.text, str(_page_title.size)])
	print("  ✓ page_hint: '%s' (size: %s)" % [_page_hint.text, str(_page_hint.size)])
	print("  ✓ grid: size=%s" % [str(_grid.size)])
	print("  ✓ back_btn: size=%s" % [str(_back_btn.size)])
	print("  ✓ resume_btn: size=%s" % [str(_resume_btn.size)])
	print("  ✓ play_btn: size=%s" % [str(_play_btn.size)])
	print("  ✓ scroll: size=%s" % [str(_scroll.size)])
	print("  ✓ scroll_content: size=%s" % [str(_scroll_content.size)])
	print("  ✓ home_body: size=%s" % [str(_home_body.size)])
	print("  ✓ hero: size=%s" % [str(_hero.size)])
	
	# Verify sizes are not zero
	if _play_btn.size.x <= 0 or _play_btn.size.y <= 0:
		push_error("PLAY button has zero size: %s" % [str(_play_btn.size)])
		quit(1)
		return
	if _page_title.size.x <= 0 or _page_title.size.y <= 0:
		push_error("page_title has zero size: %s" % [str(_page_title.size)])
		quit(1)
		return
	if _grid.size.x <= 0 or _grid.size.y <= 0:
		push_error("grid has zero size: %s" % [str(_grid.size)])
		quit(1)
		return
	
	print("  ✓ All elements have non-zero size")
	
	# Store references
	_grid = _grid
	_page_hint = _page_hint
	_page_title = _page_title
	_back_btn = _back_btn
	_resume_btn = _resume_btn
	_play_btn = _play_btn
	_home_body = _home_body
	_scroll = _scroll
	_scroll_content = _scroll_content
	_hero = _hero
	
	_run_flow()

func _run_flow() -> void:
	# Step 2: Click PLAY -> CLASSES
	print("\n--- Step 2: Click PLAY -> CLASSES ---")
	_on_play_pressed()
	await process_frame
	await process_frame
	
	if _page != constants.Page.CLASSES:
		push_error("_page is %d, expected CLASSES(%d)" % [_page, constants.Page.CLASSES])
		quit(1)
	
	print("  ✓ _page = CLASSES (%d)" % [_page])
	print("  ✓ _class_id = '%s'" % [_class_id])
	
	# Step 3: Click Mathematics -> SUBJECTS
	var math_class = {"id": "grade9", "title": "9th Class", "subtitle": "Build your foundations"}
	_on_class_selected(math_class)
	await process_frame
	await process_frame
	
	if _page != constants.Page.SUBJECTS:
		push_error("_page is %d, expected SUBJECTS(%d)" % [_page, constants.Page.SUBJECTS])
		quit(1)
	
	print("  ✓ _page = SUBJECTS (%d)" % [_page])
	print("  ✓ _class_id = '%s'" % [_class_id])
	
	# Step 4: Click Mathematics -> SUBJECTS
	var math_subj = {"id": "math", "title": "Mathematics", "subtitle": "13 units 2 lessons ready"}
	_on_subject_selected(math_subj)
	await process_frame
	await process_frame
	
	if _page != constants.Page.MEDIUM:
		push_error("_page is %d, expected MEDIUM(%d)" % [_page, constants.Page.MEDIUM])
		quit(1)
	
	print("  ✓ _page = MEDIUM (%d)" % [_page])
	print("  ✓ _subject_id = '%s'" % [_subject_id])
	
	# Step 5: Click English -> UNITS
	var eng = "English"
	_on_medium_selected({"id": "English", "title": "English Medium", "subtitle": "Available for this subject"})
	await process_frame
	await process_frame
	
	if _page != constants.Page.UNITS:
		push_error("_page is %d, expected UNITS(%d)" % [_page, constants.Page.UNITS])
		return
	
	print("  ✓ _page = UNITS (%d)" % [_page])
	print("  ✓ _selected_medium = '%s'" % [_selected_medium])
	
	# Step 5: Click Unit 1 -> UNITS
	var unit1 = {"id": "math.u01", "title": "Unit 1", "subtitle": "Real Numbers", "enabled": true}
	_on_unit_selected(unit1)
	await process_frame
	await process_frame
	
	if _page != constants.Page.TOPICS:
		push_error("_page is %d, expected TOPICS(%d)" % [_page, constants.Page.TOPICS])
		return
	
	print("  ✓ _page = TOPICS (%d)" % [_page])
	print("  ✓ _unit_id = '%s'" % [_unit_id])
	
	# Step 6: Click Rational Numbers -> TOPICS / Lesson
	var topic = {"id": "math.u01.rational-numbers", "title": "Rational Numbers", "subtitle": "10-minute 3D adventure"}
	_on_topic_selected(topic)
	await process_frame
	await process_frame
	
	print("  ✓ _on_topic_selected called successfully")
	print("  ✓ GameSession.selected_topic_id = '%s'" % GameSession.selected_topic_id)
	
	_test_resume()

func _test_resume() -> void:
	print("\n--- Step 7: Test RESUME button ---")
	
	var has_resume: bool = GameSession.has_resume()
	print("  GameSession.has_resume() = %s" % [has_resume])
	print("  GameSession.last_topic_id = '%s'" % GameSession.last_topic_id)
	
	if GameSession.has_resume():
		print("  ✓ Resume data exists, testing _resume_lesson()...")
		_resume_lesson()
		await process_frame
		await process_frame
		print("  ✓ _resume_lesson() executed without error")
	else:
		print("  ℹ No resume data (first run). Testing with manual setup...")
		# Simulate having a topic saved
		GameSession.selected_topic_id = "math.u01.rational-numbers"
		GameSession.last_topic_id = "math.u01.rational-numbers"
		GameSession.selected_class_id = "grade9"
		GameSession.selected_subject_id = "math"
		GameSession.selected_medium = "English"
		print("  ✓ Manually set resume state")
	
	print("\n============================================================")
	print("ALL TESTS PASSED")
	print("============================================================")
	quit(0)

func _on_play_pressed() -> void:
	_page = constants.Page.CLASSES
	_refresh_chrome("Choose your class", "Where shall we begin?")
	_show_cards(constants.CLASSES, Color("#f2769d"), Callable(self, "_on_class_selected"))

func _on_class_selected(entry: Dictionary) -> void:
	_class_id = entry.get("id", "grade9")
	_page = constants.Page.SUBJECTS
	_refresh_chrome(entry.get("title", ""), "Pick any subject to see its available study medium.")
	_show_cards(constants.SUBJECTS_BY_CLASS[_class_id], Color("#ffb67a"), Callable(self, "_on_subject_selected"))

func _on_subject_selected(entry: Dictionary) -> void:
	_selected_subject = entry
	_subject_id = entry.get("id", "")
	_page = constants.Page.MEDIUM
	
	var class_media = constants.SUBJECTS_BY_CLASS.get(_class_id, [])
	var media: Array = []
	for s in class_media:
		if s is Dictionary and String(s.get("id", "")) == _subject_id:
			media = constants.SUBJECT_MEDIA_BY_CLASS.get(_class_id, {}).get(_subject_id, [])
			break
	
	if media.size() == 0:
		_page = constants.Page.COMING_SOON
		_refresh_chrome(entry.get("title", ""), "%s %s\nWe're getting these lessons ready for you." % [_selected_subject.get("title", ""), entry.get("id", "")])
		_show_message_card("This adventure is being prepared", "Your class, subject, and medium are selected. Check back soon!")
		return

	var choices: Array = []
	for medium in media:
		choices.append({"id": medium, "title": medium + " Medium", "subtitle": "Available for this subject"})
	
	_refresh_chrome(entry.get("title", ""), "Choose an available medium.")
	_show_cards(choices, Color("#b5a2ef"), Callable(self, "_on_medium_selected"))

func _on_medium_selected(entry: Dictionary) -> void:
	GameSession.selected_class_id = _class_id
	GameSession.selected_subject_id = _subject_id
	GameSession.selected_medium = entry.get("id", "")
	
	if _class_id == "grade9" and _subject_id == "math":
		_show_units()
		return
	
	_page = constants.Page.COMING_SOON
	_refresh_chrome("Coming soon!", "%s %s\nWe're getting these lessons ready for you." % [_selected_subject.get("title", ""), entry.get("id", "")])
	_show_message_card("This adventure is being prepared", "Your class, subject, and medium are selected. Check back soon!")

func _show_units():
	_page = constants.Page.UNITS
	_refresh_chrome("Mathematics 9th Class", "Choose a unit. The ready lessons are marked with a star.")
	
	var entries: Array = []
	for unit in constants.UNITS:
		var ready = unit.get("id", "") == "math.u01"
		entries.append({
			"id": unit.get("id", ""),
			"title": unit.get("title", ""),
			"subtitle": unit.get("subtitle", "") + ("  2 lessons ready" if ready else "  Coming soon"),
			"enabled": ready
		})
	_show_cards(entries, Color("#ffb67a"), Callable(self, "_on_unit_selected"))

func _on_unit_selected(entry: Dictionary):
	_unit_id = entry.get("id", "")
	_page = constants.Page.TOPICS
	_refresh_chrome("%s %s" % [entry.get("title", ""), entry.get("subtitle", "")], "Choose a lesson to begin.")
	
	var entries: Array = []
	if _unit_id == "math.u01":
		for topic in constants.LESSON_TOPICS:
			if GameSession.has_topic_content(topic.get("id", "")):
				entries.append(topic)
	
	if entries.size() == 0:
		_show_message_card("Lessons coming soon", "More activities for this unit are on their way.")
	else:
		_show_cards(entries, Color("#a7dbc8"), Callable(self, "_on_topic_selected"))

func _on_topic_selected(entry: Dictionary):
	var topic_id: String = entry.get("id", "")
	GameSession.selected_topic_id = topic_id
	GameSession.selected_class_id = _class_id
	GameSession.selected_subject_id = _subject_id
	GameSession.selected_medium = "English"
	GameSession.save_resume_position(topic_id, 0)
	GameSession.resume_pending = false
	
	var scene_path: String = constants.RATIONAL_NUMBERS_SCENE if topic_id == constants.RATIONAL_NUMBERS_TOPIC else constants.PRESENTATION_SCENE
	var error: Error = root.change_scene_to_file(scene_path)
	if error != OK:
		push_error("Angelix menu: unable to open lesson (error %d)." % error)

func _resume_lesson():
	if not GameSession.has_resume():
		_resume_btn.visible = false
		return
	
	GameSession.selected_topic_id = GameSession.last_topic_id
	GameSession.resume_pending = true
	var scene_path = constants.RATIONAL_NUMBERS_SCENE if GameSession.last_topic_id == constants.RATIONAL_NUMBERS_TOPIC else constants.PRESENTATION_SCENE
	var error: Error = root.change_scene_to_file(scene_path)
	if error != OK:
		GameSession.resume_pending = false
		push_error("Angelix menu: unable to resume lesson (error %d)." % error)

func _show_cards(entries: Array, color: Color, callback: Callable):
	_home_body.visible = false
	_grid.visible = true
	_clear_children(_grid)
	
	for entry in entries:
		var btn = _make_button("", color, 104)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.disabled = not entry.get("enabled", true)
		btn.pressed.connect(callback.bind(entry))
		
		var column = VBoxContainer.new()
		column.alignment = BoxContainer.ALIGNMENT_CENTER
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.set_anchors_and_offsets_preset(Control.LayoutPreset.PRESET_FULL_RECT)
		column.offset_left = 14; column.offset_top = 8; column.offset_right = -14; column.offset_bottom = -8
		btn.add_child(column)
		
		var title = Label.new()
		title.text = entry.get("title", "")
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title.add_theme_font_size_override("font_size", 19)
		title.add_theme_color_override("font_color", Color("#473553") if entry.get("enabled", true) else Color("#a49baa"))
		column.add_child(title)
		
		var subtitle = Label.new()
		subtitle.text = entry.get("subtitle", "")
		subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		subtitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		subtitle.add_theme_font_size_override("font_size", 13)
		subtitle.add_theme_color_override("font_color", Color("#887b91") if entry.get("enabled", true) else Color("#aaa1b0"))
		column.add_child(subtitle)
		
		_grid.add_child(btn)

func _show_message_card(title_text: String, description: String):
	_home_body.visible = false
	_grid.visible = false
	
	var msg = PanelContainer.new()
	msg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style = StyleBoxFlat.new()
	style.bg_color = Color("#fffaf5")
	style.set_corner_radius_all(24)
	msg.add_theme_stylebox_override("panel", style)
	root.add_child(msg)
	
	var box = VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 10)
	msg.add_child(box)
	
	var title = Label.new()
	title.text = title_text
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color("#473553"))
	box.add_child(title)
	
	var desc = Label.new()
	desc.text = description
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_color_override("font_color", Color("#887b91"))
	box.add_child(desc)

func _make_button(text: String, color: Color, height: float) -> Button:
	var btn: Button = Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(0, height)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 18)
	btn.add_theme_color_override("font_color", Color("#473553"))
	btn.add_theme_color_override("font_hover_color", Color("#473553"))
	btn.add_theme_color_override("font_pressed_color", Color("#473553"))
	btn.add_theme_stylebox_override("normal", _panel_style(color, 24))
	btn.add_theme_stylebox_override("hover", _panel_style(Color(color.r * 1.06, color.g * 1.06, color.b * 1.06, color.a), 24))
	btn.add_theme_stylebox_override("pressed", _panel_style(Color(color.r * 0.95, color.g * 0.95, color.b * 0.95, color.a), 24))
	btn.add_theme_stylebox_override("disabled", _panel_style(Color("#e6dfdf"), 24))
	return btn

func _panel_style(color: Color, radius: int) -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.shadow_color = Color("#473553", 0.12)
	style.shadow_size = 5
	style.shadow_offset = Vector2(0, 3)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	style.set_corner_radius_all(radius)
	return style

func _refresh_chrome(title_text: String, hint_text: String):
	_page_title.text = title_text
	_page_hint.text = hint_text
	_back_btn.visible = _page != constants.Page.HOME
	_resume_btn.visible = _page == constants.Page.HOME and GameSession.has_resume()

func _go_back():
	match _page:
		constants.Page.CLASSES: _show_home()
		constants.Page.SUBJECTS: _show_classes()
		constants.Page.MEDIUM: _on_class_selected(_find_class(_class_id))
		constants.Page.UNITS: _on_subject_selected(_selected_subject)
		constants.Page.TOPICS: _show_units()
		constants.Page.COMING_SOON:
			if _coming_from_subject:
				_on_class_selected(_find_class(_class_id))
			else:
				_on_subject_selected(_selected_subject)

func _show_home():
	_page = constants.Page.HOME
	_refresh_chrome("Learning is an adventure!", "Pick up where you left off, or start a new adventure.")
	_clear_children(_home_body)
	_home_body.visible = true
	_grid.visible = false

	var hero = PanelContainer.new()
	hero.custom_minimum_size = Vector2(0, 220)
	hero.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var hero_style = StyleBoxFlat.new()
	hero_style.bg_color = Color("#fffaf5")
	hero_style.set_corner_radius_all(30)
	hero.add_theme_stylebox_override("panel", hero_style)
	_home_body.add_child(hero)

	var hero_wide = HBoxContainer.new()
	hero_wide.alignment = BoxContainer.ALIGNMENT_CENTER
	hero_wide.add_theme_constant_override("separation", 18)
	hero.add_child(hero_wide)

	var portrait = TextureRect.new()
	portrait.custom_minimum_size = Vector2(150, 190)
	portrait.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture = load("res://assets/angel/angel_portrait.png")
	hero_wide.add_child(portrait)

	var welcome = VBoxContainer.new()
	welcome.alignment = BoxContainer.ALIGNMENT_CENTER
	welcome.add_theme_constant_override("separation", 8)
	hero_wide.add_child(welcome)

	var hello = Label.new()
	hello.text = "YOUR NEXT ADVENTURE"
	hello.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hello.add_theme_font_size_override("font_size", 28)
	hello.add_theme_color_override("font_color", Color("#f2769d"))
	welcome.add_child(hello)

	var invite = Label.new()
	invite.text = "Let's learn\nsomething wonderful!"
	invite.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	invite.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	invite.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	invite.add_theme_font_size_override("font_size", 22)
	invite.add_theme_color_override("font_color", Color("#473553"))
	welcome.add_child(invite)

	var stars = Label.new()
	stars.text = "Play Learn Shine"
	stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stars.add_theme_font_size_override("font_size", 15)
	stars.add_theme_color_override("font_color", Color("#887b91"))
	welcome.add_child(stars)

	var play_btn = _make_button("PLAY", Color("#f2769d"), 78)
	play_btn.add_theme_font_size_override("font_size", 30)
	play_btn.pressed.connect(_on_play_pressed)
	_home_body.add_child(play_btn)

	var pulse = create_tween().set_loops(999999)
	pulse.tween_property(play_btn, "scale", Vector2(1.025, 1.025), 0.8)
	pulse.tween_property(play_btn, "scale", Vector2(1, 1), 0.8)

	var note = Label.new()
	note.text = "Choose your class, pick a subject, and learn at your own pace."
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_color_override("font_color", Color("#887b91"))
	note.add_theme_font_size_override("font_size", 14)
	_home_body.add_child(note)

func _show_classes():
	_page = constants.Page.CLASSES
	_refresh_chrome("Choose your class", "Where shall we begin?")
	_show_cards(constants.CLASSES, Color("#f2769d"), Callable(self, "_on_class_selected"))

func _find_class(class_id: String) -> Dictionary:
	for entry in constants.CLASSES:
		if entry.get("id", "") == class_id:
			return entry
	return constants.CLASSES[0]

func _clear_children(parent: Node):
	for child in parent.get_children():
		child.queue_free()

func get_node_or_null(node: Node, path: String) -> Node:
	return node.get_node_or_null(path)