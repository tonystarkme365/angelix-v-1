class_name LessonRenderer extends Control

## Simple lesson animation renderer for number line and visual concepts

@export var min_value: float = -4.0
@export var max_value: float = 4.0
@export var line_color: Color = Color(0.85, 0.88, 1.0)
@export var tick_color: Color = Color(0.6, 0.65, 0.8)
@export var rational_color: Color = Color(0.3, 0.85, 0.6)
@export var irrational_color: Color = Color(1.0, 0.72, 0.25)
@export var marker_color: Color = Color(1.0, 0.45, 0.45)

var current_actions: Array = []
var action_progress: float = 0.0

func _ready():
	set_process(true)

func play():
	set_process(true)

func pause():
	set_process(false)

func step():
	# Step one frame
	_process(1.0 / 30.0)

func set_actions(actions: Array):
	current_actions = actions.duplicate()

func _process(delta: float):
	queue_redraw()

func _draw():
	var bounds = get_rect()
	var y = bounds.size.y * 0.62
	var x0 = bounds.size.x * 0.09
	var x1 = bounds.size.x * 0.91
	
	# Draw number line axis
	draw_line(Vector2(0, y), Vector2(size.x, y), Color(0.85, 0.88, 1.0), 3.0)
	draw_line(Vector2(size.x * 0.09, y - 8), Vector2(size.x * 0.09, y + 8), Color(0.85, 0.88, 1.0), 3.0)
	draw_line(Vector2(size.x * 0.91, y - 8), Vector2(size.x * 0.91, y + 8), Color(0.85, 0.88, 1.0), 3.0)
	
	# Draw ticks and labels
	for v in range(int(min_value), int(max_value) + 1):
		var t = (v - min_value) / (max_value - min_value)
		var tx = lerp(size.x * 0.09, size.x * 0.91, t)
		draw_line(Vector2(tx, y - 5), Vector2(tx, y + 5), Color(0.6, 0.65, 0.8), 2.0)
		draw_string(ThemeDB.fallback_font, Vector2(tx - 4, y + 20), str(v), HorizontalAlignment.LEFT, -1, 12, Color(0.75, 0.78, 0.9))
	
	# Draw actions
	for action in current_actions:
		if not action.has("action"):
			continue
		
		var act = action
		var action_type = action.get("action", "").to_string()
		
		match action_type:
			"mark_point":
				var px = _value_to_x(action.get("value", 0.0).as_float())
				draw_circle(Vector2(px, y), 6.0, Color(0.98, 0.72, 0.25))
				draw_string(theme.font, Vector2(px - 8, y - 20), action.get("label", "").to_string(), HorizontalAlignment.LEFT, -1, 12, Color(0.98, 0.72, 0.25))
			
			"highlight_interval":
				var hx0 = _value_to_x(action.get("from", 0.0).as_float())
				var hx1 = _value_to_x(action.get("to", 0.0).as_float())
				draw_rect(Rect2(hx0, y - 10, max(hx1 - hx0, 3), 20), Color(0.4, 0.9, 0.6, 0.35))
				draw_line(Vector2(hx0, y), Vector2(hx1, y), Color(0.4, 0.9, 0.6), 4.5)
			
			"show_number_line":
				# Already drawn above
				pass

func _value_to_x(value: float) -> float:
	var span = max(max_value - min_value, 0.001)
	var t = clamp((value - min_value) / span, 0.0, 1.0)
	return lerp(size.x * 0.09, size.x * 0.91, t)