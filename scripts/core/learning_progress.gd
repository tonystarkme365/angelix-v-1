class_name LearningProgress extends RefCounted

## Versioned offline progress store, saved as JSON under user://
## File: user://learning_progress.json
## Safety contract: missing/malformed/older-schema file never blocks starting a lesson
## Saves are atomic (tmp file + rename). Keyed by stable topic ID.

const SAVE_PATH = "user://learning_progress.json"
const SCHEMA_VERSION = 2
const XP_PER_CORRECT = 2
const XP_FIRST_COMPLETION = 50
const XP_MASTERY_BONUS = 30

var topics: Dictionary = {}  # topic_id -> entry dict

## Loads the save file, tolerating missing/malformed/older data
func load_progress() -> bool:
	topics.clear()
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return false
	
	var raw = f.get_as_text()
	f.close()
	
	var parsed = JSON.parse_string(raw)
	if not (parsed is Dictionary):
		return false
	
	var root = parsed
	var ver = int(root.get("schema_version", 0))
	if ver > SCHEMA_VERSION:
		return false
	
	if not root.has("topics") or not (root["topics"] is Dictionary):
		return false
	
	var topics_dict = root["topics"]
	for kvp in topics_dict:
		if kvp.value is Dictionary:
			topics[String(kvp.key)] = _sanitize_entry(kvp.value, String(kvp.key))
	
	return true

func _sanitize_entry(entry: Dictionary, topic_id: String) -> Dictionary:
	return {
		"topic_id": String(entry.get("topic_id", topic_id)),
		"attempt_count": max(0, int(entry.get("attempt_count", 0))),
		"latest_score": clamp(int(entry.get("latest_score", 0)), 0, 3),
		"best_score": clamp(int(entry.get("best_score", 0)), 0, 3),
		"mastered": bool(entry.get("mastered", false)),
		"last_attempt_ms": max(0, int(entry.get("last_attempt_ms", 0))),
		"activity_done": bool(entry.get("activity_done", false)),
		"xp": max(0, int(entry.get("xp", 0))),
		"first_completion_rewarded": bool(entry.get("first_completion_rewarded", false)),
		"mastery_rewarded": bool(entry.get("mastery_rewarded", false)),
		"latest_understanding": clamp(int(entry.get("latest_understanding", 0)), 0, 100),
		"best_understanding": clamp(int(entry.get("best_understanding", 0)), 0, 100),
		"last_understanding_quiz_percent": clamp(int(entry.get("last_understanding_quiz_percent", 0)), 0, 100),
		"last_understanding_practice_percent": clamp(int(entry.get("last_understanding_practice_percent", 0)), 0, 100),
		"last_understanding_ms": max(0, int(entry.get("last_understanding_ms", 0)))
	}

func save_progress() -> bool:
	var root = {
		"schema_version": SCHEMA_VERSION,
		"topics": topics
	}
	
	var tmp_path = SAVE_PATH + ".tmp"
	var f = FileAccess.open(tmp_path, FileAccess.WRITE)
	if not f:
		push_error("LearningProgress: cannot write " + tmp_path)
		return false
	
	f.store_string(JSON.stringify(root, "  "))
	f.close()
	
	var da = DirAccess.open("user://")
	if da and da.file_exists(SAVE_PATH):
		da.remove(SAVE_PATH)
	var err = da.rename(tmp_path.get_file(), SAVE_PATH.get_file())
	if err != OK:
		push_error("LearningProgress: rename failed (" + str(err) + ")")
		return false
	
	return true

func get_topic(topic_id: String) -> Dictionary:
	if topics.has(topic_id):
		return topics[topic_id]
	
	# Fresh topic gets FULL sanitized field set
	return {
		"topic_id": topic_id,
		"attempt_count": 0,
		"latest_score": 0,
		"best_score": 0,
		"mastered": false,
		"last_attempt_ms": 0,
		"activity_done": false,
		"xp": 0,
		"first_completion_rewarded": false,
		"mastery_rewarded": false,
		"latest_understanding": 0,
		"best_understanding": 0,
		"last_understanding_quiz_percent": 0,
		"last_understanding_practice_percent": 0,
		"last_understanding_ms": 0
	}

## Marks the in-world activity complete for a topic (idempotent)
func set_activity_done(topic_id: String, done: bool):
	var entry = get_topic(topic_id)
	entry["activity_done"] = done
	topics[topic_id] = entry
	save_progress()

## Records one finished quiz attempt (score = correct answers 0..3) and awards XP
## Reward rules:
##   - every attempt earns XP_PER_CORRECT per correct answer (repeatable)
##   - the FIRST completed attempt earns XP_FIRST_COMPLETION exactly once
##   - reaching 3/3 for the first time earns XP_MASTERY_BONUS exactly once
## Replaying a mastered quiz can never re-grant the one-time rewards
## Returns the updated entry (includes "xp_gained" report-only field)
func record_attempt(topic_id: String, score: int) -> Dictionary:
	var entry = get_topic(topic_id)
	var s = clamp(score, 0, 3)
	var was_mastered = bool(entry.get("mastered", false))
	var was_rewarded = bool(entry.get("first_completion_rewarded", false))
	
	entry["attempt_count"] = int(entry.get("attempt_count", 0)) + 1
	entry["latest_score"] = s
	entry["best_score"] = max(int(entry.get("best_score", 0)), s)
	entry["mastered"] = int(entry.get("best_score", 0)) >= 3
	entry["last_attempt_ms"] = int(Time.get_unix_time_from_system() * 1000.0)
	
	var gained = s * 2  # XP_PER_CORRECT
	if not was_rewarded:
		gained += 50  # XP_FIRST_COMPLETION
		entry["first_completion_rewarded"] = true
	if bool(entry.get("mastered", false)) and not was_mastered and not bool(entry.get("mastery_rewarded", false)):
		gained += 30  # XP_MASTERY_BONUS
		entry["mastery_rewarded"] = true
	
	entry["xp"] = int(entry.get("xp", 0)) + gained
	entry["xp_gained"] = gained  # report-only field
	topics[topic_id] = entry
	save_progress()
	return entry

func get_total_xp() -> int:
	var total = 0
	for kvp in topics:
		total += int(kvp.value.get("xp", 0))
	return total

func get_total_stars() -> int:
	var stars = 0
	for kvp in topics:
		if bool(kvp.value.get("mastered", false)):
			stars += 1
	return stars

## Persists one presentation-lesson understanding result (0..100 percent and
## its quiz/practice components). The attempt itself is counted by
## record_attempt; this method only updates the understanding fields.
func record_understanding(topic_id: String, quiz_percent: int, practice_percent: int, understanding_percent: int) -> Dictionary:
	var entry = get_topic(topic_id)
	var quiz = clamp(quiz_percent, 0, 100)
	var practice = clamp(practice_percent, 0, 100)
	var understanding = clamp(understanding_percent, 0, 100)
	
	entry["latest_understanding"] = understanding
	entry["best_understanding"] = max(int(entry.get("best_understanding", 0)), understanding)
	entry["last_understanding_quiz_percent"] = quiz
	entry["last_understanding_practice_percent"] = practice
	entry["last_understanding_ms"] = int(Time.get_unix_time_from_system() * 1000.0)
	topics[topic_id] = entry
	save_progress()
	return entry
