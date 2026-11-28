class_name GlossaryIntegration
extends Node

## Glossary integration for auto-linking terms in text and tap-to-reveal popups
## Uses GlossaryManager for term data and UrduRenderer for Nastaliq rendering

signal term_clicked(term: String, data: Dictionary)

## Glossary data cache
var _glossary_cache: Dictionary = {}
var _glossary_manager: GlossaryManager = null
var _urdu_renderer: UrduRenderer = null

func _ready() -> void:
	_urdu_renderer = UrduRenderer.new()
	_glossary_manager = get_node("/root/GlossaryManager")
	
	# Connect to glossary loaded signal
	if _glossary_manager:
		_glossary_manager.glossary_loaded.connect(_on_glossary_loaded)
		# If already loaded, load cache immediately
		if _glossary_manager.is_loaded:
			_on_glossary_loaded(_glossary_manager.memory_cache.size())

func _on_glossary_loaded(count: int) -> void:
	if _glossary_manager and _glossary_manager.memory_cache:
		_glossary_cache = _glossary_manager.memory_cache
		print("GlossaryIntegration: Cached %d terms" % _glossary_cache.size())

## Process text to auto-link glossary terms
## Returns BBCode with [url] tags for linked terms
func auto_link_text(text: String) -> String:
	if not _glossary_cache:
		return text
	
	var result = text
	var processed_terms = []
	
	# Sort terms by length (longest first) to avoid partial matches
	var sorted_terms = _glossary_cache.keys()
	
	# Sort function (local function assigned to variable for .bind())
	var sort_by_length_desc := func(a: String, b: String) -> int:
		return b.length() - a.length()
	
	sorted_terms.sort_custom(sort_by_length_desc.bind())
	
	for term in sorted_terms:
		var data = _glossary_cache[term]
		var pattern = "(?i)\\b" + term.regsub("([.^$*+?(){}\\[\\]|\\\\])", "\\\\$1") + "\\b"
		
		# Skip if already processed as part of longer term
		var skip = false
		for pt in processed_terms:
			if pt.contains(term):
				skip = true
				break
		if skip:
			continue
		
		var nastaliq = data.get("urdu_nastaliq", "")
		var definition = data.get("definition_english", "")
		var example = data.get("example_english", "")
		
		# Build tooltip data
		var tooltip_data = {
			"term": term,
			"nastaliq": data.get("urdu_nastaliq", ""),
			"definition": definition,
			"example": example,
			"cultural_context": data.get("cultural_context", ""),
			"synonyms": data.get("synonyms_urdu", []),
			"antonyms": data.get("antonyms_urdu", [])
		}
		
		# JSON encode for URL parameter
		var tooltip_json = JSON.stringify(tooltip_data)
		var encoded_tooltip = tooltip_json.uri_encode()
		
		# Replace with BBCode url tag
		var replacement = '[url="glossary:%s"]%s[/url]' % [encoded_tooltip, term]
		result = result.regsub(pattern, replacement)
		
		processed_terms.append(term)
	
	return result

## Create a tap-to-reveal popup for a glossary term
func create_term_popup(term: String) -> PopupPanel:
	var data = get_term_data(term)
	if not data:
		return null
	
	var popup = PopupPanel.new()
	popup.popup_centered_clamped(Vector2(320, 400), 0.8)
	
	var container = VBoxContainer.new()
	container.add_theme_constant_override("separation", 10)
	container.add_theme_constant_override("margin_left", 16)
	container.add_theme_constant_override("margin_right", 16)
	container.add_theme_constant_override("margin_top", 16)
	container.add_theme_constant_override("margin_bottom", 16)
	popup.add_child(container)
	
	# Term title with Nastaliq
	var title_container = HBoxContainer.new()
	title_container.add_theme_constant_override("separation", 8)
	container.add_child(title_container)
	
	var english_label = Label.new()
	english_label.text = term.to_upper()
	english_label.add_theme_font_size_override("font_size", 20)
	english_label.add_theme_color_override("font_color", Color(0.15, 0.15, 0.25))
	title_container.add_child(english_label)
	
	# Nastaliq script
	if data.get("urdu_nastaliq", "") != "":
		var nastaliq_label = Label.new()
		nastaliq_label.text = data.get("urdu_nastaliq", "")
		nastaliq_label.add_theme_font_size_override("font_size", 24)
		nastaliq_label.add_theme_color_override("font_color", Color(0.2, 0.5, 0.8))
		# Add Noto Nastaliq font
		var nastaliq_font = load("res://resources/fonts/NotoNastaliqUrdu-Regular.ttf")
		if nastaliq_font:
			nastaliq_label.add_theme_font_override("font", nastaliq_font)
		title_container.add_child(nastaliq_label)
	
	# Roman Urdu
	if data.get("urdu_roman", "") != "":
		var roman_label = Label.new()
		roman_label.text = "(" + data.get("urdu_roman", "") + ")"
		roman_label.add_theme_font_size_override("font_size", 14)
		roman_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.6))
		container.add_child(roman_label)
	
	# Definition
	var def_label = Label.new()
	def_label.text = "Definition: " + data.get("definition_english", "")
	def_label.add_theme_font_size_override("font_size", 14)
	def_label.add_theme_color_override("font_color", Color(0.2, 0.2, 0.3))
	def_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	container.add_child(def_label)
	
	# Example
	if data.get("example_english", "") != "":
		var example_label = Label.new()
		example_label.text = "Example: " + data.get("example_english", "")
		example_label.add_theme_font_size_override("font_size", 13)
		example_label.add_theme_color_override("font_color", Color(0.3, 0.5, 0.3))
		example_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		container.add_child(example_label)
	
	# Cultural context
	if data.get("cultural_context", "") != "":
		var culture_label = Label.new()
		culture_label.text = "Cultural: " + data.get("cultural_context", "")
		culture_label.add_theme_font_size_override("font_size", 12)
		culture_label.add_theme_color_override("font_color", Color(0.6, 0.4, 0.6))
		culture_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		container.add_child(culture_label)
	
	# Close button
	var close_btn = Button.new()
	close_btn.text = "Close"
	close_btn.custom_minimum_size = Vector2(0, 40)
	close_btn.pressed.connect(popup.hide)
	container.add_child(close_btn)
	
	popup.add_child(container)
	return popup

## Get term data from cache
func get_term_data(term: String) -> Dictionary:
	var key = term.to_lower()
	if _glossary_cache.has(key):
		return _glossary_cache[key]
	return {}

## Process narration text for lesson: auto-link glossary terms
func process_narration(text: String) -> String:
	return auto_link_text(text)

## Handle glossary URL clicks from RichTextLabel
func _on_meta_clicked(url: String) -> void:
	if url.begins_with("glossary:"):
		var encoded = url.substr(9)  # Remove "glossary:" prefix
		var decoded = encoded.uri_decode()
		var data = JSON.parse_string(decoded)
		if data and data is Dictionary:
			var term = data.get("term", "")
			if term != "":
				var popup = create_term_popup(term)
				if popup:
					popup.popup_centered()
				emit_signal("term_clicked", term, data)