class_name HomeMenu extends Control

## 6-page flow: Home -> Class -> Subject -> Medium -> Unit -> Lesson
## 2D UI with responsive design, decorative background, smooth transitions

const RATIONAL_NUMBERS_TOPIC = "math.u01.rational-numbers"
const RATIONAL_NUMBERS_SCENE = "res://scenes/islands/island_rational_numbers.tscn"
const PRESENTATION_SCENE = "res://scenes/lesson_presentation.tscn"

const UNITS = [
	{"id": "math.u01", "title": "Unit 1", "subtitle": "Real Numbers"},
	{"id": "math.u02", "title": "Unit 2", "subtitle": "Logarithms"},
	{"id": "math.u03", "title": "Unit 3", "subtitle": "Sets and Functions"},
	{"id": "math.u04", "title": "Unit 4", "subtitle": "Algebraic Manipulation"},
	{"id": "math.u05", "title": "Unit 5", "subtitle": "Linear Equations"},
	{"id": "math.u06", "title": "Unit 6", "subtitle": "Trigonometry"},
	{"id": "math.u07", "title": "Unit 7", "subtitle": "Coordinate Geometry"},
	{"id": "math.u08", "title": "Unit 8", "subtitle": "Logic"},
	{"id": "math.u09", "title": "Unit 9", "subtitle": "Similar Figures"},
	{"id": "math.u10", "title": "Unit 10", "subtitle": "Graphs of Functions"},
	{"id": "math.u11", "title": "Unit 11", "subtitle": "Loci and Construction"},
	{"id": "math.u12", "title": "Unit 12", "subtitle": "Information Handling"},
	{"id": "math.u13", "title": "Unit 13", "subtitle": "Probability"}
]

const LESSON_TOPICS = [
	{"id": "math.u01.rational-numbers", "title": "Rational Numbers", "subtitle": "10-minute 3D adventure"},
	{"id": "math.u01.real-numbers", "title": "Introduction to Real Numbers", "subtitle": "Unit 1 Section 1.1"},
	{"id": "math.u01.real-numbers.rational-irrational-combination", "title": "Rational & Irrational Numbers", "subtitle": "Unit 1 Practice lesson"}
]

const CLASSES = [
	{"id": "grade9", "title": "9th Class", "subtitle": "Build your foundations"},
	{"id": "grade10", "title": "10th Class", "subtitle": "Level up your learning"},
	{"id": "first_year", "title": "1st Year", "subtitle": "Choose your next adventure"}
]

const SUBJECTS_BY_CLASS = {
	"grade9": [
		{"id": "math", "title": "Mathematics", "subtitle": "13 units 2 lessons ready"},
		{"id": "physics", "title": "Physics", "subtitle": "Coming soon"},
		{"id": "chemistry", "title": "Chemistry", "subtitle": "Coming soon"},
		{"id": "biology", "title": "Biology", "subtitle": "Coming soon"},
		{"id": "computer", "title": "Computer Science", "subtitle": "Coming soon"},
		{"id": "english", "title": "English", "subtitle": "Coming soon"},
		{"id": "urdu", "title": "Urdu", "subtitle": "Coming soon"},
		{"id": "islamiat", "title": "Islamiat", "subtitle": "Coming soon"},
		{"id": "pakstudies", "title": "Pakistan Studies", "subtitle": "Coming soon"}
	],
	"grade10": [
		{"id": "math", "title": "Mathematics", "subtitle": "Coming soon"},
		{"id": "physics", "title": "Physics", "subtitle": "Coming soon"},
		{"id": "chemistry", "title": "Chemistry", "subtitle": "Coming soon"},
		{"id": "biology", "title": "Biology", "subtitle": "Coming soon"},
		{"id": "computer", "title": "Computer Science", "subtitle": "Coming soon"},
		{"id": "english", "title": "English", "subtitle": "Coming soon"},
		{"id": "urdu", "title": "Urdu", "subtitle": "Coming soon"},
		{"id": "islamiat", "title": "Islamiat", "subtitle": "Coming soon"},
		{"id": "pakstudies", "title": "Pakistan Studies", "subtitle": "Coming soon"}
	],
	"first_year": [
		{"id": "math", "title": "Mathematics", "subtitle": "Coming soon"},
		{"id": "physics", "title": "Physics", "subtitle": "Coming soon"},
		{"id": "chemistry", "title": "Chemistry", "subtitle": "Coming soon"},
		{"id": "biology", "title": "Biology", "subtitle": "Coming soon"},
		{"id": "computer", "title": "Computer Science", "subtitle": "Coming soon"},
		{"id": "statistics", "title": "Statistics", "subtitle": "Coming soon"},
		{"id": "economics", "title": "Economics", "subtitle": "Coming soon"},
		{"id": "accounting", "title": "Accounting", "subtitle": "Coming soon"},
		{"id": "commerce", "title": "Commerce", "subtitle": "Coming soon"},
		{"id": "education", "title": "Education", "subtitle": "Coming soon"},
		{"id": "civics", "title": "Civics", "subtitle": "Coming soon"},
		{"id": "psychology", "title": "Psychology", "subtitle": "Coming soon"},
		{"id": "english", "title": "English", "subtitle": "Coming soon"},
		{"id": "urdu", "title": "Urdu", "subtitle": "Coming soon"},
		{"id": "islamiat", "title": "Islamiat", "subtitle": "Coming soon"}
	]
}

const SUBJECT_MEDIA_BY_CLASS = {
	"grade9": {
		"math": ["English"]
	}
}

enum Page {
	HOME = 0,
	CLASSES = 1,
	SUBJECTS = 2,
	MEDIUM = 3,
	UNITS = 4,
	TOPICS = 5,
	COMING_SOON = 6
}

var _page: int = Page.HOME
var _class_id: String = "grade9"
var _subject_id: String = ""
var _unit_id: String = ""
var _selected_subject: Dictionary = {}
var _coming_from_subject: bool = false

# UI node references (created in _build_ui)
var page_title: Label
var page_hint: Label
var grid: GridContainer
var back_btn: Button
var resume_btn: Button
var home_body: Control
var scroll: ScrollContainer
var scroll_content: VBoxContainer

func _ready():
	_build_ui()
	_show_home()
	get_viewport().size_changed.connect(_update_responsive)
	_update_responsive()

func _build_ui():
	set_anchors_and_offsets_preset(Control.LayoutPreset.PRESET_FULL_RECT)
	
	var bg = ColorRect.new()
	bg.color = Color("#fff3e8")
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.set_anchors_and_offsets_preset(Control.LayoutPreset.PRESET_FULL_RECT)
	add_child(bg)
	
	var deco = _DecorativeLayer.new()
	deco.set_anchors_and_offsets_preset(Control.LayoutPreset.PRESET_FULL_RECT)
	deco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(deco)
	
	var margin = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.LayoutPreset.PRESET_FULL_RECT)
	var theme = Theme.new()
	theme.set_constant("margin_left", "MarginContainer", 18)
	theme.set_constant("margin_top", "MarginContainer", 14)
	theme.set_constant("margin_right", "MarginContainer", 18)
	theme.set_constant("margin_bottom", "MarginContainer", 16)
	margin.theme = theme
	add_child(margin)
	
	var layout = VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(layout)
	
	var top = HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	layout.add_child(top)
	
	back_btn = _make_button("Back", Color("#b5a2ef"), 46)
	back_btn.custom_minimum_size = Vector2(96, 0)
	back_btn.pressed.connect(_go_back)
	top.add_child(back_btn)
	
	var brand = Label.new()
	brand.text = "ANGELIX"
	brand.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	brand.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	brand.add_theme_font_size_override("font_size", 28)
	brand.add_theme_color_override("font_color", Color("#473553"))
	top.add_child(brand)
	
	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	
	resume_btn = _make_button("RESUME", Color("#a7dbc8"), 46)
	resume_btn.custom_minimum_size = Vector2(118, 0)
	resume_btn.pressed.connect(_resume_lesson)
	top.add_child(resume_btn)
	
	page_title = Label.new()
	page_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page_title.add_theme_font_size_override("font_size", 26)
	page_title.add_theme_color_override("font_color", Color("#473553"))
	layout.add_child(page_title)
	
	page_hint = Label.new()
	page_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page_hint.add_theme_font_size_override("font_size", 15)
	page_hint.add_theme_color_override("font_color", Color("#887b91"))
	layout.add_child(page_hint)
	
	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layout.add_child(scroll)
	
	scroll_content = VBoxContainer.new()
	scroll_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(scroll_content)
	
	home_body = VBoxContainer.new()
	home_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll_content.add_child(home_body)
	
	grid = GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	scroll_content.add_child(grid)
	
	_show_home()

class _DecorativeLayer extends Control:
	func _draw():
		var bounds = get_rect().size
		var bubbles = [
			{"At": Vector2(0.08, 0.18), "Radius": 17.0, "Color": Color("#ffd6df")},
			{"At": Vector2(0.91, 0.21), "Radius": 24.0, "Color": Color("#d6edff")},
			{"At": Vector2(0.08, 0.78), "Radius": 24.0, "Color": Color("#d8f1df")},
			{"At": Vector2(0.92, 0.73), "Radius": 15.0, "Color": Color("#ffe4b9")},
			{"At": Vector2(0.76, 0.12), "Radius": 8.0, "Color": Color("#e6d9ff")}
		]
		for b in bubbles:
			draw_circle(bounds * b.At, b.Radius, b.Color)
		
		var stars = [
			{"At": Vector2(0.19, 0.12), "Radius": 11.0, "Color": Color("#ffc85e")},
			{"At": Vector2(0.84, 0.39), "Radius": 9.0, "Color": Color("#f59ab6")},
			{"At": Vector2(0.18, 0.56), "Radius": 8.0, "Color": Color("#a6d9c4")},
			{"At": Vector2(0.79, 0.86), "Radius": 12.0, "Color": Color("#b7a5ed")}
		]
		for s in stars:
			var center = bounds * s.At
			var radius = s.Radius
			var points = PackedVector2Array()
			for i in range(10):
				points.append(Vector2(0, 0))
				var angle = -PI / 2.0 + TAU * i / 10.0
				var r = radius if i % 2 == 0 else radius * 0.42
				points[i] = center + (Vector2(cos(angle), sin(angle)) * r)
			draw_colored_polygon(points, s.Color)

func _show_home():
	_page = Page.HOME
	_refresh_chrome("Learning is an adventure!", "Pick up where you left off, or start a new adventure.")
	_clear_children(home_body)
	home_body.visible = true
	grid.visible = false
	
	var hero = PanelContainer.new()
	hero.custom_minimum_size = Vector2(0, 220)
	hero.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var hero_style = StyleBoxFlat.new()
	hero_style.bg_color = Color("#fffaf5")
	hero_style.set_corner_radius_all(30)
	hero.add_theme_stylebox_override("panel", hero_style)
	home_body.add_child(hero)
	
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
	play_btn.pressed.connect(_show_classes)
	home_body.add_child(play_btn)
	
	var pulse = create_tween().set_loops(999999)
	pulse.tween_property(play_btn, "scale", Vector2(1.025, 1.025), 0.8)
	pulse.tween_property(play_btn, "scale", Vector2(1, 1), 0.8)
	
	var note = Label.new()
	note.text = "Choose your class, pick a subject, and learn at your own pace."
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_color_override("font_color", Color("#887b91"))
	note.add_theme_font_size_override("font_size", 14)
	home_body.add_child(note)

func _show_classes():
	_page = Page.CLASSES
	_refresh_chrome("Choose your class", "Where shall we begin?")
	_show_cards(CLASSES, Color("#f2769d"), Callable(self, "_on_class_selected"))

func _on_class_selected(entry: Dictionary):
	_class_id = entry.get("id", "grade9")
	_page = Page.SUBJECTS
	_refresh_chrome(entry.get("title", ""), "Pick any subject to see its available study medium.")
	_show_cards(SUBJECTS_BY_CLASS[_class_id], Color("#ffb67a"), Callable(self, "_on_subject_selected"))

func _on_subject_selected(entry: Dictionary):
	_selected_subject = entry
	_subject_id = entry.get("id", "")
	_page = Page.MEDIUM
	
	var class_media = SUBJECTS_BY_CLASS.get(_class_id, [])
	var media: Array = []
	for s in class_media:
		if s is Dictionary and String(s.get("id", "")) == _subject_id:
			media = SUBJECT_MEDIA_BY_CLASS.get(_class_id, {}).get(_subject_id, [])
			break
	
	if media.size() == 0:
		_page = Page.COMING_SOON
		_refresh_chrome("Coming soon!", "%s %s\nWe're getting these lessons ready for you." % [entry.get("title", ""), _class_title()])
		_show_message_card("This adventure is being prepared", "There are no language editions available to select yet.")
		return
	
	var choices: Array = []
	for medium in media:
		choices.append({"id": medium, "title": medium + " Medium", "subtitle": "Available for this subject"})
	
	_refresh_chrome(entry.get("title", ""), "Choose an available medium.")
	_show_cards(choices, Color("#b5a2ef"), Callable(self, "_on_medium_selected"))

func _on_medium_selected(entry: Dictionary):
	GameSession.selected_class_id = _class_id
	GameSession.selected_subject_id = _subject_id
	GameSession.selected_medium = entry.get("id", "")
	
	if _class_id == "grade9" and _subject_id == "math":
		_show_units()
		return
	
	_page = Page.COMING_SOON
	_refresh_chrome("Coming soon!", "%s %s\nWe're getting these lessons ready for you." % [_selected_subject.get("title", ""), entry.get("id", "")])
	_show_message_card("This adventure is being prepared", "Your class, subject, and medium are selected. Check back soon!")

func _show_units():
	_page = Page.UNITS
	_refresh_chrome("Mathematics 9th Class", "Choose a unit. The ready lessons are marked with a star.")
	
	var entries: Array = []
	for unit in UNITS:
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
	_page = Page.TOPICS
	_refresh_chrome("%s %s" % [entry.get("title", ""), entry.get("subtitle", "")], "Choose a lesson to begin.")
	
	var entries: Array = []
	if _unit_id == "math.u01":
		for topic in LESSON_TOPICS:
			if GameSession.has_topic_content(topic.get("id", "")):
				entries.append(topic)
	
	if entries.size() == 0:
		_show_message_card("Lessons coming soon", "More activities for this unit are on their way.")
	else:
		_show_cards(entries, Color("#a7dbc8"), Callable(self, "_on_topic_selected"))

func _on_topic_selected(entry: Dictionary):
	var topic_id = entry.get("id", "")
	GameSession.selected_topic_id = topic_id
	GameSession.selected_class_id = _class_id
	GameSession.selected_subject_id = _subject_id
	GameSession.selected_medium = "English"
	GameSession.save_resume_position(topic_id, 0)
	GameSession.resume_pending = false
	
	var scene_path = RATIONAL_NUMBERS_SCENE if topic_id == RATIONAL_NUMBERS_TOPIC else PRESENTATION_SCENE
	var error = get_tree().change_scene_to_file(scene_path)
	if error != OK:
		push_error("Angelix menu: unable to open lesson (error %d)." % error)

func _resume_lesson():
	if not GameSession.has_resume():
		resume_btn.visible = false
		return
	
	GameSession.selected_topic_id = GameSession.last_topic_id
	GameSession.resume_pending = true
	var scene_path = RATIONAL_NUMBERS_SCENE if GameSession.last_topic_id == RATIONAL_NUMBERS_TOPIC else PRESENTATION_SCENE
	var error = get_tree().change_scene_to_file(scene_path)
	if error != OK:
		GameSession.resume_pending = false
		push_error("Angelix menu: unable to resume lesson (error %d)." % error)

func _show_cards(entries: Array, color: Color, callback: Callable):
	home_body.visible = false
	grid.visible = true
	_clear_children(grid)
	
	for entry in entries:
		var btn = _make_button(entry.get("title", ""), color, 104)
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
		
		grid.add_child(btn)

func _show_message_card(title_text: String, description: String):
	home_body.visible = false
	grid.visible = false
	
	var msg = PanelContainer.new()
	msg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style = StyleBoxFlat.new()
	style.bg_color = Color("#fffaf5")
	style.set_corner_radius_all(24)
	msg.add_theme_stylebox_override("panel", style)
	add_child(msg)
	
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
	var btn = Button.new()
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
	page_title.text = title_text
	page_hint.text = hint_text
	back_btn.visible = _page != Page.HOME
	resume_btn.visible = _page == Page.HOME and GameSession.has_resume()

func _go_back():
	match _page:
		Page.CLASSES: _show_home()
		Page.SUBJECTS: _show_classes()
		Page.MEDIUM: _on_class_selected(_find_class(_class_id))
		Page.UNITS: _on_subject_selected(_selected_subject)
		Page.TOPICS: _show_units()
		Page.COMING_SOON:
			if _coming_from_subject:
				_on_class_selected(_find_class(_class_id))
			else:
				_on_subject_selected(_selected_subject)

func _find_class(class_id: String) -> Dictionary:
	for entry in CLASSES:
		if entry.get("id", "") == class_id:
			return entry
	return CLASSES[0]

func _class_title() -> String:
	return _find_class(_class_id).get("title", "Class")

func _update_responsive():
	if not is_instance_valid(grid):
		return
	var compact = get_viewport_rect().size.x < 720.0
	grid.columns = 1 if compact else 2
	
	if is_instance_valid(back_btn):
		back_btn.text = "<" if compact else "Back"
		back_btn.custom_minimum_size = Vector2(48 if compact else 96, 0)
	
	if is_instance_valid(resume_btn):
		resume_btn.text = "R" if compact else "RESUME"
		resume_btn.custom_minimum_size = Vector2(48 if compact else 118, 0)

func _clear_children(parent: Node):
	for child in parent.get_children():
		child.queue_free()
