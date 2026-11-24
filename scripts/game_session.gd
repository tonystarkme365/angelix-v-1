extends Node
## GameSession (autoload): carries the selected stable topic ID from the menu
## into a lesson, and centralizes topic-content lookups.
##
## Topic IDs are the single shared key across menu selection, stations,
## lesson JSON, quizzes, and saved progress. Never store display titles here.

const CONTENT_DIR := "res://content/topics"
const RESUME_PATH := "user://angelix_resume.json"

## Topic ID of the last card pressed in the menu ("" when entering the world
## without a selection, e.g. direct scene run).
var selected_topic_id := ""
var selected_class_id := "grade9"
var selected_subject_id := ""
var selected_medium := "English"
var last_topic_id := ""
var last_slide_index := 0
var resume_pending := false

## Performance Mode (persisted in Phase 4's settings store): disables the
## day/night cycle, shadows and optional decorations. Lesson and station
## interactions are never affected.
var performance_mode := false


func _ready() -> void:
	_load_resume()


func has_resume() -> bool:
	return not last_topic_id.is_empty() and has_topic_content(last_topic_id)


func save_resume_position(topic_id: String, slide_index: int) -> void:
	if not has_topic_content(topic_id):
		push_error("GameSession: refusing to save resume data for missing topic '%s'." % topic_id)
		return
	last_topic_id = topic_id
	last_slide_index = maxi(0, slide_index)
	var data := {
		"topic_id": last_topic_id,
		"slide_index": last_slide_index,
		"class_id": selected_class_id,
		"subject_id": selected_subject_id,
		"medium": selected_medium,
	}
	var tmp_path := RESUME_PATH + ".tmp"
	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		push_error("GameSession: cannot write resume data to %s." % tmp_path)
		return
	file.store_string(JSON.stringify(data))
	file.close()
	var dir := DirAccess.open("user://")
	if dir == null:
		push_error("GameSession: cannot open user data directory.")
		return
	if dir.file_exists(RESUME_PATH):
		var remove_error := dir.remove(RESUME_PATH)
		if remove_error != OK:
			push_error("GameSession: cannot replace resume data (%s)." % remove_error)
			return
	var rename_error := dir.rename(tmp_path.get_file(), RESUME_PATH.get_file())
	if rename_error != OK:
		push_error("GameSession: cannot save resume data (%s)." % rename_error)


func _load_resume() -> void:
	if not FileAccess.file_exists(RESUME_PATH):
		return
	var file := FileAccess.open(RESUME_PATH, FileAccess.READ)
	if file == null:
		push_error("GameSession: cannot read resume data from %s." % RESUME_PATH)
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not (parsed is Dictionary):
		push_error("GameSession: resume data is malformed.")
		return
	var data: Dictionary = parsed
	last_topic_id = String(data.get("topic_id", ""))
	last_slide_index = maxi(0, int(data.get("slide_index", 0)))
	selected_class_id = String(data.get("class_id", "grade9"))
	selected_subject_id = String(data.get("subject_id", ""))
	selected_medium = String(data.get("medium", "English"))
	if not has_topic_content(last_topic_id):
		last_topic_id = ""
		last_slide_index = 0


## Stable content path for a topic ID (file may not exist).
func content_path_for(topic_id: String) -> String:
	return "%s/%s.json" % [CONTENT_DIR, topic_id]


## True only when a validated topic JSON actually exists on disk.
## Locked/"Coming soon" topics have no file and must never open fabricated
## content.
func has_topic_content(topic_id: String) -> bool:
	if topic_id.is_empty():
		return false
	return FileAccess.file_exists(content_path_for(topic_id))


## Loads and parses a topic JSON ({} when missing/malformed). Used by the
## world to read optional sections like `world_activity` without duplicating
## file handling.
func load_topic_data(topic_id: String) -> Dictionary:
	var path := content_path_for(topic_id)
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	return parsed if parsed is Dictionary else {}


## A station covers a topic family: an exact ID match, or a sub-topic of it
## (e.g. station "math.u01.real-numbers" is a spawn target for the menu's
## "math.u01.real-numbers.rational-irrational-combination" card).
func matches_station(selected_id: String, station_topic_id: String) -> bool:
	if selected_id.is_empty() or station_topic_id.is_empty():
		return false
	return selected_id == station_topic_id \
		or selected_id.begins_with(station_topic_id + ".")
