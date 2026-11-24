class_name SpeechBubble extends Control

## Foggy speech bubble with instant render, mixed Urdu/English support

@export var max_width: float = 320.0
@export var fade_duration: float = 0.25
@export var auto_hide_delay: float = 0.0  # 0 = never auto-hide

var rich_text: RichTextLabel
var bubble_bg: Sprite2D
var current_tween: Tween
var auto_hide_timer: float = 0.0
var visible_text: String = ""
var glossary_db: Dictionary = {}

func _ready():
	rich_text = get_node("Content")
	bubble_bg = get_node("BubbleBackground")
	visible = false
	modulate = Color(1, 1, 1, 0)
	
	# Apply foggy shader to background
	var shader_mat = ShaderMaterial.new()
	shader_mat.shader = load("res://shaders/speech_bubble_foggy.gdshader")
	bubble_bg.material = shader_mat
	
	# Load glossary
	_load_glossary()

func _load_glossary():
	var f = FileAccess.open("user://glossary.json", FileAccess.READ)
	if f:
		var text = f.get_as_text()
		f.close()
		var parsed = JSON.parse_string(text)
		if parsed and parsed is Dictionary:
			glossary_db = parsed.get("terms", {})

func show_bubble(text: String, position: Vector2 = Vector2.ZERO, duration: float = -1.0):
	"""Show bubble instantly with fade-in at given position"""
	if current_tween:
		current_tween.kill()
	
	visible_text = text
	_update_text(text)
	_reposition(position)
	
	visible = true
	current_tween = create_tween()
	current_tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	current_tween.tween_property(self, "modulate:a", 1.0, fade_duration)
	
	if duration > 0 or (auto_hide_delay > 0 and duration == -1):
		auto_hide_timer = duration if duration > 0 else auto_hide_delay
		await get_tree().create_timer(auto_hide_timer).timeout
		hide_bubble()

func hide_bubble():
	if current_tween:
		current_tween.kill()
	current_tween = create_tween()
	current_tween.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUART)
	current_tween.tween_property(self, "modulate:a", 0.0, fade_duration * 0.7)
	current_tween.tween_callback(Callable(self, "set_visible").bind(false))

func _update_text(text: String):
	rich_text.bbcode_enabled = true
	rich_text.clear()
	
	# Use UrduRenderer to segment and render
	var segments = UrduRenderer.segment_mixed_text(text, glossary_db)
	UrduRenderer.append_to_richtext(rich_text, segments)

func _reposition(position: Vector2):
	if position != Vector2.ZERO:
		global_position = position
	# Ensure bubble stays on screen
	var viewport_size = get_viewport_rect().size
	var bubble_size = Vector2(max_width, 120)  # approximate
	var x = clamp(position.x, max_width * 0.5, viewport_size.x - max_width * 0.5)
	var y = clamp(position.y, 80.0, viewport_size.y - 180.0)
	global_position = Vector2(x, y)

func _process(delta):
	if auto_hide_timer > 0:
		auto_hide_timer -= delta
		if auto_hide_timer <= 0:
			hide_bubble()

func set_text_instant(text: String):
	"""Update text without animation"""
	visible_text = text
	_update_text(text)

func set_glossary(db: Dictionary):
	glossary_db = db