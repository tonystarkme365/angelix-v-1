class_name NumberLineActivity
extends Node2D

## In-world Real Numbers activity at the Math Meadows station
## Builds a world-space number line from a topic JSON's optional `world_activity` section
## All geometry uses Godot 2D primitives: ColorRect, Polygon2D, Label

signal activity_completed
signal open_lesson_requested
signal task_changed(prompt: String)

const OrbScene = "res://scenes/quiz_orb.tscn"

const COL_BAR = Color(0.85, 0.9, 1.0)
const COL_TICK = Color(0.6, 0.68, 0.9)
const COL_RATIONAL = Color(0.3, 0.85, 0.6)
const COL_IRRATIONAL = Color(1.0, 0.72, 0.25)
const COL_MARKER = Color(1.0, 0.45, 0.45)
const COL_ORB_OK = Color(0.4, 0.9, 0.6)
const COL_ORB_BAD = Color(0.95, 0.45, 0.45)

@export var marker_step: float = 0.25

var _cfg: Dictionary = {}
var _marker_tasks: Array = []
var _task_index: int = -1
var _marker_value: float = 0.0
var _tasks_done: int = 0

var _spawned: Array = []
var _line_x0: float = -6.0
var _line_x1: float = 6.0

@onready var _status: Label = $Status
@onready var _marker: Node2D = $Marker
@onready var _marker_label: Label = $Marker/MarkerLabel

func _ready() -> void:
	_line_x0 = -6.0
	_line_x1 = 6.0

## cfg: the parsed `world_activity` Dictionary (may be empty/invalid)
func setup(cfg: Variant) -> void:
	_cfg.clear()
	_marker_tasks.clear()
	
	if not (cfg is Dictionary):
		push_error("NumberLineActivity: world_activity is not a Dictionary; using fallback.")
		_build_fallback()
		return
	
	var d = cfg
	var nl = d.get("number_line", {})
	if not (nl is Dictionary):
		push_error("NumberLineActivity: number_line section invalid; using fallback.")
		_build_fallback()
		return
	
	var nld = nl
	var mn = nld.get("min_value", -4.0)
	var mx = nld.get("max_value", 4.0)
	if is_nan(mn) or is_nan(mx) or not (mn < mx) or abs(mn) > 100.0 or abs(mx) > 100.0:
		push_error("NumberLineActivity: number_line range invalid (%f..%f); using fallback." % [mn, mx])
		_build_fallback()
		return
	
	if d.has("marker_tasks") and d["marker_tasks"] is Array:
		for t in d["marker_tasks"]:
			if t is Dictionary and _valid_task(t):
				_marker_tasks.append(t)
			else:
				push_error("NumberLineActivity: invalid marker task skipped: " + str(t))
	
	if _marker_tasks.size() == 0:
		push_error("NumberLineActivity: no valid marker tasks; using fallback tasks.")
		_marker_tasks = _fallback_tasks()
	
	_cfg = d
	_rebuild()

func _valid_task(t: Dictionary) -> bool:
	if not t.has("target_value") or not (t["target_value"] is float or t["target_value"] is int):
		return false
	if not t.has("tolerance") or not (t["tolerance"] is float or t["tolerance"] is int) or t["tolerance"] <= 0.0:
		return false
	return not t.get("id", "").is_empty() and not t.get("prompt", "").is_empty()

func _fallback_tasks() -> Array:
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

func _build_fallback() -> void:
	_cfg.clear()
	_marker_tasks = _fallback_tasks()
	_rebuild()

func _rebuild() -> void:
	for node in _spawned:
		if is_instance_valid(node):
			node.queue_free()
	_spawned.clear()
	_task_index = -1
	_tasks_done = 0
	
	var nld = _cfg.get("number_line", {})
	var mn = nld.get("min_value", -4.0)
	var mx = nld.get("max_value", 4.0)
	
	# --- Bar ---
	var bar = ColorRect.new()
	bar.color = COL_BAR
	bar.size = Vector2(_line_x1 - _line_x0, 0.12)
	bar.position = Vector2(_line_x0, -0.06)
	add_child(bar)
	_spawned.append(bar)
	
	# --- Ticks + number labels -4..4 ---
	for n in range(-4, 5):
		var x = _value_to_x(n, mn, mx)
		var tick = ColorRect.new()
		tick.color = COL_TICK
		tick.size = Vector2(0.08, 0.5)
		tick.position = Vector2(x - 0.04, 0.2)
		add_child(tick)
		_spawned.append(tick)
		
		var lbl = Label.new()
		lbl.text = str(n)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 24)
		lbl.position = Vector2(x, -0.55)
		lbl.modulate = Color(0.92, 0.95, 1.0)
		add_child(lbl)
		_spawned.append(lbl)
	
	# --- Marker (student moves this) ---
	_marker = Node2D.new()
	_marker.position = Vector2(_value_to_x(0.0, mn, mx), 0.7)
	add_child(_marker)
	_spawned.append(_marker)
	
	var cone = Polygon2D.new()
	cone.polygon = PackedVector2Array([Vector2(-0.28, 0), Vector2(0, -0.7), Vector2(0.28, 0)])
	cone.color = COL_MARKER
	cone.material = ShaderMaterial.new()
	cone.material.shader = Shader.new()
	cone.material.shader.code = """
		shader_type canvas_item;
		void fragment() {
			COLOR = vec4(1.0, 0.45, 0.45, 1.0);
			COLOR.rgb *= 1.6;
		}
	"""
	_marker.add_child(cone)
	
	_marker_label = Label.new()
	_marker_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_marker_label.add_theme_font_size_override("font_size", 24)
	_marker_label.position = Vector2(0, 0.85)
	_marker_label.modulate = COL_MARKER
	_marker_label.outline_size = 10
	_marker.add_child(_marker_label)
	_marker_value = 0.0
	_update_marker_label()
	
	# --- Quiz orbs from data ---
	var orbs = _cfg.get("quiz_orbs", [])
	var orb_scene = ResourceLoader.load(OrbScene)
	if orbs is Array:
		for od in orbs:
			if not (od is Dictionary):
				push_error("NumberLineActivity: invalid quiz orb skipped.")
				continue
			var orb_cfg = od
			if not orb_cfg.has("value") or not (orb_cfg["value"] is float or orb_cfg["value"] is int):
				push_error("NumberLineActivity: orb '%s' has no numeric value; skipped." % [orb_cfg.get("id", "?")])
				continue
			var orb = orb_scene.instantiate()
			orb.value = orb_cfg.get("value", 0.0)
			orb.statement = orb_cfg.get("statement", "")
			orb.is_true = orb_cfg.get("is_true", false)
			orb.explain = orb_cfg.get("explain", "")
			orb.value_to_x = Callable(_value_to_x).bind(mn, mx)
			add_child(orb)
			orb.answered.connect(_on_orb_answered)
			_spawned.append(orb)
	
	_next_task()

func _value_to_x(value: float, mn: float = -4.0, mx: float = 4.0) -> float:
	var t = (value - mn) / (mx - mn)
	return lerp(_line_x0, _line_x1, t)

func _update_marker_label() -> void:
	_marker_label.text = "%.2f" % _marker_value

# ------------------------------------------------------------ task flow

func _next_task() -> void:
	_task_index += 1
	if _task_index >= _marker_tasks.size():
		_status.text = "Number line mastered! Open the lesson for the quiz."
		emit_signal("activity_completed")
		return
	
	var task = _marker_tasks[_task_index]
	_status.text = task.get("prompt", "")
	emit_signal("task_changed", task.get("prompt", ""))
	_update_marker_label()

func marker_left() -> void:
	_move_marker(-marker_step)

func marker_right() -> void:
	_move_marker(marker_step)

func _move_marker(delta_value: float) -> void:
	var nld = _cfg.get("number_line", {})
	var mn = nld.get("min_value", -4.0)
	var mx = nld.get("max_value", 4.0)
	_marker_value = clamp(_marker_value + delta_value, mn, mx)
	_marker.position = Vector2(_value_to_x(_marker_value, mn, mx), _marker.position.y)
	_update_marker_label()

func submit_marker() -> void:
	if _task_index < 0 or _task_index >= _marker_tasks.size():
		return
	
	var task = _marker_tasks[_task_index]
	var target = task.get("target_value", 0.0)
	var tol = task.get("tolerance", 0.2)
	var ok = abs(_marker_value - target) <= tol
	var kind = task.get("kind", "rational")
	
	# Leave a persistent dot at the attempted position
	_spawn_result_dot(_marker_value, ok)
	
	var msg = task.get("explain_correct", "") if ok else task.get("explain_wrong", "")
	if not msg.is_empty():
		_status.text = ("Correct! " if ok else "Not quite. ") + msg
		emit_signal("task_changed", _status.text)
	
	if ok:
		_tasks_done += 1
		_spawn_confetti_at(target, kind)
		var timer = get_tree().create_timer(2.2)
		await timer.timeout
		if is_instance_valid(self):
			_next_task()

func _spawn_result_dot(value: float, ok: bool) -> void:
	var nld = _cfg.get("number_line", {})
	var mn = nld.get("min_value", -4.0)
	var mx = nld.get("max_value", 4.0)
	var dot = Polygon2D.new()
	dot.polygon = _create_circle_polygon(0.16)
	dot.position = Vector2(_value_to_x(value, mn, mx), 0.12)
	var col = COL_ORB_OK if ok else COL_ORB_BAD
	dot.color = col
	add_child(dot)
	_spawned.append(dot)

func _spawn_confetti_at(value: float, kind: String) -> void:
	var col = COL_RATIONAL if kind == "rational" else COL_IRRATIONAL
	var ring = Polygon2D.new()
	ring.polygon = _create_circle_polygon(0.45)
	ring.position = Vector2(_value_to_x(value), 0.9)
	ring.scale = Vector2(0.2, 0.2)
	ring.color = col
	var mat = CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	ring.material = mat
	add_child(ring)
	_spawned.append(ring)
	var tw = ring.create_tween()
	tw.tween_property(ring, "scale", Vector2(1, 1), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _create_circle_polygon(radius: float, segments: int = 16) -> PackedVector2Array:
	var points = PackedVector2Array()
	for i in range(segments):
		var angle = (2.0 * PI * i) / segments
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	return points

func _on_orb_answered(orb) -> void:
	# Orb answers count as progress pings; the quiz itself lives in the lesson.
	pass

## True when every marker task has been completed (drives station mastery UI)
func is_completed() -> bool:
	return _tasks_done >= _marker_tasks.size() and _marker_tasks.size() > 0

## Cheap celebratory pulse on the whole activity when the lesson quiz passes
func celebrate() -> void:
	_spawn_confetti_at(0.0, "irrational")