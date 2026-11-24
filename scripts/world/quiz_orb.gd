class_name QuizOrb extends Area3D

## A walk-to / tap true-false marker on the in-world number line
## Target, statement, answer, and feedback are all data-driven

[Signal]
Signal Answered(orb: QuizOrb)

@export var Value: float = 0.0
@export var Statement: String = ""
@export var IsTrue: bool = false
@export var Explain: String = ""

## Set by the activity: maps this orb's value to a world X position
@export var ValueToX: Callable

private var _answered: bool = false
private var _mesh: MeshInstance3D
private var _label: Label3D

func _ready():
    _mesh = GetNode<MeshInstance3D>("Mesh")
    _label = GetNode<Label3D>("Label")
    Monitoring = true
    if ValueToX.IsValid():
        Position = Vector3(ValueToX.Call(Value).AsSingle(), Position.Y, Position.Z)
    Position = Vector3(Position.X, 0.9, Position.Z)
    SetFloatingText(Statement.IsEmpty() ? "True or false?" : Statement)
    BodyEntered.Connect(_OnBodyEntered)

func SetFloatingText(text: String):
    _label.Text = text

func _OnBodyEntered(body: Node3D):
    if _answered or not body.IsInGroup("player"):
        return
    _answered = true
    _ShowResult()

func _ShowResult():
    var col = IsTrue ? ColOrbOk : ColOrbBad
    var m = StandardMaterial3D.New()
    m.AlbedoColor = col
    m.EmissionEnabled = true
    m.Emission = col
    m.EmissionEnergyMultiplier = 1.4
    _mesh.MaterialOverride = m
    _label.Text = Explain
    # Node3D has no modulate: pop-shrink the orb and fade the label instead
    var tw = CreateTween()
    tw.TweenInterval(4.0)
    tw.SetParallel(true)
    tw.TweenProperty(self, "scale", Vector3.One * 0.05, 0.6)
    tw.TweenProperty(_label, "modulate:a", 0.0, 0.6)
    tw.Chain().TweenCallback(QueueFree.Call)
    EmitSignal("Answered", this)