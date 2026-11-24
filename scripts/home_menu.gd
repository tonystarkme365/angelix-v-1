extends Control
## Casual 2D entry flow for Angelix: home -> class -> subject -> medium -> lessons.

const PRESENTATION_SCENE := "res://scenes/lesson_presentation.tscn"
const RATIONAL_NUMBERS_SCENE := "res://scenes/lessons/rational_numbers_3d.tscn"
const RATIONAL_NUMBERS_TOPIC := "math.u01.rational-numbers"
const LESSON_TOPICS := [
	{"id": RATIONAL_NUMBERS_TOPIC, "title": "Rational Numbers",
		"subtitle": "10-minute 3D adventure"},
	{"id": "math.u01.real-numbers", "title": "Introduction to Real Numbers",
		"subtitle": "Unit 1 • Section 1.1"},
	{"id": "math.u01.real-numbers.rational-irrational-combination",
		"title": "Rational & Irrational Numbers",
		"subtitle": "Unit 1 • Practice lesson"},
]

const CLASSES := [
	{"id": "grade9", "title": "9th Class", "subtitle": "Build your foundations"},
	{"id": "grade10", "title": "10th Class", "subtitle": "Level up your learning"},
	{"id": "first_year", "title": "1st Year", "subtitle": "Choose your next adventure"},
]

const SUBJECTS_BY_CLASS := {
	"grade9": [
		{"id": "math", "title": "Mathematics", "subtitle": "13 units • 2 lessons ready"},
		{"id": "physics", "title": "Physics", "subtitle": "Coming soon"},
		{"id": "chemistry", "title": "Chemistry", "subtitle": "Coming soon"},
		{"id": "biology", "title": "Biology", "subtitle": "Coming soon"},
		{"id": "computer-science", "title": "Computer Science", "subtitle": "Coming soon"},
		{"id": "english", "title": "English", "subtitle": "Coming soon"},
		{"id": "urdu", "title": "Urdu", "subtitle": "Coming soon"},
		{"id": "islamiat", "title": "Islamiat", "subtitle": "Coming soon"},
		{"id": "pak-studies", "title": "Pakistan Studies", "subtitle": "Coming soon"},
	],
	"grade10": [
		{"id": "math", "title": "Mathematics", "subtitle": "Coming soon"},
		{"id": "physics", "title": "Physics", "subtitle": "Coming soon"},
		{"id": "chemistry", "title": "Chemistry", "subtitle": "Coming soon"},
		{"id": "biology", "title": "Biology", "subtitle": "Coming soon"},
		{"id": "computer-science", "title": "Computer Science", "subtitle": "Coming soon"},
		{"id": "english", "title": "English", "subtitle": "Coming soon"},
		{"id": "urdu", "title": "Urdu", "subtitle": "Coming soon"},
		{"id": "islamiat", "title": "Islamiat", "subtitle": "Coming soon"},
		{"id": "pak-studies", "title": "Pakistan Studies", "subtitle": "Coming soon"},
	],
	"first_year": [
		{"id": "math", "title": "Mathematics", "subtitle": "Coming soon"},
		{"id": "physics", "title": "Physics", "subtitle": "Coming soon"},
		{"id": "chemistry", "title": "Chemistry", "subtitle": "Coming soon"},
		{"id": "biology", "title": "Biology", "subtitle": "Coming soon"},
		{"id": "computer-science", "title": "Computer Science", "subtitle": "Coming soon"},
		{"id": "statistics", "title": "Statistics", "subtitle": "Coming soon"},
		{"id": "economics", "title": "Economics", "subtitle": "Coming soon"},
		{"id": "accounting", "title": "Accounting", "subtitle": "Coming soon"},
		{"id": "commerce", "title": "Principles of Commerce", "subtitle": "Coming soon"},
		{"id": "education", "title": "Education", "subtitle": "Coming soon"},
		{"id": "civics", "title": "Civics", "subtitle": "Coming soon"},
		{"id": "psychology", "title": "Psychology", "subtitle": "Coming soon"},
		{"id": "english", "title": "English", "subtitle": "Coming soon"},
		{"id": "urdu", "title": "Urdu", "subtitle": "Coming soon"},
		{"id": "islamiat", "title": "Islamiat", "subtitle": "Coming soon"},
	],
}

const SUBJECT_MEDIA_BY_CLASS := {
	# Only show a medium after matching lesson content exists in that edition.
	# The current topic JSON is English with conversational Roman Urdu.
	"grade9": {"math": ["English"]},
}

const UNITS := [
	{"id": "math.u01", "title": "Unit 1", "subtitle": "Real Numbers"},
	{"id": "math.u02", "title": "Unit 2", "subtitle": "Logarithms"},
	{"id": "math.u03", "title": "Unit 3", "subtitle": "Sets and Functions"},
	{"id": "math.u04", "title": "Unit 4", "subtitle": "Factorization and Algebra"},
	{"id": "math.u05", "title": "Unit 5", "subtitle": "Linear Equations"},
	{"id": "math.u06", "title": "Unit 6", "subtitle": "Trigonometry"},
	{"id": "math.u07", "title": "Unit 7", "subtitle": "Coordinate Geometry"},
	{"id": "math.u08", "title": "Unit 8", "subtitle": "Logic"},
	{"id": "math.u09", "title": "Unit 9", "subtitle": "Similar Figures"},
	{"id": "math.u10", "title": "Unit 10", "subtitle": "Graphs of Functions"},
	{"id": "math.u11", "title": "Unit 11", "subtitle": "Loci and Construction"},
	{"id": "math.u12", "title": "Unit 12", "subtitle": "Information Handling"},
	{"id": "math.u13", "title": "Unit 13", "subtitle": "Probability"},
]

const PAGE_BG := Color("#fff3e8")
const INK := Color("#473553")
const MUTED := Color("#887b91")
const PINK := Color("#f2769d")
const PEACH := Color("#ffb67a")
const LAVENDER := Color("#b5a2ef")
const MINT := Color("#a7dbc8")

enum Page { HOME, CLASSES, SUBJECTS, MEDIUM, UNITS, TOPICS, COMING_SOON }

var _page := Page.HOME
var _class_id := "grade9"
var _subject_id := ""
var _unit_id := ""
var _selected_subject: Dictionary = {}
var _coming_from_subject_selection := false
var _page_title: Label
var _page_hint: Label
var _cards: GridContainer
var _back: Button
var _resume: Button
var _home_body: VBoxContainer
var _scroll: ScrollContainer
var _scroll_content: VBoxContainer
var _message_panel: PanelContainer
var _play_button: Button
var _hero_panel: PanelContainer
var _hero_variants: VBoxContainer
var _hero_wide: HBoxContainer
var _hero_narrow: VBoxContainer
var _hero_portrait: TextureRect
var _welcome_text: VBoxContainer


class DecorativeLayer extends Control:
	func _draw() -> void:
		var bounds := size
		for bubble: Dictionary in [
			{"at": Vector2(0.08, 0.18), "radius": 17.0, "color": Color("#ffd6df")},
			{"at": Vector2(0.91, 0.21), "radius": 24.0, "color": Color("#d6edff")},
			{"at": Vector2(0.08, 0.78), "radius": 24.0, "color": Color("#d8f1df")},
			{"at": Vector2(0.92, 0.73), "radius": 15.0, "color": Color("#ffe4b9")},
			{"at": Vector2(0.76, 0.12), "radius": 8.0, "color": Color("#e6d9ff")},
		]:
			draw_circle(bounds * bubble["at"], float(bubble["radius"]), bubble["color"])
		for star: Dictionary in [
			{"at": Vector2(0.19, 0.12), "radius": 11.0, "color": Color("#ffc85e")},
			{"at": Vector2(0.84, 0.39), "radius": 9.0, "color": Color("#f59ab6")},
			{"at": Vector2(0.18, 0.56), "radius": 8.0, "color": Color("#a6d9c4")},
			{"at": Vector2(0.79, 0.86), "radius": 12.0, "color": Color("#b7a5ed")},
		]:
			var center: Vector2 = bounds * star["at"]
			var radius: float = star["radius"]
			var points := PackedVector2Array()
			for i in range(10):
				var angle := -PI / 2.0 + TAU * float(i) / 10.0
				var r := radius if i % 2 == 0 else radius * 0.42
				points.append(center + Vector2(cos(angle), sin(angle)) * r)
			draw_colored_polygon(points, star["color"])


func _ready() -> void:
	_build_ui()
	_show_home()
	get_viewport().size_changed.connect(_update_responsive_layout)
	_update_responsive_layout()


func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = PAGE_BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var decorations := DecorativeLayer.new()
	decorations.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	decorations.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(decorations)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_bottom", 16)
	add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	margin.add_child(layout)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	layout.add_child(top)
	_back = _make_button("‹  Back", LAVENDER, 46)
	_back.custom_minimum_size.x = 96
	_back.pressed.connect(_go_back)
	top.add_child(_back)

	var brand := Label.new()
	brand.text = "ANGELIX"
	brand.add_theme_font_size_override("font_size", 28)
	brand.add_theme_color_override("font_color", INK)
	brand.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top.add_child(brand)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	_resume = _make_button("RESUME  ↗", MINT, 46)
	_resume.custom_minimum_size.x = 118
	_resume.pressed.connect(_resume_lesson)
	top.add_child(_resume)

	_page_title = Label.new()
	_page_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_page_title.add_theme_font_size_override("font_size", 26)
	_page_title.add_theme_color_override("font_color", INK)
	layout.add_child(_page_title)
	_page_hint = Label.new()
	_page_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_page_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_page_hint.add_theme_font_size_override("font_size", 15)
	_page_hint.add_theme_color_override("font_color", MUTED)
	layout.add_child(_page_hint)

	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layout.add_child(_scroll)
	_scroll_content = VBoxContainer.new()
	_scroll_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll_content.add_theme_constant_override("separation", 12)
	_scroll.add_child(_scroll_content)

	_home_body = VBoxContainer.new()
	_home_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_home_body.add_theme_constant_override("separation", 14)
	_scroll_content.add_child(_home_body)

	_cards = GridContainer.new()
	_cards.columns = 2
	_cards.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cards.add_theme_constant_override("h_separation", 12)
	_cards.add_theme_constant_override("v_separation", 12)
	_scroll_content.add_child(_cards)

	_message_panel = PanelContainer.new()
	_message_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_message_panel.add_theme_stylebox_override("panel", _panel_style(Color("#fffaf5"), 24))
	_scroll_content.add_child(_message_panel)


func _show_home() -> void:
	_page = Page.HOME
	_refresh_chrome("Learning is an adventure!", "Pick up where you left off, or start a new adventure.")
	_clear_children(_home_body)
	_home_body.visible = true
	_cards.visible = false
	_message_panel.visible = false

	_hero_panel = PanelContainer.new()
	_hero_panel.custom_minimum_size.y = 220
	_hero_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hero_panel.add_theme_stylebox_override("panel", _panel_style(Color("#fffaf5"), 30))
	_home_body.add_child(_hero_panel)
	_hero_variants = VBoxContainer.new()
	_hero_variants.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hero_variants.add_theme_constant_override("separation", 0)
	_hero_panel.add_child(_hero_variants)
	_hero_wide = HBoxContainer.new()
	_hero_wide.alignment = BoxContainer.ALIGNMENT_CENTER
	_hero_wide.add_theme_constant_override("separation", 18)
	_hero_variants.add_child(_hero_wide)
	_hero_narrow = VBoxContainer.new()
	_hero_narrow.alignment = BoxContainer.ALIGNMENT_CENTER
	_hero_narrow.add_theme_constant_override("separation", 4)
	_hero_variants.add_child(_hero_narrow)
	_hero_portrait = TextureRect.new()
	_hero_portrait.custom_minimum_size = Vector2(150, 190)
	_hero_portrait.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	_hero_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_hero_portrait.texture = load("res://assets/angel/angel_portrait.png")
	_hero_wide.add_child(_hero_portrait)
	_welcome_text = VBoxContainer.new()
	_welcome_text.alignment = BoxContainer.ALIGNMENT_CENTER
	_welcome_text.add_theme_constant_override("separation", 8)
	_welcome_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hero_wide.add_child(_welcome_text)
	var hello := Label.new()
	hello.text = "YOUR NEXT ADVENTURE"
	hello.add_theme_font_size_override("font_size", 28)
	hello.add_theme_color_override("font_color", PINK)
	_welcome_text.add_child(hello)
	var invitation := Label.new()
	invitation.text = "Let’s learn\nsomething wonderful!"
	invitation.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	invitation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	invitation.add_theme_font_size_override("font_size", 22)
	invitation.add_theme_color_override("font_color", INK)
	_welcome_text.add_child(invitation)
	var star_line := Label.new()
	star_line.text = "★  Play • Learn • Shine  ★"
	star_line.add_theme_font_size_override("font_size", 15)
	star_line.add_theme_color_override("font_color", MUTED)
	_welcome_text.add_child(star_line)
	var narrow_portrait := TextureRect.new()
	narrow_portrait.custom_minimum_size = Vector2(102, 112)
	narrow_portrait.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	narrow_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	narrow_portrait.texture = _hero_portrait.texture
	_hero_narrow.add_child(narrow_portrait)
	for line: String in ["YOUR NEXT ADVENTURE", "Let’s learn something wonderful!", "★  Play • Learn • Shine  ★"]:
		var narrow_label := Label.new()
		narrow_label.text = line
		narrow_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		narrow_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		narrow_label.add_theme_color_override("font_color", INK)
		narrow_label.add_theme_font_size_override("font_size", 20 if line != "★  Play • Learn • Shine  ★" else 14)
		_hero_narrow.add_child(narrow_label)

	_play_button = _make_button("▶   PLAY", PINK, 78)
	_play_button.add_theme_font_size_override("font_size", 30)
	_play_button.pressed.connect(_show_classes)
	_home_body.add_child(_play_button)
	var pulse := create_tween().set_loops()
	pulse.tween_property(_play_button, "scale", Vector2(1.025, 1.025), 0.8)
	pulse.tween_property(_play_button, "scale", Vector2.ONE, 0.8)
	var note := Label.new()
	note.text = "Choose your class, pick a subject, and learn at your own pace."
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_color_override("font_color", MUTED)
	note.add_theme_font_size_override("font_size", 14)
	_home_body.add_child(note)


func _show_classes() -> void:
	_page = Page.CLASSES
	_refresh_chrome("Choose your class", "Where shall we begin?")
	_show_cards(CLASSES, PINK, _on_class_selected)


func _on_class_selected(entry: Dictionary) -> void:
	_class_id = String(entry["id"])
	_page = Page.SUBJECTS
	_refresh_chrome(String(entry["title"]), "Pick any subject to see its available study medium.")
	_show_cards(SUBJECTS_BY_CLASS[_class_id], PEACH, _on_subject_selected)


func _on_subject_selected(entry: Dictionary) -> void:
	_selected_subject = entry
	_subject_id = String(entry["id"])
	_page = Page.MEDIUM
	var class_media: Dictionary = SUBJECT_MEDIA_BY_CLASS.get(_class_id, {})
	var media: Array = class_media.get(_subject_id, [])
	if media.is_empty():
		_page = Page.COMING_SOON
		_coming_from_subject_selection = true
		_refresh_chrome("Coming soon!", "%s • %s\nWe're getting these lessons ready for you."
			% [String(_selected_subject.get("title", "")), _class_title()])
		_show_message_card("This adventure is being prepared", "There are no language editions available to select yet.")
		return
	var choices: Array = []
	for medium: String in media:
		choices.append({
			"id": medium,
			"title": medium + " Medium",
			"subtitle": "Available for this subject",
		})
	_refresh_chrome(String(entry["title"]), "Choose an available medium.")
	_show_cards(choices, LAVENDER, _on_medium_selected)


func _on_medium_selected(entry: Dictionary) -> void:
	_coming_from_subject_selection = false
	GameSession.selected_class_id = _class_id
	GameSession.selected_subject_id = _subject_id
	GameSession.selected_medium = String(entry["id"])
	if _class_id == "grade9" and _subject_id == "math":
		_show_units()
		return
	_page = Page.COMING_SOON
	_refresh_chrome("Coming soon!", "%s • %s Medium\nWe're getting these lessons ready for you."
		% [String(_selected_subject.get("title", "")), String(entry["id"])])
	_show_message_card("This adventure is being prepared", "Your class, subject, and medium are selected. Check back soon for lessons!")


func _show_units() -> void:
	_page = Page.UNITS
	_refresh_chrome("Mathematics • 9th Class", "Choose a unit. The ready lessons are marked with a star.")
	var entries: Array = []
	for unit: Dictionary in UNITS:
		var lesson_ready := String(unit["id"]) == "math.u01"
		entries.append({
			"id": unit["id"],
			"title": unit["title"],
			"subtitle": String(unit["subtitle"]) + ("  •  2 lessons ready" if lesson_ready else "  •  Coming soon"),
			"enabled": lesson_ready,
		})
	_show_cards(entries, PEACH, _on_unit_selected)


func _on_unit_selected(entry: Dictionary) -> void:
	_unit_id = String(entry["id"])
	_page = Page.TOPICS
	_refresh_chrome(String(entry["title"]) + " • " + String(entry["subtitle"]), "Choose a lesson to begin.")
	var entries: Array = []
	if _unit_id == "math.u01":
		for topic: Dictionary in LESSON_TOPICS:
			if GameSession.has_topic_content(String(topic["id"])):
				entries.append(topic)
	if entries.is_empty():
		_show_message_card("Lessons coming soon", "More activities for this unit are on their way.")
	else:
		_show_cards(entries, MINT, _on_topic_selected)


func _on_topic_selected(entry: Dictionary) -> void:
	var topic_id := String(entry["id"])
	GameSession.selected_topic_id = topic_id
	GameSession.selected_class_id = _class_id
	GameSession.selected_subject_id = _subject_id
	GameSession.selected_medium = "English"
	GameSession.save_resume_position(topic_id, 0)
	GameSession.resume_pending = false
	var scene_path := RATIONAL_NUMBERS_SCENE if topic_id == RATIONAL_NUMBERS_TOPIC else PRESENTATION_SCENE
	var error := get_tree().change_scene_to_file(scene_path)
	if error != OK:
		push_error("Angelix menu: unable to open lesson (error %d)." % error)


func _resume_lesson() -> void:
	if not GameSession.has_resume():
		_resume.visible = false
		return
	GameSession.selected_topic_id = GameSession.last_topic_id
	GameSession.resume_pending = true
	var scene_path := RATIONAL_NUMBERS_SCENE if GameSession.last_topic_id == RATIONAL_NUMBERS_TOPIC else PRESENTATION_SCENE
	var error := get_tree().change_scene_to_file(scene_path)
	if error != OK:
		GameSession.resume_pending = false
		push_error("Angelix menu: unable to resume lesson (error %d)." % error)


func _show_message_card(title_text: String, description: String) -> void:
	_home_body.visible = false
	_cards.visible = false
	_message_panel.visible = true
	_clear_children(_message_panel)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 10)
	_message_panel.add_child(box)
	var title := Label.new()
	title.text = title_text
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", INK)
	box.add_child(title)
	var description_label := Label.new()
	description_label.text = description
	description_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description_label.add_theme_color_override("font_color", MUTED)
	box.add_child(description_label)


func _show_cards(entries: Array, color: Color, callback: Callable) -> void:
	_home_body.visible = false
	_cards.visible = true
	_message_panel.visible = false
	_clear_children(_cards)
	for entry: Dictionary in entries:
		var button := _make_button("", color, 104)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.disabled = not bool(entry.get("enabled", true))
		button.pressed.connect(callback.bind(entry))
		var column := VBoxContainer.new()
		column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		column.offset_left = 14
		column.offset_top = 8
		column.offset_right = -14
		column.offset_bottom = -8
		column.alignment = BoxContainer.ALIGNMENT_CENTER
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(column)
		var title_label := Label.new()
		title_label.text = String(entry.get("title", ""))
		title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title_label.add_theme_font_size_override("font_size", 19)
		title_label.add_theme_color_override("font_color", INK)
		title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(title_label)
		var subtitle_label := Label.new()
		subtitle_label.text = String(entry.get("subtitle", ""))
		subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		subtitle_label.add_theme_font_size_override("font_size", 13)
		subtitle_label.add_theme_color_override("font_color", MUTED)
		subtitle_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(subtitle_label)
		if not bool(entry.get("enabled", true)):
			title_label.add_theme_color_override("font_color", Color("#a49baa"))
			subtitle_label.add_theme_color_override("font_color", Color("#aaa1b0"))
		_cards.add_child(button)


func _make_button(text: String, color: Color, height: float) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, height)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", INK)
	button.add_theme_color_override("font_hover_color", INK)
	button.add_theme_color_override("font_pressed_color", INK)
	button.add_theme_stylebox_override("normal", _panel_style(color, 24))
	button.add_theme_stylebox_override("hover", _panel_style(color.lightened(0.06), 24))
	button.add_theme_stylebox_override("pressed", _panel_style(color.darkened(0.05), 24))
	button.add_theme_stylebox_override("disabled", _panel_style(Color("#e6dfdf"), 24))
	return button


func _panel_style(color: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.shadow_color = Color(INK, 0.12)
	style.shadow_size = 5
	style.shadow_offset = Vector2(0, 3)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style


func _refresh_chrome(title_text: String, hint_text: String) -> void:
	_page_title.text = title_text
	_page_hint.text = hint_text
	_back.visible = _page != Page.HOME
	_resume.visible = _page == Page.HOME and GameSession.has_resume()


func _go_back() -> void:
	match _page:
		Page.CLASSES:
			_show_home()
		Page.SUBJECTS:
			_show_classes()
		Page.MEDIUM:
			_on_class_selected(_find_class(_class_id))
		Page.UNITS:
			_on_subject_selected(_selected_subject)
		Page.TOPICS:
			_show_units()
		Page.COMING_SOON:
			if _coming_from_subject_selection:
				_on_class_selected(_find_class(_class_id))
			else:
				_on_subject_selected(_selected_subject)


func _find_class(class_id: String) -> Dictionary:
	for entry: Dictionary in CLASSES:
		if String(entry["id"]) == class_id:
			return entry
	return CLASSES[0]


func _class_title() -> String:
	return String(_find_class(_class_id).get("title", "Class"))


func _update_responsive_layout() -> void:
	if not is_instance_valid(_cards):
		return
	var compact := get_viewport_rect().size.x < 720.0
	_cards.columns = 1 if compact else 2
	if is_instance_valid(_hero_wide):
		_hero_wide.visible = not compact
		_hero_narrow.visible = compact
		_hero_panel.custom_minimum_size.y = 0 if compact else 220
		_hero_portrait.custom_minimum_size = Vector2(118, 130) if compact else Vector2(150, 190)
		_welcome_text.alignment = BoxContainer.ALIGNMENT_CENTER
		for child: Node in _welcome_text.get_children():
			if child is Label:
				(child as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if compact else HORIZONTAL_ALIGNMENT_LEFT
	if is_instance_valid(_back):
		_back.text = "‹" if compact else "‹  Back"
		_back.custom_minimum_size.x = 48.0 if compact else 96.0
	if is_instance_valid(_resume):
		_resume.text = "RESUME" if not compact else "↻"
		_resume.custom_minimum_size.x = 118.0 if not compact else 48.0


func _clear_children(parent: Node) -> void:
	for child: Node in parent.get_children():
		child.queue_free()
