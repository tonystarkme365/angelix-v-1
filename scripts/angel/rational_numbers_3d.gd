class_name RationalNumbers3D extends Node3D

## 3D Rational Numbers adventure lesson
## A 10-minute guided exploration of the rational number line in 3D space

@export var number_line: NumberLineActivity
@export var station: LearningStation
@export var angel: Node3D
@export var follow_camera: FollowCamera
@export var day_night: DayNightCycle

var _progress: LearningProgress

func _ready():
	if number_line == null:
		number_line = get_node_or_null("NumberLineActivity") as NumberLineActivity
	if station == null:
		station = get_node_or_null("Station") as LearningStation
	if angel == null:
		angel = get_node_or_null("Angel") as Node3D
	if follow_camera == null:
		follow_camera = get_node_or_null("FollowCamera") as FollowCamera
	if day_night == null:
		day_night = get_node_or_null("DayNightCycle") as DayNightCycle
	
	_progress = LearningProgress.new()
	_progress.load_progress()
	
	# Setup number line activity from station's world_activity
	var station_topic = station.get("topic_id") if station else ""
	if station_topic and station_topic != "":
		var topic_data = GameSession.load_topic_data(station_topic)
		if topic_data.has("world_activity") and number_line:
			number_line.setup(topic_data["world_activity"])
	
	if number_line:
		number_line.activity_completed.connect(_on_number_line_completed)
		number_line.open_lesson_requested.connect(_on_open_lesson_requested)
		number_line.task_changed.connect(_on_task_changed)
	
	# Setup follow camera on Angel
	if follow_camera and angel:
		follow_camera.set_target(angel)
	
	# Setup day/night cycle
	var sun = get_node_or_null("DirectionalLight3D")
	var env = get_node_or_null("Environment")
	if day_night and sun and env:
		day_night.setup(sun, env)
	
	# Start with first task
	if number_line:
		number_line.call_deferred("marker_right")

func _on_number_line_completed():
	print("Number line activity completed! Opening lesson presentation...")
	_open_lesson_presentation()

func _on_open_lesson_requested():
	_open_lesson_presentation()

func _on_task_changed(prompt: String):
	print("Task: " + prompt)

func _open_lesson_presentation():
	var topic_id = "math.u01.rational-numbers"
	GameSession.selected_topic_id = topic_id
	GameSession.save_resume_position(topic_id, 0)
	GameSession.resume_pending = false
	get_tree().change_scene_to_file("res://scenes/lesson_presentation.tscn")

func _notification(what: int):
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_WM_GO_BACK_REQUEST:
		# Return to menu
		get_tree().change_scene_to_file("res://scenes/ui_menu.tscn")