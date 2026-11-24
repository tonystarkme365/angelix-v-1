class_name NumberLineActivity extends Node3D

## In-world Real Numbers activity at the Math Meadows station
## Builds a world-space number line from a topic JSON's optional `world_activity` section
## All geometry is low-poly Godot primitives; no navigation and no extra physics bodies beyond orb triggers

[Signal]
Signal ActivityCompleted
[Signal]
Signal OpenLessonRequested
[Signal]
Signal TaskChanged(Prompt: String)

const OrbScene = "res://scenes/quiz_orb.tscn"

private const Color ColBar = Color(0.85, 0.9, 1.0)
private const Color ColTick = Color(0.6, 0.68, 0.9)
private const Color ColRational = Color(0.3, 0.85, 0.6)
private const Color ColIrrational = Color(1.0, 0.72, 0.25)
private const Color ColMarker = Color(1.0, 0.45, 0.45)
private const Color ColOrbOk = Color(0.4, 0.9, 0.6)
private const Color ColOrbBad = Color(0.95, 0.45, 0.45)

@export var MarkerStep: float = 0.25

var _cfg: Dictionary = {}
var _marker_tasks: Array = []
var _task_index: int = -1
var _marker_value: float = 0.0
var _tasks_done: int = 0

var _spawned: Array = []
var _line_x0: float = -6.0
var _line_x1: float = 6.0

var _status: Label3D
var _marker: Node3D
var _marker_label: Label3D

func _ready():
    _status = GetNode<Label3D>("Status")
    _line_x0 = -6.0
    _line_x1 = 6.0

## cfg: the parsed `world_activity` Dictionary (may be empty/invalid)
func _Setup(cfg: Variant) -> void:
    _cfg.Clear()
    _marker_tasks.Clear()
    
    if not (cfg is Dictionary):
        PushError("NumberLineActivity: world_activity is not a Dictionary; using fallback.")
        _BuildFallback()
        return
    
    var d = cfg
    var nl = d.Get("number_line", {})
    if not (nl is Dictionary):
        PushError("NumberLineActivity: number_line section invalid; using fallback.")
        _BuildFallback()
        return
    
    var nld = nl
    var mn = nld.Get("min_value", -4.0).AsSingle()
    var mx = nld.Get("max_value", 4.0).AsSingle()
    if IsNan(mn) or IsNan(mx) or not (mn < mx) or Abs(mn) > 100.0 or Abs(mx) > 100.0:
        PushError("NumberLineActivity: number_line range invalid (%f..%f); using fallback." % [mn, mx])
        _BuildFallback()
        return
    
    if d.TryGetValue("marker_tasks", Variant()) and cfg["marker_tasks"] is Array:
        var tasks = cfg["marker_tasks"]
        for t in tasks:
            if t is Dictionary and _ValidTask(t):
                _marker_tasks.Append(t)
            else:
                PushError("NumberLineActivity: invalid marker task skipped: " + Str(t))
    
    if _marker_tasks.Size() == 0:
        PushError("NumberLineActivity: no valid marker tasks; using fallback tasks.")
        _marker_tasks = _FallbackTasks()
    
    _cfg = d
    _Rebuild()

func _ValidTask(t: Dictionary) -> bool:
    if not t.TryGetValue("target_value", Variant()) or not (t["target_value"] is float or t["target_value"] is int):
        return false
    if not t.TryGetValue("tolerance", Variant()) or not (t["tolerance"] is float or t["tolerance"] is int) or t["tolerance"] <= 0.0:
        return false
    return not t.get("id", "").is_empty() and not t.get("prompt", "").is_empty()

func _FallbackTasks() -> Array:
    return [
        {
            "id": "activity.task.fallback",
            "prompt": "Content could not be loaded - explore the line!",
            "target_value": 1.0,
            "tolerance": 0.5,
            "kind": "rational",
            "explain_correct": "1 is a real number.",
            "explain_wrong": "Try the middle of the line.",
            "citation": ""
        }
    ]

func _BuildFallback():
    _cfg.Clear()
    _marker_tasks = _FallbackTasks()
    _Rebuild()

func _Rebuild():
    foreach node in _spawned:
        if IsInstanceValid(node):
            node.QueueFree()
    _spawned.Clear()
    _task_index = -1
    _tasks_done = 0
    
    var nld = _cfg.Get("number_line", {}).AsGodotDictionary()
    var mn = nld.Get("min_value", -4.0).AsSingle()
    var mx = nld.Get("max_value", 4.0).AsSingle()
    
    # --- Bar ---
    var bar = MeshInstance3D.New()
    var bar_mesh = BoxMesh.New()
    bar_mesh.Size = Vector3(_line_x1 - _line_x0, 0.12, 0.3)
    bar.Mesh = bar_mesh
    var bar_mat = StandardMaterial3D.New()
    bar_mat.AlbedoColor = ColBar
    bar.MaterialOverride = bar_mat
    AddChild(bar)
    _spawned.Append(bar)
    
    # --- Ticks + number labels -4..4 ---
    for n in Range(-4, 5):
        var x = _ValueToX(n, mn, mx)
        var tick = MeshInstance3D.New()
        var tick_mesh = BoxMesh.New()
        tick_mesh.Size = Vector3(0.08, 0.5, 0.12)
        tick.Mesh = tick_mesh
        tick.Position = Vector3(x, 0.2, 0)
        var tm = StandardMaterial3D.New()
        tm.AlbedoColor = ColTick
        tick.MaterialOverride = tm
        AddChild(tick)
        _spawned.Append(tick)
        
        var lbl = Label3D.New()
        lbl.Text = Str(n)
        lbl.FontSize = 64
        lbl.PixelSize = 0.005
        lbl.Position = Vector3(x, -0.55, 0)
        lbl.Modulate = Color(0.92, 0.95, 1.0)
        lbl.OutlineSize = 12
        AddChild(lbl)
        _spawned.Append(lbl)
    
    # --- Marker (student moves this) ---
    _marker = Node3D.New()
    _marker.Position = Vector3(_ValueToX(0.0, mn, mx), 0.7, 0)
    AddChild(_marker)
    _spawned.Append(_marker)
    
    var cone = MeshInstance3D.New()
    var cone_mesh = CylinderMesh.New()
    cone_mesh.TopRadius = 0.0
    cone_mesh.BottomRadius = 0.28
    cone_mesh.Height = 0.7
    cone.Mesh = cone_mesh
    cone.Rotation = Vector3(PI, 0, 0)
    var cm = StandardMaterial3D.New()
    cm.AlbedoColor = ColMarker
    cm.EmissionEnabled = true
    cm.Emission = ColMarker
    cm.EmissionEnergyMultiplier = 0.6
    cone.MaterialOverride = cm
    _marker.AddChild(cone)
    
    _marker_label = Label3D.New()
    _marker_label.FontSize = 56
    _marker_label.PixelSize = 0.005
    _marker_label.Position = Vector3(0, 0.85, 0)
    _marker_label.Modulate = ColMarker
    _marker_label.OutlineSize = 10
    _marker.AddChild(_marker_label)
    _marker_value = 0.0
    _UpdateMarkerLabel()
    
    # --- Quiz orbs from data ---
    var orbs = _cfg.Get("quiz_orbs", [])
    var orb_scene = ResourceLoader.Load(PackedScene, OrbScene)
    if orbs.VariantType == Variant.Type.Array:
        foreach od in orbs.AsGodotArray():
            if od.VariantType != Variant.Type.Dictionary:
                PushError("NumberLineActivity: invalid quiz orb skipped.")
                continue
            var orb_cfg = od.AsGodotDictionary()
            if not orb_cfg.TryGetValue("value", Variant()) or not (orb_cfg["value"].VariantType == Variant.Type.Float or orb_cfg["value"].VariantType == Variant.Type.Int):
                PushError("NumberLineActivity: orb '%s' has no numeric value; skipped." % [orb_cfg.Get("id", "?")])
                continue
            var orb = orb_scene.Instantiate()
            orb.Value = orb_cfg.Get("value", 0.0).AsSingle()
            orb.Statement = orb_cfg.Get("statement", "").ToString()
            orb.IsTrue = orb_cfg.Get("is_true", false).AsBool()
            orb.Explain = orb_cfg.Get("explain", "").ToString()
            orb.ValueToX = Callable.From(_ValueToX).Bind(mn, mx)
            AddChild(orb)
            orb.Answered.Connect(_OnOrbAnswered)
            _spawned.Append(orb)
    
    _NextTask()

func _ValueToX(value: float, mn: float = -4.0, mx: float = 4.0) -> float:
    var t = (value - mn) / (mx - mn)
    return Lerp(_line_x0, _line_x1, t)

func _UpdateMarkerLabel():
    _marker_label.Text = _marker_value.ToString("0.00")

# ------------------------------------------------------------ task flow

func _NextTask():
    _task_index += 1
    if _task_index >= _marker_tasks.Size():
        _status.Text = "Number line mastered! Open the lesson for the quiz."
        EmitSignal("ActivityCompleted")
        return
    
    var task = _marker_tasks[_task_index]
    _status.Text = task.Get("prompt", "").ToString()
    EmitSignal("TaskChanged", task.Get("prompt", "").ToString())
    _UpdateMarkerLabel()

func MarkerLeft():
    _MoveMarker(-MarkerStep)

func MarkerRight():
    _MoveMarker(MarkerStep)

func _MoveMarker(delta_value: float):
    var nld = _cfg.Get("number_line", {}).AsGodotDictionary()
    var mn = nld.Get("min_value", -4.0).AsSingle()
    var mx = nld.Get("max_value", 4.0).AsSingle()
    _marker_value = Clamp(_marker_value + delta_value, mn, mx)
    _marker.Position = Vector3(_ValueToX(_marker_value, mn, mx), _marker.Position.Y, _marker.Position.Z)
    _UpdateMarkerLabel()

func SubmitMarker():
    if _task_index < 0 or _task_index >= _marker_tasks.Size():
        return
    
    var task = _marker_tasks[_task_index]
    var target = task.Get("target_value", 0.0).AsSingle()
    var tol = task.Get("tolerance", 0.2).AsSingle()
    var ok = Abs(_marker_value - target) <= tol
    var kind = task.Get("kind", "rational").ToString()
    
    # Leave a persistent dot at the attempted position
    _SpawnResultDot(_marker_value, ok)
    
    var msg = ok ? task.Get("explain_correct", "").ToString() : task.Get("explain_wrong", "").ToString()
    if not msg.IsEmpty():
        _status.Text = (ok ? "Correct! " : "Not quite. ") + msg
        EmitSignal("TaskChanged", _status.Text)
    
    if ok:
        _tasks_done += 1
        _SpawnConfettiAt(target, kind)
        var timer = GetTree().CreateTimer(2.2)
        Await(timer, "timeout")
        if IsInstanceValid(this):
            _NextTask()

func _SpawnResultDot(value: float, ok: bool):
    var nld = _cfg.Get("number_line", {}).AsGodotDictionary()
    var mn = nld.Get("min_value", -4.0).AsSingle()
    var mx = nld.Get("max_value", 4.0).AsSingle()
    
    var dot = MeshInstance3D.New()
    var mesh = SphereMesh.New()
    mesh.Radius = 0.16
    mesh.Height = 0.32
    dot.Mesh = mesh
    dot.Position = Vector3(_ValueToX(value, mn, mx), 0.12, 0.55)
    var m = StandardMaterial3D.New()
    m.AlbedoColor = ok ? ColOrbOk : ColOrbBad
    dot.MaterialOverride = m
    AddChild(dot)
    _spawned.Append(dot)

func _SpawnConfettiAt(value: float, kind: String):
    var col = kind == "rational" ? ColRational : ColIrrational
    var ring = MeshInstance3D.New()
    var mesh = TorusMesh.New()
    mesh.InnerRadius = 0.3
    mesh.OuterRadius = 0.45
    ring.Mesh = mesh
    ring.Position = Vector3(_ValueToX(value), 0.9, 0)
    ring.Scale = Vector3.One * 0.2
    var m = StandardMaterial3D.New()
    m.AlbedoColor = col
    m.EmissionEnabled = true
    m.Emission = col
    m.EmissionEnergyMultiplier = 1.5
    ring.MaterialOverride = m
    AddChild(ring)
    _spawned.Append(ring)
    var tw = ring.CreateTween()
    tw.TweenProperty(ring, "scale", Vector3.One, 0.5).SetTrans(Tween.TRANS_BACK).SetEase(Tween.EASE_OUT)

func _OnOrbAnswered(orb):
    # Orb answers count as progress pings; the quiz itself lives in the lesson.
    pass

## True when every marker task has been completed (drives station mastery UI)
func IsCompleted() -> bool:
    return _tasks_done >= _marker_tasks.Size() and _marker_tasks.Size() > 0

## Cheap celebratory pulse on the whole activity when the lesson quiz passes
func Celebrate():
    _SpawnConfettiAt(0.0, "irrational")