class_name LessonIsland extends Node2D

## Procedural lesson island with instant teleport camera and living Angel

@tool

@export var lesson_id: String = ""
@export var island_theme: String = "rational_numbers"

var angel: AngelCompanion
var camera: Camera2D
var island_root: Node2D
var content_root: Node2D
var ui_root: CanvasLayer

var topic_data: Dictionary = {}
var lesson_phase: int = 0  # 0=intro, 1=teaching, 2=practice, 3=quiz, 4=score

## Island themes
const THEMES = {
    "rational_numbers": {
        "name": "Desert of Rational Dunes",
        "palette": [Color(0.95, 0.85, 0.65), Color(0.9, 0.75, 0.5), Color(0.8, 0.65, 0.4)],
        "particles": "sand_dust",
        "ambient_sound": "wind_desert"
    },
    "irrational_numbers": {
        "name": "Crystal Caves of Irrational",
        "palette": [Color(0.4, 0.6, 0.9), Color(0.3, 0.5, 0.8), Color(0.2, 0.4, 0.7)],
        "particles": "crystal_sparkle",
        "ambient_sound": "cave_echo"
    },
    "radicals": {
        "name": "Radical Roots Garden",
        "palette": [Color(0.4, 0.8, 0.5), Color(0.3, 0.7, 0.4), Color(0.2, 0.6, 0.3)],
        "particles": "leaf_drift",
        "ambient_sound": "forest_breeze"
    },
    "default": {
        "name": "Knowledge Island",
        "palette": [Color(0.6, 0.7, 0.9), Color(0.5, 0.6, 0.8), Color(0.4, 0.5, 0.7)],
        "particles": "magic_sparkle",
        "ambient_sound": "magic_hum"
    }
}

func _ready():
    _setup_nodes()
    _apply_theme()
    _load_topic_data()
    _setup_camera()
    _setup_ui()

func _setup_nodes():
    island_root = Node2D.new()
    island_root.name = "IslandRoot"
    add_child(island_root)
    
    content_root = Node2D.new()
    content_root.name = "ContentRoot"
    island_root.add_child(content_root)
    
    ui_root = CanvasLayer.new()
    ui_root.name = "UIRoot"
    ui_root.layer = 10
    add_child(ui_root)
    
    camera = Camera2D.new()
    camera.name = "IslandCamera"
    camera.current = true
    add_child(camera)
    
    # Angel spawn point
    var angel_pos = Vector2(0, -50)

func _apply_theme():
    var theme = THEMES.get(island_theme, THEMES["default"])
    modulate = Color(1, 1, 1, 1)
    
    # Sky gradient background
    var sky = ColorRect.new()
    sky.name = "SkyGradient"
    sky.size = Vector2(1920, 1080)
    sky.modulate = theme.palette[0]
    add_child(sky)
    sky.move_to_back()
    
    # Ground
    var ground = ColorRect.new()
    ground.name = "Ground"
    ground.size = Vector2(1920, 200)
    ground.position = Vector2(0, 880)
    ground.color = theme.palette[2]
    add_child(ground)

func _load_topic_data():
    if lesson_id != "":
        var session = get_node_or_null("/root/GameSession")
        if session:
            topic_data = session.load_topic_data(lesson_id)
            if topic_data:
                print("LessonIsland: Loaded topic %s" % lesson_id)

func _setup_camera():
    camera.smoothing_enabled = true
    camera.smoothing_speed = 8.0
    camera.limit_smoothing = true
    camera.offset = Vector2(0, 0)

func _setup_ui():
    # Progress indicator
    var progress_bar = ProgressBar.new()
    progress_bar.name = "ProgressBar"
    progress_bar.size = Vector2(300, 12)
    progress_bar.position = Vector2(10, 10)
    progress_bar.max_value = 100
    ui_root.add_child(progress_bar)
    
    # Topic title
    var title = Label.new()
    title.name = "TopicTitle"
    title.position = Vector2(10, 30)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    title.add_theme_font_size_override("font_size", 20)
    title.add_theme_color_override("font_color", Color(0.95, 0.95, 1.0))
    ui_root.add_child(title)
    
    # Progress label
    var progress_label = Label.new()
    progress_label.name = "ProgressLabel"
    progress_label.position = Vector2(10, 55)
    progress_label.add_theme_font_size_override("font_size", 14)
    progress_label.add_theme_color_override("font_color", Color(0.7, 0.75, 0.9))
    ui_root.add_child(progress_label)

func teleport_student(from_menu: bool = true):
    """Instant teleport with cinematic camera rotation to face Angel"""
    if from_menu:
        # Start from far away, rotate camera to face Angel
        _cinematic_entrance()
    else:
        # Direct placement
        _position_camera_on_angel()

func _cinematic_entrance():
    # Start camera far back and high
    camera.global_position = Vector2(0, -800)
    camera.rotation = -PI / 4
    camera.zoom = Vector2(2.0, 2.0)
    
    # Ensure Angel is spawned
    _ensure_angel_spawned()
    
    # Animate camera to Angel
    var tween = create_tween()
    tween.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_QUART)
    tween.set_loops(1)
    
    # Rotate to face Angel
    tween.tween_property(camera, "rotation", 0.0, 2.0)
    
    # Zoom in and center on Angel
    tween.parallel().tween_property(camera, "zoom", Vector2(1.0, 1.0), 2.0)
    tween.parallel().tween_property(camera, "global_position", angel.global_position, 2.0)
    
    # Trigger Angel greeting after camera settles
    tween.parallel().tween_callback(_on_camera_settled).set_delay(1.8)

func _position_camera_on_angel():
    _ensure_angel_spawned()
    camera.global_position = angel.global_position
    camera.rotation = 0

func _ensure_angel_spawned():
    if not angel or not is_instance_valid(angel):
        var angel_scene = load("res://scenes/angel.tscn")
        if angel_scene:
            angel = angel_scene.instantiate()
            angel.name = "AngelCompanion"
            island_root.add_child(angel)
            angel.global_position = Vector2(0, -50)
            
            # Setup Angel
            angel.set_student_name(get_student_name())
            angel.set_trust_level(get_trust_level())
            angel.face_camera(camera)
    
    # Add speech bubble if not present
    if not angel.get_node_or_null("SpeechBubble"):
        var bubble_scene = load("res://scenes/speech_bubble.tscn")
        if bubble_scene:
            var bubble = bubble_scene.instantiate()
            bubble.name = "SpeechBubble"
            angel.add_child(bubble)

func _on_camera_settled():
    if angel:
        var topic_title = topic_data.get("title", "Lesson").toString()
        angel.greet_student(get_student_name())
        angel.speak("خوش آمدید! آج ہم %s سیکھیں گے۔ چلو شروع کرتے ہیں۔" % topic_title, "happy", 4.0)

func get_student_name() -> String:
    var session = get_node_or_null("/root/GameSession")
    return session.selected_topic_id if session else "دوست"

func get_trust_level() -> float:
    var progress = get_node_or_null("/root/LearningProgress")
    if progress and progress.LoadProgress():
        var topic = progress.GetTopic(lesson_id)
        return topic.get("mastered", false) ? 1.0 : 0.0
    return 0.0

func _process(delta):
    # Update UI progress
    var progress_bar = ui_root.get_node_or_null("ProgressBar")
    var progress_label = ui_root.get_node_or_null("ProgressLabel")
    var title_label = ui_root.get_node_or_null("TopicTitle")
    
    if title_label and topic_data.has("title"):
        title_label.text = topic_data["title"].toString()
    
    if progress_bar and progress_label:
        # Calculate progress based on lesson phase
        var progress_map = {0: 10, 1: 35, 2: 65, 3: 90, 4: 100}
        var prog = progress_map.get(lesson_phase, 0)
        progress_bar.value = prog
        progress_label.text = "Progress: %d%%" % prog

func advance_phase():
    lesson_phase += 1
    if lesson_phase > 4:
        lesson_phase = 4
    _on_phase_changed()

func _on_phase_changed():
    match lesson_phase:
        1: _start_teaching_phase()
        2: _start_practice_phase()
        3: _start_quiz_phase()
        4: _show_score()

func _start_teaching_phase():
    if angel:
        angel.speak("چلو شروع کرتے ہیں۔ پہلے سمجھتے ہیں کہ ناطق اور غیر ناطق اعداد کیا ہیں۔", "thinking")

func _start_practice_phase():
    if angel:
        angel.speak("اب آپ کی باری ہے! مشق کریں۔", "happy")

func _start_quiz_phase():
    if angel:
        angel.speak("اب چیوٹئز! تین سوالات ہیں۔ تیار ہو؟", "excited")

func _show_score():
    if angel:
        angel.speak("شاندار! تم نے مکمل کر لیا۔ اسکور دیکھیں۔", "excited")