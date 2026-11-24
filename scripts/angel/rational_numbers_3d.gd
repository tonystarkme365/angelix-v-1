class_name RationalNumbers3D extends Node3D

## 3D Rational Numbers adventure lesson
## A 10-minute guided exploration of the rational number line in 3D space

private var _number_line: NumberLineActivity
private var _station: LearningStation
private var _angel: AngelCompanion
private var _follow_camera: FollowCamera
private var _day_night: DayNightCycle
private var _progress: LearningProgress

func _ready():
    _number_line = GetNode<NumberLineActivity>("NumberLineActivity")
    _station = GetNode<LearningStation>("Station")
    _angel = GetNode<AngelCompanion>("Angel")
    _follow_camera = GetNode<FollowCamera>("FollowCamera")
    _day_night = GetNode<DayNightCycle>("DayNightCycle")
    
    _progress = LearningProgress.New()
    _progress.LoadProgress()
    
    # Setup number line activity from station's world_activity
    var station_topic = _station.Get("topic_id", "").ToString()
    if not String.IsNullOrEmpty(station_topic):
        var topic_data = GameSession.LoadTopicData(station_topic)
        if topic_data.Has("world_activity"):
            _number_line.Setup(topic_data["world_activity"])
    
    _number_line.ActivityCompleted.Connect(_OnNumberLineCompleted)
    _number_line.OpenLessonRequested.Connect(_OnOpenLessonRequested)
    _number_line.TaskChanged.Connect(_OnTaskChanged)
    
    # Setup follow camera on Angel
    if _follow_camera and _angel:
        _follow_camera.SetTarget(_angel)
    
    # Setup day/night cycle
    var sun = GetNode<DirectionalLight3D>("DirectionalLight3D")
    var env = GetNode<Environment>("Environment")
    if _day_night and sun and env:
        _day_night.Setup(sun, env)
    
    # Start with first task
    _number_line.CallDeferred("MarkerRight")

func _OnNumberLineCompleted():
    Print("Number line activity completed! Opening lesson presentation...")
    _OpenLessonPresentation()

func _OnOpenLessonRequested():
    _OpenLessonPresentation()

func _OnTaskChanged(prompt: String):
    Print("Task: " + prompt)

func _OpenLessonPresentation():
    var topic_id = "math.u01.rational-numbers"
    GameSession.SelectedTopicId = topic_id
    GameSession.SaveResumePosition(topic_id, 0)
    GameSession.ResumePending = false
    GetTree().ChangeSceneToFile("res://scenes/lesson_presentation.tscn")

func _Notification(what: int):
    if what == NotificationWMCloseRequest or what == NotificationWMGoBackRequest:
        # Return to menu
        GetTree().ChangeSceneToFile("res://scenes/ui_menu.tscn")