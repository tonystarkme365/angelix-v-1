@tool
extends Node

## Massive offline glossary system with JSON backend, auto-linking, and popups
## Uses JSON file at user://glossary.json (copied from resources/glossary/glossary.json on first run)

var json_path: String = "user://glossary.json"
var resource_json_path: String = "res://resources/glossary/glossary.json"
var memory_cache: Dictionary = {}
var is_loaded: bool = false
var loading: bool = false

signal glossary_loaded(count: int)
signal term_clicked(term: String, data: Dictionary)

func _init():
	memory_cache = {}

func _ready():
	# Copy JSON from resources to user:// on first run
	_copy_json_if_needed()
	load_async()

func _copy_json_if_needed() -> void:
	var dir = DirAccess.open("user://")
	if not dir.file_exists("glossary.json"):
		var res_dir = DirAccess.open("res://resources/glossary")
		if res_dir and res_dir.file_exists("glossary.json"):
			var src = FileAccess.open("res://resources/glossary/glossary.json", FileAccess.READ)
			var dst = FileAccess.open("user://glossary.json", FileAccess.WRITE)
			if src and dst:
				var data = src.get_buffer(src.get_length())
				dst.store_buffer(data)
				print("GlossaryManager: Copied glossary.json to user://")

func _load_json() -> void:
	if not FileAccess.file_exists(json_path):
		print("GlossaryManager: JSON not found at " + json_path)
		is_loaded = true
		emit_signal("glossary_loaded", 0)
		return
	
	var f = FileAccess.open(json_path, FileAccess.READ)
	if not f:
		print("GlossaryManager: Failed to open JSON at " + json_path)
		is_loaded = true
		emit_signal("glossary_loaded", 0)
		return
	
	var text = f.get_as_text()
	f.close()
	
	var parsed = JSON.parse_string(text)
	if not parsed:
		print("GlossaryManager: Failed to parse JSON")
		is_loaded = true
		emit_signal("glossary_loaded", 0)
		return
	
	if not (parsed is Dictionary):
		print("GlossaryManager: JSON root is not a dictionary")
		is_loaded = true
		emit_signal("glossary_loaded", 0)
		return
	
	var terms = parsed.get("terms", [])
	if not (terms is Array):
		print("GlossaryManager: 'terms' is not an array")
		is_loaded = true
		emit_signal("glossary_loaded", 0)
		return
	
	memory_cache.clear()
	for term in terms:
		if term is Dictionary:
			var english = term.get("english", "").to_lower()
			if english != "":
				memory_cache[english] = term
	
	is_loaded = true
	emit_signal("glossary_loaded", memory_cache.size())
	print("GlossaryManager: Loaded %d terms from JSON" % memory_cache.size())

func load_async():
	if loading or is_loaded:
		return
	loading = true
	await _load_json()
	loading = false

func get_term(term: String) -> Dictionary:
	var key = term.to_lower()
	if memory_cache.has(key):
		return memory_cache[key]
	return {}

func search_terms(query: String) -> Array:
	var results = []
	var lower_query = query.to_lower()
	for key in memory_cache.keys():
		if key.contains(lower_query):
			results.append(memory_cache[key])
	return results

func add_term(term_data: Dictionary) -> bool:
	if not is_loaded:
		return false
	
	var key = term_data.get("english", "").to_lower()
	if key == "":
		return false
	
	memory_cache[key.to_lower()] = term_data
	return _save_json()

func _save_json() -> bool:
	var output = {"terms": []}
	for key in memory_cache.keys():
		output["terms"].append(memory_cache[key])
	
	var json_text = JSON.stringify(output, "  ")
	var f = FileAccess.open(json_path, FileAccess.WRITE)
	if not f:
		return false
	f.store_string(json_text)
	f.close()
	return true

func _row_to_dict(row: Dictionary) -> Dictionary:
	return {}