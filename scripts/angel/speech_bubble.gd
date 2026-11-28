extends Control
class_name SpeechBubble

## Foggy/glassy speech bubble with custom shader
## No typewriter effect - instant appearance with foggy/glassy render

## Bubble styles
enum BubbleStyle {
	THINKING = 0,    # Thought bubble (cloud-like)
	SPEAKING = 1,    # Speech bubble (pointed)
	EXCITED = 2,     # Excited bubble (star-like)
	NEUTRAL = 3      # Neutral bubble (rounded rectangle)
}

## Mood colors for bubble tint
const MOOD_COLORS = {
	"happy": Color(0.30, 0.85, 0.60, 0.88),
	"excited": Color(0.98, 0.72, 0.25, 0.88),
	"thinking": Color(0.55, 0.75, 1.00, 0.88),
	"neutral": Color(0.92, 0.94, 1.00, 0.88),
	"sad": Color(0.60, 0.70, 0.90, 0.88),
	"frustrated": Color(0.95, 0.50, 0.40, 0.88)
}

@export var bubble_style: int = BubbleStyle.SPEAKING
@export var padding: Vector2 = Vector2(16, 12)
@export var corner_radius: float = 16.0
@export var tail_size: float = 24.0
@export var tail_position: float = 0.5  # 0.0 = left, 0.5 = center, 1.0 = right

## Shader material for foggy effect
@onready var _shader_material: ShaderMaterial = preload("res://shaders/speech_bubble_foggy.gdshader").new()

## Internal nodes
var _background: Panel = null
var _text_label: RichTextLabel = null
var _tail: Polygon2D = null
var _current_mood: String = "neutral"
var _target_text: String = ""
var _typewriter_tween: Tween = null
var _show_animation: Tween = null

## Called when bubble is added to scene
func _ready() -> void:
	_setup_ui()
	hide()

## Set up the bubble UI
func _setup_ui() -> void:
	# Background panel with foggy shader
	_background = Panel.new()
	_background.set_anchors_and_offsets_preset(Control.LayoutPreset.PRESET_FULL_RECT)
	_background.add_theme_stylebox_override("panel", _create_shader_stylebox())
	add_child(_background)
	
# Text label with RichTextLabel for BBCode support
	_text_label = RichTextLabel.new()
	_text_label.bbcode_enabled = true
	_text_label.fit_content = true
	_text_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_text_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text_label.set_anchors_and_offsets_preset(Control.LayoutPreset.PRESET_FULL_RECT)
	_text_label.offset_left = 16
	_text_label.offset_top = 12
	_text_label.offset_right = -16
	_text_label.offset_bottom = -12
	_text_label.add_theme_font_size_override("normal_font_size", 16)
	_text_label.add_theme_color_override("default_color", Color(0.15, 0.15, 0.25, 1))
	add_child(_text_label)
	
	# Tail polygon
	_tail = Polygon2D.new()
	_tail.color = Color(0.92, 0.94, 1.0, 0.88)
	add_child(_tail)
	
	# Apply initial style
	_update_tail()

## Create stylebox with foggy shader
func _create_shader_stylebox() -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.92, 0.94, 1.0, 0.88)
	style.corner_radius_top_left = 20
	style.corner_radius_top_right = 20
	style.corner_radius_bottom_right = 20
	style.corner_radius_bottom_left = 20
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.1)
	style.shadow_size = 8
	style.shadow_offset = Vector2(0, 4)
	return style

## Show the speech bubble with text and mood
func show_bubble(text: String, mood: String = "neutral", style: int = BubbleStyle.SPEAKING) -> void:
	bubble_style = style
	_current_mood = mood
	_target_text = text
	
	# Set text (instant, no typewriter per vision)
	_text_label.bbcode_enabled = true
	_text_label.bbcode_text = text
	
	# Update mood color
	var mood_color = MOOD_COLORS.get(mood, MOOD_COLORS["neutral"])
	_modulate_bubble(mood_color)
	
	# Update tail color
	_tail.color = Color(mood_color.r, mood_color.g, mood_color.b, 0.88)
	
	# Show with animation
	show()
	_play_show_animation()

## Hide the bubble
func hide_bubble() -> void:
	if _show_animation != null and _show_animation.is_valid():
		_show_animation.kill()
	_show_animation = create_tween()
	_show_animation.tween_property(self, "modulate:a", 0.0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_show_animation.tween_callback(Callable(self, "hide").bind())
	await _show_animation.finished

## Update bubble mood
func set_mood(mood: String) -> void:
	_current_mood = mood
	var mood_color = MOOD_COLORS.get(mood, MOOD_COLORS["neutral"])
	_modulate_bubble(mood_color)
	_tail.color = Color(mood_color.r, mood_color.g, mood_color.b, 0.88)

## Set bubble style
func set_style(style: int) -> void:
	bubble_style = style
	_update_tail()

## Modulate bubble color based on mood
func _modulate_bubble(color: Color) -> void:
	var style = _background.get_theme_stylebox("panel")
	if style:
		style.bg_color = color
		_background.add_theme_stylebox_override("panel", style)

## Update tail polygon based on style
func _update_tail() -> void:
	var size = Vector2(400, 200)  # Will be updated in _resize_tail
	_resize_tail()

func _resize_tail() -> void:
	var rect = Rect2(Vector2.ZERO, _background.size)
	var points = PackedVector2Array()
	
	if bubble_style == BubbleStyle.THINKING:
		# Cloud-like tail (three small circles)
		var cx = rect.size.x * tail_position
		var cy = rect.size.y
		points.append(Vector2(cx - 15, cy))
		points.append(Vector2(cx, cy + 15))
		points.append(Vector2(cx + 15, cy))
	elif bubble_style == BubbleStyle.EXCITED:
		# Star-like tail (pointed star)
		var cx = rect.size.x * tail_position
		var cy = rect.size.y
		points.append(Vector2(cx - 20, cy))
		points.append(Vector2(cx, cy + 25))
		points.append(Vector2(cx + 20, cy))
	else:
		# Standard speech bubble tail
		var cx = rect.size.x * tail_position
		var cy = rect.size.y
		points.append(Vector2(cx - tail_size * 0.5, cy))
		points.append(Vector2(cx, cy + tail_size))
		points.append(Vector2(cx + tail_size * 0.5, cy))
	
	_tail.polygon = points

func _on_resize() -> void:
	_resize_tail()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_resize_tail()

## Play show animation (fade in + slight scale)
func _play_show_animation() -> void:
	modulate = Color(1, 1, 1, 0)
	scale = Vector2(0.9, 0.9)
	
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	# Gentle bob animation
	var bob_tween = create_tween().set_loops()
	bob_tween.tween_property(self, "position:y", position.y - 3.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob_tween.tween_property(self, "position:y", position.y, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

## Update position and size for content
func update_for_content(text: String, max_width: float = 300.0) -> void:
	_text_label.custom_minimum_size = Vector2(max_width - 32, 0)
	_text_label.bbcode_text = _target_text
	
	# Force layout update
	call_deferred("_update_size")

func _update_size() -> void:
	var text_size = _text_label.get_rect().size
	var new_size = Vector2(text_size.x + 32, text_size.y + 24)
	
	# Clamp to reasonable bounds
	new_size.x = clamp(new_size.x, 150.0, 400.0)
	new_size.y = clamp(new_size.y, 60.0, 200.0)
	
	custom_minimum_size = new_size
	size = new_size
	
	# Reposition tail
	_resize_tail()

## Static factory method for easy creation
static func create(text: String, mood: String = "neutral", style: int = BubbleStyle.SPEAKING) -> SpeechBubble:
	var bubble = SpeechBubble.new()
	bubble.show_bubble(text, mood, style)
	return bubble