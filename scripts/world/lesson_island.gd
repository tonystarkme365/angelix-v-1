extends Node2D
class_name LessonIsland

## Lesson Island base class - procedural island for a specific topic
## Each lesson gets its own island scene with unique theme (Desert of Fractions, Crystal Caves, etc.)

@export var topic_id: String = "math.u01.rational-numbers"
@export var island_theme: String = "Desert of Fractions"

@onready var _camera: Camera2D = $Camera2D
@onready var _angel: CharacterBody2D = $Angel
@onready var _number_line: Node2D = $NumberLineActivity
@onready var _station: Area2D = $LessonStation
@onready var _ui: CanvasLayer = $UI
@onready var _lesson_panel: PanelContainer = $UI/LessonPanel
@onready var _narration: RichTextLabel = $UI/LessonPanel/LessonContent/NarrationLabel
@onready var _chat_row: HBoxContainer = $UI/LessonPanel/LessonContent/ChatRow
@onready var _answer_edit: LineEdit = $UI/LessonPanel/LessonContent/ChatRow/AnswerEdit
@onready var _send_button: Button = $UI/LessonPanel/LessonContent/ChatRow/SendButton
@onready var _listen_button: Button = $UI/LessonPanel/LessonContent/ChatRow/ListenButton
@onready var _quiz_panel: VBoxContainer = $UI/QuizPanel
@onready var _question_label: Label = $UI/QuizPanel/QuestionLabel
@onready var _choices_box: VBoxContainer = $UI/QuizPanel/ChoicesBox
@onready var _quiz_feedback: Label = $UI/QuizPanel/QuizFeedback
@onready var _score_panel: PanelContainer = $UI/ScorePanel
@onready var _score_value: Label = $UI/ScorePanel/ScoreContent/ScoreValue
@onready var _score_detail: Label = $UI/ScorePanel/ScoreContent/ScoreDetail
@onready var _score_next: Label = $UI/ScorePanel/ScoreContent/ScoreNext
@onready var _done_button: Button = $UI/ScorePanel/ScoreContent/DoneButton
@onready var _back_button: Button = $UI/BackButton
@onready var _hint_button: Button = $UI/HintButton
@onready var _play_button: Button = $UI/PlayButton
@onready var _progress_label: Label = $UI/ProgressLabel
@onready var _title_label: Label = $UI/TopBar/TitleLabel
@onready var _close_button: Button = $UI/TopBar/CloseButton

signal lesson_finished

var _presentation: LessonPresentation = null
var _brain: AngelBrain = null
var _ollama: OllamaClient = null
var _voice: VoiceManager = null
var _glossary: GlossaryIntegration = null

func _ready() -> void:
	# Set up camera to follow Angel
	if _camera and is_instance_valid(_angel):
		_camera.set_position(_angel.global_position + Vector2(0, -100))
	
	# Set up UI
	_close_button.pressed.connect(_on_close_pressed)
	_back_button.pressed.connect(_on_back_pressed)
	_hint_button.pressed.connect(_on_hint_pressed)
	_play_button.pressed.connect(_on_play_pressed)
	_send_button.pressed.connect(_on_send_pressed)
	_answer_edit.text_submitted.connect(func(_t: String) -> void: _on_send_pressed())
	_done_button.pressed.connect(_on_close_pressed)
	
	# Load topic data
	_load_topic()
	
	# Initialize presentation
	_init_presentation()
	
	# Show lesson panel
	_show_lesson_panel()
	
	# Start lesson
	if is_instance_valid(_presentation):
		_presentation.presentation_finished.connect(_on_presentation_finished)
		_presentation.start_presentation(topic_id)

func _load_topic() -> void:
	var data = GameSession.load_topic_data(topic_id)
	if data and data is Dictionary:
		print("Loaded topic: ", topic_id)
	else:
		push_error("Failed to load topic data for: ", topic_id)

func _init_presentation() -> void:
	_presentation = LessonPresentation.new()
	_presentation.name = "LessonPresentation"
	add_child(_presentation)
	
	_brain = AngelBrain.new()
	_brain.setup(GameSession.load_topic_data(topic_id))
	
	_ollama = OllamaClient.new()
	add_child(_ollama)
	_ollama.setup("llama3.2:1b", _build_system_prompt())
	
	# Initialize glossary integration
	var glossary = GlossaryIntegration.new()
	add_child(glossary)

func _build_system_prompt() -> String:
	var topic_data = GameSession.load_topic_data(topic_id)
	var title = topic_data.get("title", "this topic").to_string()
	var objectives = topic_data.get("learning_objectives", [])
	var obj_text = ""
	if objectives and objectives.size() > 0:
		obj_text = " Learning goals: " + ", ".join(objectives) + "."
	var verified = JSON.stringify(topic_data.get("verified_facts", []))
	return (
		"You are Angel, a patient and encouraging math tutor for Pakistani students. "
		+ "Speak Urdu (Nastaliq) + English naturally. "
		+ "Teach the topic '%s'.%s "
		+ "Verified facts: %s "
		+ "Rules: (1) Never invent facts. (2) If unsure, say so. (3) Keep answers short. (4) Encourage. (5) Use verified facts."
	) % [title, obj_text, verified]

func _show_lesson_panel() -> void:
	_lesson_panel.visible = true
	_quiz_panel.visible = false
	_score_panel.visible = false

func _on_close_pressed() -> void:
	emit_signal("lesson_finished")
	get_tree().change_scene_to_file("res://scenes/ui_menu.tscn")

func _on_back_pressed() -> void:
	if is_instance_valid(_presentation):
		_presentation.go_back()

func _on_hint_pressed() -> void:
	if is_instance_valid(_presentation):
		_presentation.request_hint()

func _on_play_pressed() -> void:
	if is_instance_valid(_presentation):
		_presentation.toggle_play()

func _on_send_pressed() -> void:
	var text = _answer_edit.text.strip_edges()
	if text.is_empty():
		return
	_answer_edit.clear()
	
	if is_instance_valid(_presentation):
		_presentation.handle_student_input(text)

func _on_presentation_finished() -> void:
	emit_signal("lesson_finished")
	get_tree().change_scene_to_file("res://scenes/ui_menu.tscn")