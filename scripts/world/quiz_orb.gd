class_name QuizOrb extends Area3D

## A walk-to / tap true-false marker on the in-world number line
## Target, statement, answer, and feedback are all data-driven

@export var value: float = 0.0
@export var statement: String = ""
@export var is_true: bool = false
@export var explain: String = ""

## Set by the activity: maps this orb's value to a world X position
@export var value_to_x: Callable

signal answered

var _answered: bool = false
var _mesh: MeshInstance3D
var _label: Label3D

func _ready():
	_mesh = get_node("Mesh")
	_label = get_node("Label")
	monitoring = true
	if value_to_x.is_valid():
		position.x = value_to_x.call(value)
	position.y = 0.9
	set_floating_text(statement if statement != "" else "True or false?")
	body_entered.connect(_on_body_entered)

func set_floating_text(text: String):
	_label.text = text

func _on_body_entered(body: Node3D):
	if _answered or not body.is_in_group("player"):
		return
	_answered = true
	_show_result()

func _show_result():
	var col = Color(0.4, 0.9, 0.6) if is_true else Color(1.0, 0.45, 0.45)
	var m = StandardMaterial3D.new()
	m.albedo_color = col
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 1.4
	_mesh.material_override = m
	_label.text = explain
	var tw = create_tween()
	tw.tween_interval(4.0)
	tw.set_parallel(true)
	tw.tween_property(self, "scale", Vector3.ONE * 0.05, 0.6)
	tw.tween_property(_label, "modulate:a", 0.0, 0.6)
	tw.chain().tween_callback(queue_free.call)
	emit_signal("answered", self)