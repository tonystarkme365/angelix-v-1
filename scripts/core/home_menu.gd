extends Control
class_name HomeMenu

## Main menu UI for Angelix - builds programmatically from shared constants
## Enhanced with animations, particle effects, sound integration, and dynamic Angel expressions

@onready var constants = preload("res://scripts/constants.gd").new()

# UI node references
var _page: int = 0
var _class_id: String = "grade9"
var _subject_id: String = ""
var _unit_id: String = ""
var _selected_subject: Dictionary = {}
var _coming_from_subject: bool = false

# Animation & effects
var _angel_portrait: TextureRect
var _angel_expression_timer: Timer
var _current_expression: String = "greeting"
var _parallax_layers: Array[TextureRect] = []
var _particle_systems: Array[GPUParticles2D] = []
var _background_music: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer

# UI node references
var page_title: Label
var page_hint: Label
var grid: GridContainer
var back_btn: Button
var resume_btn: Button
var home_body: Control
var scroll: ScrollContainer
var scroll_content: VBoxContainer
var _hero_panel: PanelContainer
var _play_btn: Button
var _brand_label: Label

# Sound effects
@onready var _snd_click = preload("res://assets/audio/ui_click.wav")
@onready var _snd_greet = preload("res://assets/audio/angel_greet.wav")
@onready var _snd_chime = preload("res://assets/audio/hint_chime.wav")
@onready var _snd_harp = preload("res://assets/audio/correct_harp.wav")
@onready var _snd_nudge = preload("res://assets/audio/gentle_nudge.wav")
@onready var _snd_fanfare = preload("res://assets/audio/cycle_lock_fanfare.wav")
@onready var _snd_levelup = preload("res://assets/audio/level_up.wav")
@onready var _snd_wrong = preload("res://assets/audio/wrong_answer.wav")
@onready var _snd_transition = preload("res://assets/audio/page_transition.wav")

# Expression cycle
var _expressions = ["greeting", "happy", "excited", "thinking", "listening", "speaking"]
var _expression_index: int = 0

func _ready():
	_build_ui()
	_setup_audio()
	_setup_parallax()
	_setup_particles()
	_setup_angel_expressions()
	_show_home()
	get_viewport().size_changed.connect(_update_responsive)
	_update_responsive()

func _build_ui():
	set_anchors_and_offsets_preset(Control.LayoutPreset.PRESET_FULL_RECT)

	# Base background
	var bg = ColorRect.new()
	bg.color = Color("#fff3e8")
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.set_anchors_and_offsets_preset(Control.LayoutPreset.PRESET_FULL_RECT)
	add_child(bg)

	# Parallax container (backmost)
	var parallax_container = Control.new()
	parallax_container.set_anchors_and_offsets_preset(Control.LayoutPreset.PRESET_FULL_RECT)
	parallax_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(parallax_container)
	
	# Parallax layers (far -> mid -> near)
	var layer_names = ["bg_far", "bg_mid", "bg_main"]
	for i in range(layer_names.size()):
		var layer_name = layer_names[i]
		var layer = TextureRect.new()
		layer.set_anchors_and_offsets_preset(Control.LayoutPreset.PRESET_FULL_RECT)
		layer.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		layer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		var tex = load("res://assets/art/bg_%s.png" % layer_name)
		if tex:
			layer.texture = tex
		layer.modulate = Color(1, 1, 1, 0.3 - i * 0.08)
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.z_index = -100 + i
		parallax_container.add_child(layer)
		_parallax_layers.append(layer)

	# Particle layer
	var particle_layer = Control.new()
	particle_layer.set_anchors_and_offsets_preset(Control.LayoutPreset.PRESET_FULL_RECT)
	particle_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(particle_layer)

	# Main layout with margin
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

	# Top bar
	var top = HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	layout.add_child(top)

	back_btn = Button.new()
	back_btn.custom_minimum_size = Vector2(96, 0)
	back_btn.pressed.connect(_on_back_pressed)
	back_btn.mouse_entered.connect(_on_button_hover.bind(back_btn))
	top.add_child(back_btn)

	_brand_label = Label.new()
	_brand_label.text = "ANGELIX"
	_brand_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_brand_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_brand_label.add_theme_font_size_override("font_size", 28)
	_brand_label.add_theme_color_override("font_color", Color("#473553"))
	_brand_label.add_theme_font_size_override("font_size", 28)
	top.add_child(_brand_label)

	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)

	resume_btn = Button.new()
	resume_btn.custom_minimum_size = Vector2(118, 0)
	resume_btn.pressed.connect(_on_resume_pressed)
	resume_btn.mouse_entered.connect(_on_button_hover.bind(resume_btn))
	top.add_child(resume_btn)

	# Page title & hint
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

	# Scroll area
	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layout.add_child(scroll)

	scroll_content = VBoxContainer.new()
	scroll_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(scroll_content)

	# Home body (hero section)
	home_body = Control.new()
	home_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll_content.add_child(home_body)

	# Grid for cards
	grid = GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	scroll_content.add_child(grid)

func _setup_audio():
	# Background music player
	_background_music = AudioStreamPlayer.new()
	_background_music.bus = "Music"
	add_child(_background_music)
	
	# SFX player
	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.bus = "SFX"
	add_child(_sfx_player)

func _setup_parallax():
	# Parallax effect on mouse move - use Input event instead
	pass  # Handled by _process

func _process(delta: float):
	# Parallax effect based on mouse position
	var viewport_size = get_viewport_rect().size
	var mouse_pos = get_viewport().get_mouse_position()
	var center = viewport_size / 2
	var offset = (mouse_pos - center) / center
	
	for i in range(_parallax_layers.size()):
		var layer = _parallax_layers[i]
		var depth = (i + 1) * 0.15
		layer.position = offset * depth * 50

func _on_mouse_moved(pos: Vector2):
	# Legacy - now handled in _process
	pass

func _setup_particles():
	# Ambient sparkle particles
	for i in range(3):
		var particles = GPUParticles2D.new()
		particles.emitting = true
		particles.amount = 15
		particles.lifetime = 3.0
		particles.one_shot = false
		# particles.explosiveness = 0.1
		# particles.initial_velocity = 10.0
		# particles.velocity_random = 0.5
		# particles.gravity = Vector2(0, -5.0)
		# particles.scale = 0.3
		# particles.scale_random = 0.4
		# particles.color_ramp = Gradient.new()
		# var colors = [
		# 	Color(1, 0.9, 0.6, 0),
		# 	Color(1, 0.7, 0.5, 0.6),
		# 	Color(1, 0.5, 0.4, 0.8),
		# 	Color(1, 0.8, 0.6, 0)
		# ]
		# var offsets = [0.0, 0.3, 0.7, 1.0]
		# for j in range(colors.size()):
		# 	var c = colors[j]
		# 	particles.color_ramp.add_point(offsets[j], c)
		
		particles.position = Vector2(randf_range(0, get_viewport_rect().size.x), 
									 randf_range(get_viewport_rect().size.y * 0.5, get_viewport_rect().size.y))
		particles.z_index = -10 + i
		add_child(particles)
		_particle_systems.append(particles)

func _setup_angel_expressions():
	_angel_expression_timer = Timer.new()
	_angel_expression_timer.wait_time = 4.0
	_angel_expression_timer.one_shot = false
	_angel_expression_timer.timeout.connect(_cycle_angel_expression)
	add_child(_angel_expression_timer)

func _cycle_angel_expression():
	if _angel_portrait and is_instance_valid(_angel_portrait):
		_expression_index = (_expression_index + 1) % _expressions.size()
		var expr = _expressions[_expression_index]
		var tex = load("res://assets/art/angel_portrait_%s.png" % expr)
		if tex:
			_animate_expression_change(tex)

func _animate_expression_change(new_texture: Texture2D):
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_angel_portrait, "modulate:a", 0.0, 0.15)
	tween.tween_callback(_set_angel_texture.bind(new_texture))
	tween.tween_property(_angel_portrait, "modulate:a", 1.0, 0.15)

func _set_angel_texture(new_texture: Texture2D):
	if is_instance_valid(_angel_portrait):
		_angel_portrait.texture = new_texture

func _show_home():
	_page = constants.Page.HOME
	_play_transition_sound()
	_refresh_chrome("Learning is an adventure!", "Pick up where you left off, or start a new adventure.")
	_clear_children(home_body)
	home_body.visible = true
	grid.visible = false
	
	# Hero panel with entrance animation
	_hero_panel = PanelContainer.new()
	_hero_panel.custom_minimum_size = Vector2(0, 220)
	_hero_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hero_panel.modulate = Color(1, 1, 1, 0)
	home_body.add_child(_hero_panel)
	
	var hero_style = StyleBoxFlat.new()
	hero_style.bg_color = Color("#fffaf5")
	hero_style.set_corner_radius_all(30)
	hero_style.shadow_color = Color("#473553", 0.15)
	hero_style.shadow_size = 8
	hero_style.shadow_offset = Vector2(0, 4)
	_hero_panel.add_theme_stylebox_override("panel", hero_style)

	# Entrance animation
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(_hero_panel, "modulate:a", 1.0, 0.6).set_delay(0.1)
	tween.tween_property(_hero_panel, "offset_top", 0, 0.6).from(-50).set_delay(0.1)

	var hero_wide = HBoxContainer.new()
	hero_wide.alignment = BoxContainer.ALIGNMENT_CENTER
	hero_wide.add_theme_constant_override("separation", 18)
	_hero_panel.add_child(hero_wide)

	# Angel portrait with breathing animation
	_angel_portrait = TextureRect.new()
	_angel_portrait.custom_minimum_size = Vector2(150, 190)
	_angel_portrait.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	_angel_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var portrait_tex = load("res://assets/art/angel_portrait.png")
	if not portrait_tex:
		portrait_tex = load("res://assets/angel/angel_portrait.png")
	_angel_portrait.texture = portrait_tex
	_angel_portrait.modulate = Color(1, 1, 1, 0)
	hero_wide.add_child(_angel_portrait)

	# Portrait entrance + breathing loop
	var ptween = create_tween()
	ptween.set_loops()
	ptween.tween_property(_angel_portrait, "modulate:a", 1.0, 0.5).set_delay(0.3)
	ptween.tween_property(_angel_portrait, "scale", Vector2(1.02, 1.02), 2.0).set_delay(0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	ptween.tween_property(_angel_portrait, "scale", Vector2(1.0, 1.0), 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# Start expression cycling after entrance
	_angel_expression_timer.start()

	var welcome = VBoxContainer.new()
	welcome.alignment = BoxContainer.ALIGNMENT_CENTER
	welcome.add_theme_constant_override("separation", 8)
	hero_wide.add_child(welcome)

	var hello = Label.new()
	hello.text = "YOUR NEXT ADVENTURE"
	hello.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hello.add_theme_font_size_override("font_size", 28)
	hello.add_theme_color_override("font_color", Color("#f2769d"))
	hello.modulate = Color(1, 1, 1, 0)
	welcome.add_child(hello)

	var invite = Label.new()
	invite.text = "Let's learn\nsomething wonderful!"
	invite.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	invite.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	invite.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	invite.add_theme_font_size_override("font_size", 22)
	invite.add_theme_color_override("font_color", Color("#473553"))
	invite.modulate = Color(1, 1, 1, 0)
	welcome.add_child(invite)

	var stars = Label.new()
	stars.text = "✨ Play Learn Shine ✨"
	stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stars.add_theme_font_size_override("font_size", 15)
	stars.add_theme_color_override("font_color", Color("#887b91"))
	stars.modulate = Color(1, 1, 1, 0)
	welcome.add_child(stars)

	# Animate text entrance
	var children = welcome.get_children()
	for i in range(children.size()):
		var child = children[i]
		var ctween = create_tween()
		ctween.tween_property(child, "modulate:a", 1.0, 0.4).set_delay(0.5 + i * 0.1)
		ctween.tween_property(child, "offset_top", 0, 0.4).from(20).set_delay(0.5 + i * 0.1)

	# Play button with enhanced styling
	_play_btn = _make_button("PLAY", Color("#f2769d"), 78)
	_play_btn.add_theme_font_size_override("font_size", 30)
	_play_btn.pressed.connect(_on_play_pressed)
	_play_btn.mouse_entered.connect(_on_button_hover.bind(_play_btn))
	_play_btn.modulate = Color(1, 1, 1, 0)
	home_body.add_child(_play_btn)

	# Pulse animation on play button
	var pulse = create_tween()
	pulse.set_loops()
	pulse.tween_property(_play_btn, "scale", Vector2(1.03, 1.03), 1.0).set_delay(1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pulse.tween_property(_play_btn, "scale", Vector2(1.0, 1.0), 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# Button entrance
	var btween = create_tween()
	btween.tween_property(_play_btn, "modulate:a", 1.0, 0.5).set_delay(1.0)
	btween.tween_property(_play_btn, "offset_top", 0, 0.5).from(30).set_delay(1.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	var note = Label.new()
	note.text = "Choose your class, pick a subject, and learn at your own pace."
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_color_override("font_color", Color("#887b91"))
	note.add_theme_font_size_override("font_size", 14)
	note.modulate = Color(1, 1, 1, 0)
	home_body.add_child(note)

	var ntween = create_tween()
	ntween.tween_property(note, "modulate:a", 1.0, 0.4).set_delay(1.3)

	# Play greeting sound
	call_deferred("_play_greeting_sound")

func _play_greeting_sound():
	_play_sound(_snd_greet)

func _show_classes():
	_play_transition_sound()
	_page = constants.Page.CLASSES
	_refresh_chrome("Choose your class", "Where shall we begin?")
	_show_cards(constants.CLASSES, Color("#f2769d"), Callable(self, "_on_class_selected"))

func _on_class_selected(entry: Dictionary):
	_play_sound(_snd_click)
	_class_id = entry.get("id", "grade9")
	_page = constants.Page.SUBJECTS
	_refresh_chrome(entry.get("title", ""), "Pick any subject to see its available study medium.")
	_show_cards(constants.SUBJECTS_BY_CLASS[_class_id], Color("#ffb67a"), Callable(self, "_on_subject_selected"))

func _on_subject_selected(entry: Dictionary):
	_play_sound(_snd_click)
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
	else:
		# Show medium selection
		_show_medium_selection(media)

func _show_medium_selection(media: Array):
	_play_transition_sound()
	_page = constants.Page.MEDIUM
	_refresh_chrome("%s" % _selected_subject.get("title", ""), "Choose your learning language.")
	
	var entries: Array = []
	for m in media:
		entries.append({
			"id": m,
			"title": m,
			"subtitle": "Lessons in %s" % m,
			"enabled": true
		})
	_show_cards(entries, Color("#a7dbc8"), Callable(self, "_on_medium_selected"))

func _on_medium_selected(entry: Dictionary):
	_play_sound(_snd_chime)
	_selected_subject["medium"] = entry.get("id", "")
	_show_units()

func _show_units():
	_play_transition_sound()
	_page = constants.Page.UNITS
	_refresh_chrome("Mathematics 9th Class", "Choose a unit. The ready lessons are marked with a star.")

	var entries: Array = []
	for unit in constants.UNITS:
		var ready = unit.get("id", "") == "math.u01"
		entries.append({
			"id": unit.get("id", ""),
			"title": unit.get("title", ""),
			"subtitle": unit.get("subtitle", "") + ("  ✨ 2 lessons ready" if ready else "  Coming soon"),
			"enabled": ready
		})
	_show_cards(entries, Color("#ffb67a"), Callable(self, "_on_unit_selected"))

func _on_unit_selected(entry: Dictionary):
	_play_sound(_snd_click)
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
	_play_sound(_snd_harp)
	var topic_id = entry.get("id", "")
	GameSession.selected_topic_id = topic_id
	GameSession.selected_class_id = _class_id
	GameSession.selected_subject_id = _subject_id
	GameSession.selected_medium = _selected_subject.get("medium", "English")
	GameSession.save_resume_position(topic_id, 0)
	GameSession.last_topic_id = topic_id
	GameSession.resume_pending = false

	var scene_path = constants.RATIONAL_NUMBERS_SCENE if topic_id == constants.RATIONAL_NUMBERS_TOPIC else constants.PRESENTATION_SCENE
	var error = get_tree().change_scene_to_file(scene_path)
	if error != OK:
		push_error("Angelix menu: unable to open lesson (error %d)." % error)
		_play_sound(_snd_wrong)

func _on_play_pressed():
	_play_sound(_snd_chime)
	_show_classes()

func _on_back_pressed():
	_play_sound(_snd_transition)
	_go_back()

func _on_resume_pressed():
	_play_sound(_snd_chime)
	_resume_lesson()

func _on_button_hover(btn: Button):
	if btn.disabled:
		return
	_play_sound(_snd_nudge)

func _resume_lesson():
	if not GameSession.has_resume() or not GameSession.last_topic_id:
		resume_btn.visible = false
		return

	if GameSession.last_topic_id == "":
		GameSession.last_topic_id = constants.RATIONAL_NUMBERS_TOPIC

	GameSession.selected_topic_id = GameSession.last_topic_id
	GameSession.resume_pending = true

	var scene_path = constants.RATIONAL_NUMBERS_SCENE if GameSession.last_topic_id == constants.RATIONAL_NUMBERS_TOPIC else constants.PRESENTATION_SCENE
	var error = get_tree().change_scene_to_file(scene_path)
	if error != OK:
		GameSession.resume_pending = false
		push_error("Angelix menu: unable to resume lesson (error %d)." % error)
		_play_sound(_snd_wrong)

func _show_cards(entries: Array, color: Color, callback: Callable):
	_play_transition_sound()
	home_body.visible = false
	grid.visible = true
	_clear_children(grid)

	for i in range(entries.size()):
		var entry = entries[i]
		var btn = _make_button("", color, 104)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.disabled = not entry.get("enabled", true)
		btn.pressed.connect(callback.bind(entry))
		btn.mouse_entered.connect(_on_card_hover.bind(btn, entry))
		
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

		# Star icon for ready lessons
		if entry.get("enabled", true):
			var star = TextureRect.new()
			star.custom_minimum_size = Vector2(24, 24)
			star.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
			var star_tex = load("res://assets/icons/icon_star.png")
			if star_tex:
				star.texture = star_tex
			star.modulate = Color(1, 0.85, 0, 1)
			column.add_child(star)

		grid.add_child(btn)

		# Staggered entrance animation
		btn.modulate = Color(1, 1, 1, 0)
		btn.offset_top = 30
		var ctween = create_tween()
		ctween.tween_property(btn, "modulate:a", 1.0, 0.3).set_delay(i * 0.05)
		ctween.tween_property(btn, "offset_top", 0, 0.3).set_delay(i * 0.05).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _on_card_hover(btn: Button, entry: Dictionary):
	if btn.disabled:
		return
	_play_sound(_snd_nudge)
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(btn, "scale", Vector2(1.02, 1.02), 0.15)

func _show_message_card(title_text: String, description: String):
	_play_sound(_snd_wrong)
	home_body.visible = false
	grid.visible = false

	var msg = PanelContainer.new()
	msg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	msg.modulate = Color(1, 1, 1, 0)
	var style = StyleBoxFlat.new()
	style.bg_color = Color("#fffaf5")
	style.set_corner_radius_all(24)
	style.shadow_color = Color("#473553", 0.2)
	style.shadow_size = 10
	style.shadow_offset = Vector2(0, 5)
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

	# Entrance animation
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(msg, "modulate:a", 1.0, 0.4).from(0)
	tween.tween_property(msg, "offset_top", 0, 0.4).from(-30)

	# Auto dismiss after 3 seconds
	var timer = Timer.new()
	timer.wait_time = 3.0
	timer.one_shot = true
	timer.timeout.connect(_dismiss_message_card.bind(msg))
	add_child(timer)
	timer.start()

func _dismiss_message_card(msg: PanelContainer):
	if not is_instance_valid(msg):
		return
	var tween = create_tween()
	tween.tween_property(msg, "modulate:a", 0.0, 0.2)
	tween.tween_callback(msg.queue_free)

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
	back_btn.visible = _page != constants.Page.HOME
	resume_btn.visible = _page == constants.Page.HOME and GameSession.has_resume()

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

func _find_class(class_id: String) -> Dictionary:
	for entry in constants.CLASSES:
		if entry.get("id", "") == class_id:
			return entry
	return constants.CLASSES[0]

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

# Sound playback helpers
func _play_sound(stream: AudioStream):
	if stream and _sfx_player:
		_sfx_player.stream = stream
		_sfx_player.play()

func _play_transition_sound():
	_play_sound(_snd_transition)

func _play_click():
	_play_sound(_snd_click)

func _play_chime():
	_play_sound(_snd_chime)

func _play_harp():
	_play_sound(_snd_harp)

func _play_nudge():
	_play_sound(_snd_nudge)

func _play_fanfare():
	_play_sound(_snd_fanfare)

func _on_exit_tree():
	_angel_expression_timer.stop()
	for ps in _particle_systems:
		if is_instance_valid(ps):
			ps.emitting = false