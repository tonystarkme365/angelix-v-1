@tool
class_name AngelCompanion extends CharacterBody2D

## Living Angel companion - moves, animates, speaks, listens, remembers

## Angel States
enum State {
	IDLE,
	WALK,
	RUN,
	FLY,
	HOVER,
	THINK,
	SPEAK,
	LISTEN,
	CELEBRATE,
	SAD,
	SLEEP,
	GREETING
}

## Personality
enum Personality {
	ENCOURAGING,
	CURIOUS,
	PLAYFUL,
	WISE,
	FRIENDLY
}

@export var walk_speed: float = 100.0
@export var run_speed: float = 180.0
@export var fly_speed: float = 220.0
@export var hover_amplitude: float = 8.0
@export var hover_speed: float = 1.5

@export var personality: int = Personality.FRIENDLY
@export var student_name: String = ""

## State
var current_state: State = State.IDLE
var target_position: Vector2 = Vector2.ZERO
var is_moving: bool = false
var hover_phase: float = 0.0

## Animation
var animation_tree: AnimationTree
var animation_player: AnimationPlayer
var state_machine: AnimationNodeStateMachinePlayback

## Visual
var sprite: AnimatedSprite2D
var speech_bubble: SpeechBubble
var expression_sprite: Sprite2D
var wing_sprite: Sprite2D
var halo_sprite: Sprite2D

## Personality & Memory
var personality_type: int = Personality.FRIENDLY
var trust_level: float = 0.0
var known_facts: Dictionary = {}
var conversation_history: Array = []
var known_topics: Array = []
var student_preferences: Dictionary = {}

## Dialogue
var dialogue_queue: Array = []
var current_dialogue: Dictionary = {}
var awaiting_response: bool = false

## References
var camera: Camera2D

func _ready():
	_setup_nodes()
	_setup_animation_tree()
	_setup_animations()
	add_to_group("angel")

func _setup_nodes():
	# Main body sprite
	sprite = get_node_or_null("BodySprite")
	if not sprite:
		sprite = AnimatedSprite2D.new()
		sprite.name = "BodySprite"
		sprite.z_index = 1
		add_child(sprite)
	
	# Wings
	wing_sprite = get_node_or_null("Wings")
	if not wing_sprite:
		wing_sprite = AnimatedSprite2D.new()
		wing_sprite.name = "Wings"
		wing_sprite.z_index = 0
		add_child(wing_sprite)
	
	# Halo
	halo_sprite = get_node_or_null("Halo")
	if not halo_sprite:
		halo_sprite = Sprite2D.new()
		halo_sprite.name = "Halo"
		halo_sprite.z_index = -1
		halo_sprite.modulate = Color(1, 0.9, 0.5, 0.6)
		add_child(halo_sprite)
	
	# Animation system
	animation_tree = get_node_or_null("AnimationTree")
	if not animation_tree:
		animation_tree = AnimationTree.new()
		animation_tree.name = "AnimationTree"
		add_child(animation_tree)
	
	animation_player = get_node_or_null("AnimationPlayer")
	if not animation_player:
		animation_player = AnimationPlayer.new()
		animation_player.name = "AnimationPlayer"
		add_child(animation_player)
	
	# Speech bubble
	var bubble_scene = load("res://scenes/speech_bubble.tscn")
	if bubble_scene:
		speech_bubble = bubble_scene.instantiate()
		speech_bubble.name = "SpeechBubble"
		add_child(speech_bubble)
		speech_bubble.visible = false
	
	# Expression overlay
	expression_sprite = get_node_or_null("Expression")
	if not expression_sprite:
		expression_sprite = Sprite2D.new()
		expression_sprite.name = "Expression"
		expression_sprite.z_index = 10
		add_child(expression_sprite)
		expression_sprite.visible = false

func _setup_animation_tree():
	# Create AnimationTree with StateMachine
	var root = AnimationNodeStateMachine.new()
	animation_tree.tree_root = root
	
	# Add states
	var states = ["Idle", "Walk", "Fly", "Hover", "Think", "Speak", "Listen", "Celebrate", "Sad", "Greeting", "Sleep"]
	for state_name in states:
		var anim = AnimationNodeAnimation.new()
		anim.animation = state_name.lower()
		root.add_node(state_name, anim, Vector2(randf_range(100, 500), randf_range(100, 300)))
	
	# Set default state
	root.set_start_state("Idle")
	
	# Get state machine playback
	state_machine = animation_tree.get("parameters/playback")
	if state_machine:
		state_machine.start("Idle")
		state_machine.travel("Idle")

func _setup_animations():
	# Create default animations if they don't exist
	if not animation_player.has_animation("idle"):
		_create_default_animations()

func _create_default_animations():
	# Idle animation - subtle breathing
	var idle_anim = Animation.new()
	idle_anim.length = 4.0
	idle_anim.loop_mode = Animation.LOOP_LINEAR
	
	# Body position track
	var pos_track = idle_anim.add_track(Animation.TYPE_POSITION_2D)
	idle_anim.track_set_path(pos_track, "BodySprite:position")
	idle_anim.track_insert_key(pos_track, 0.0, Vector2(0, 0))
	idle_anim.track_insert_key(pos_track, 2.0, Vector2(0, -3))
	idle_anim.track_insert_key(pos_track, 4.0, Vector2(0, 0))
	
	# Wing flap track
	var wing_track = idle_anim.add_track(Animation.TYPE_POSITION_2D)
	idle_anim.track_set_path(wing_track, "Wings:position")
	idle_anim.track_insert_key(wing_track, 0.0, Vector2(0, 0))
	idle_anim.track_insert_key(wing_track, 0.5, Vector2(0, -5))
	idle_anim.track_insert_key(wing_track, 1.0, Vector2(0, 0))
	idle_anim.track_insert_key(wing_track, 1.5, Vector2(0, -3))
	idle_anim.track_insert_key(wing_track, 2.0, Vector2(0, 0))
	idle_anim.track_insert_key(wing_track, 3.0, Vector2(0, 0))
	
	animation_player.add_animation("idle", idle_anim)
	
	# Walk animation
	var walk_anim = Animation.new()
	walk_anim.length = 1.0
	walk_anim.loop_mode = Animation.LOOP_LINEAR
	walk_anim.add_track(Animation.TYPE_POSITION_2D)
	walk_anim.track_set_path(0, "BodySprite:position")
	walk_anim.track_insert_key(0, 0.0, Vector2(0, 0))
	walk_anim.track_insert_key(0, 0.25, Vector2(0, -5))
	walk_anim.track_insert_key(0, 0.5, Vector2(0, 0))
	walk_anim.track_insert_key(0, 0.75, Vector2(0, -3))
	walk_anim.track_insert_key(0, 1.0, Vector2(0, 0))
	animation_player.add_animation("walk", walk_anim)
	
	# Fly animation
	var fly_anim = Animation.new()
	fly_anim.length = 0.8
	fly_anim.loop_mode = Animation.LOOP_LINEAR
	fly_anim.add_track(Animation.TYPE_POSITION_2D)
	fly_anim.track_set_path(0, "BodySprite:position")
	fly_anim.track_insert_key(0, 0.0, Vector2(0, 0))
	fly_anim.track_insert_key(0, 0.2, Vector2(0, -10))
	fly_anim.track_insert_key(0, 0.4, Vector2(0, 0))
	fly_anim.track_insert_key(0, 0.6, Vector2(0, -8))
	fly_anim.track_insert_key(0, 0.8, Vector2(0, 0))
	animation_player.add_animation("fly", fly_anim)
	
	# Hover animation
	var hover_anim = Animation.new()
	hover_anim.length = 2.0
	hover_anim.loop_mode = Animation.LOOP_LINEAR
	hover_anim.add_track(Animation.TYPE_POSITION_2D)
	hover_anim.track_set_path(0, "BodySprite:position")
	hover_anim.track_insert_key(0, 0.0, Vector2(0, 0))
	hover_anim.track_insert_key(0, 0.5, Vector2(0, -15))
	hover_anim.track_insert_key(0, 1.0, Vector2(0, 0))
	hover_anim.track_insert_key(0, 1.5, Vector2(0, -10))
	hover_anim.track_insert_key(0, 2.0, Vector2(0, 0))
	animation_player.add_animation("hover", hover_anim)
	
	# Think animation
	var think_anim = Animation.new()
	think_anim.length = 3.0
	think_anim.loop_mode = Animation.LOOP_LINEAR
	think_anim.add_track(Animation.TYPE_POSITION_2D)
	think_anim.track_set_path(0, "BodySprite:position")
	think_anim.track_insert_key(0, 0.0, Vector2(0, 0))
	think_anim.track_insert_key(0, 1.0, Vector2(-5, -5))
	think_anim.track_insert_key(0, 2.0, Vector2(5, -3))
	think_anim.track_insert_key(0, 3.0, Vector2(0, 0))
	animation_player.add_animation("think", think_anim)
	
	# Speak animation
	var speak_anim = Animation.new()
	speak_anim.length = 1.0
	speak_anim.loop_mode = Animation.LOOP_LINEAR
	speak_anim.add_track(Animation.TYPE_POSITION_2D)
	speak_anim.track_set_path(0, "BodySprite:position")
	speak_anim.track_insert_key(0, 0.0, Vector2(0, 0))
	speak_anim.track_insert_key(0, 0.3, Vector2(0, -3))
	speak_anim.track_insert_key(0, 0.6, Vector2(0, 0))
	animation_player.add_animation("speak", speak_anim)
	
	# Listen animation
	var listen_anim = Animation.new()
	listen_anim.length = 2.0
	listen_anim.loop_mode = Animation.LOOP_LINEAR
	listen_anim.add_track(Animation.TYPE_POSITION_2D)
	listen_anim.track_set_path(0, "BodySprite:position")
	listen_anim.track_insert_key(0, 0.0, Vector2(0, 0))
	listen_anim.track_insert_key(0, 0.5, Vector2(3, -2))
	listen_anim.track_insert_key(0, 1.0, Vector2(0, 0))
	listen_anim.track_insert_key(0, 1.5, Vector2(-3, -2))
	listen_anim.track_insert_key(0, 2.0, Vector2(0, 0))
	animation_player.add_animation("listen", listen_anim)
	
	# Celebrate animation
	var celebrate_anim = Animation.new()
	celebrate_anim.length = 2.0
	celebrate_anim.loop_mode = Animation.LOOP_LINEAR
	celebrate_anim.add_track(Animation.TYPE_POSITION_2D)
	celebrate_anim.track_set_path(0, "BodySprite:position")
	celebrate_anim.track_insert_key(0, 0.0, Vector2(0, 0))
	celebrate_anim.track_insert_key(0, 0.3, Vector2(0, -20))
	celebrate_anim.track_insert_key(0, 0.6, Vector2(0, 0))
	celebrate_anim.track_insert_key(0, 0.9, Vector2(0, -15))
	celebrate_anim.track_insert_key(0, 1.2, Vector2(0, 0))
	animation_player.add_animation("celebrate", celebrate_anim)
	
	# Sad animation
	var sad_anim = Animation.new()
	sad_anim.length = 3.0
	sad_anim.loop_mode = Animation.LOOP_LINEAR
	sad_anim.add_track(Animation.TYPE_POSITION_2D)
	sad_anim.track_set_path(0, "BodySprite:position")
	sad_anim.track_insert_key(0, 0.0, Vector2(0, 0))
	sad_anim.track_insert_key(0, 1.0, Vector2(0, 5))
	sad_anim.track_insert_key(0, 2.0, Vector2(0, 0))
	animation_player.add_animation("sad", sad_anim)
	
	# Greeting animation
	var greeting_anim = Animation.new()
	greeting_anim.length = 2.0
	greeting_anim.loop_mode = Animation.LOOP_LINEAR
	greeting_anim.add_track(Animation.TYPE_POSITION_2D)
	greeting_anim.track_set_path(0, "BodySprite:position")
	greeting_anim.track_insert_key(0, 0.0, Vector2(0, 0))
	greeting_anim.track_insert_key(0, 0.5, Vector2(0, -15))
	greeting_anim.track_insert_key(0, 1.0, Vector2(0, 0))
	greeting_anim.track_insert_key(0, 1.5, Vector2(-5, -5))
	greeting_anim.track_insert_key(0, 2.0, Vector2(0, 0))
	animation_player.add_animation("greeting", greeting_anim)
	
	# Sleep animation
	var sleep_anim = Animation.new()
	sleep_anim.length = 4.0
	sleep_anim.loop_mode = Animation.LOOP_LINEAR
	sleep_anim.add_track(Animation.TYPE_POSITION_2D)
	sleep_anim.track_set_path(0, "BodySprite:position")
	sleep_anim.track_insert_key(0, 0.0, Vector2(0, 0))
	sleep_anim.track_insert_key(0, 1.0, Vector2(0, 3))
	sleep_anim.track_insert_key(0, 2.0, Vector2(0, 0))
	sleep_anim.track_insert_key(0, 3.0, Vector2(0, 3))
	sleep_anim.track_insert_key(0, 4.0, Vector2(0, 0))
	animation_player.add_animation("sleep", sleep_anim)

func _ready():
	_setup_nodes()
	_setup_animation_tree()
	_setup_animations()
	add_to_group("angel")

func _setup_nodes():
	# Main body sprite
	sprite = get_node_or_null("BodySprite")
	if not sprite:
		sprite = AnimatedSprite2D.new()
		sprite.name = "BodySprite"
		sprite.z_index = 1
		add_child(sprite)
	
	# Wings
	wing_sprite = get_node_or_null("Wings")
	if not wing_sprite:
		wing_sprite = AnimatedSprite2D.new()
		wing_sprite.name = "Wings"
		wing_sprite.z_index = 0
		add_child(wing_sprite)
	
	# Halo
	halo_sprite = get_node_or_null("Halo")
	if not halo_sprite:
		halo_sprite = Sprite2D.new()
		halo_sprite.name = "Halo"
		halo_sprite.z_index = -1
		halo_sprite.modulate = Color(1, 0.9, 0.5, 0.6)
		add_child(halo_sprite)
	
	# Animation system
	animation_tree = get_node_or_null("AnimationTree")
	if not animation_tree:
		animation_tree = AnimationTree.new()
		animation_tree.name = "AnimationTree"
		add_child(animation_tree)
	
	animation_player = get_node_or_null("AnimationPlayer")
	if not animation_player:
		animation_player = AnimationPlayer.new()
		animation_player.name = "AnimationPlayer"
		add_child(animation_player)
	
	# Speech bubble
	var bubble_scene = load("res://scenes/speech_bubble.tscn")
	if bubble_scene:
		speech_bubble = bubble_scene.instantiate()
		speech_bubble.name = "SpeechBubble"
		add_child(speech_bubble)
		speech_bubble.visible = false
	
	# Expression overlay
	expression_sprite = get_node_or_null("Expression")
	if not expression_sprite:
		expression_sprite = Sprite2D.new()
		expression_sprite.name = "Expression"
		expression_sprite.z_index = 10
		add_child(expression_sprite)
		expression_sprite.visible = false

func _setup_animation_tree():
	# Create AnimationTree with StateMachine
	var root = AnimationNodeStateMachine.new()
	animation_tree.tree_root = root
	
	# Add states
	var states = ["Idle", "Walk", "Fly", "Hover", "Think", "Speak", "Listen", "Celebrate", "Sad", "Greeting", "Sleep"]
	for state_name in states:
		var anim = AnimationNodeAnimation.new()
		anim.animation = state_name.lower()
		root.add_node(state_name, anim, Vector2(randf_range(100, 500), randf_range(100, 300)))
	
	# Set default state
	root.set_start_state("Idle")
	
	# Get state machine playback
	state_machine = animation_tree.get("parameters/playback")
	if state_machine:
		state_machine.start("Idle")
		state_machine.travel("Idle")

func _physics_process(delta):
	_handle_movement(delta)
	_update_hover(delta)
	_update_animation()
	_process_dialogue_queue(delta)

func _handle_movement(delta):
	if is_moving and target_position != Vector2.ZERO:
		var direction = (target_position - global_position).normalized()
		var distance = global_position.distance_to(target_position)
		
		if distance > 5.0:
			var speed = _get_current_speed()
			velocity = direction * speed
			move_and_slide()
			
			# Face movement direction
			if sprite:
				sprite.flip_h = direction.x < 0
		else:
			global_position = target_position
			is_moving = false
			_set_state(State.IDLE)

func _get_current_speed() -> float:
	match current_state:
		State.WALK: return walk_speed
		State.RUN: return run_speed
		State.FLY: return fly_speed
		_: return walk_speed

func _update_hover(delta):
	if current_state in [State.IDLE, State.THINK, State.LISTEN, State.SPEAK]:
		hover_phase += delta * hover_speed
		var hover_y = sin(hover_phase * hover_speed) * hover_amplitude
		if sprite:
			sprite.position = Vector2(sprite.position.x, hover_y)

func _update_animation():
	if not state_machine:
		return
	
	var target_state = _determine_animation_state()
	if state_machine.get_current_node() != target_state:
		state_machine.travel(target_state)

func _determine_animation_state() -> String:
	match current_state:
		State.WALK: return "Walk"
		State.RUN: return "Run"
		State.FLY: return "Fly"
		State.HOVER: return "Hover"
		State.THINK: return "Think"
		State.SPEAK: return "Speak"
		State.LISTEN: return "Listen"
		State.CELEBRATE: return "Celebrate"
		State.SAD: return "Sad"
		State.GREETING: return "Greeting"
		State.SLEEP: return "Sleep"
		_: return "Idle"

func _set_state(new_state: State):
	if current_state == new_state:
		return
	current_state = new_state
	_on_state_changed(new_state)

func _on_state_changed(new_state: State):
	match new_state:
		State.GREETING:
			_play_greeting_animation()
		State.CELEBRATE:
			_play_celebration()
		State.THINK:
			_show_thinking_expression()
		State.SPEAK:
			_show_speaking_expression()

func _play_greeting_animation():
	if animation_player:
		animation_player.play("greeting")

func _play_celebration():
	if animation_player:
		animation_player.play("celebrate")
	_show_particles("celebrate")

func _show_thinking_expression():
	if expression_sprite:
		expression_sprite.texture = load("res://assets/angel/expressions/thinking.png")
		expression_sprite.visible = true

func _show_speaking_expression():
	if expression_sprite:
		expression_sprite.texture = load("res://assets/angel/expressions/speaking.png")
		expression_sprite.visible = true

func _show_particles(effect_name: String):
	# Spawn particle effect
	pass

## Movement API
func approach(target: Vector2, speed_multiplier: float = 1.0):
	target_position = target
	is_moving = true
	_set_state(State.WALK)

func fly_to(target: Vector2):
	target_position = target
	is_moving = true
	_set_state(State.FLY)

func hover_at(position: Vector2):
	target_position = position
	is_moving = false
	_set_state(State.HOVER)

func stop_moving():
	target_position = global_position
	is_moving = false
	_set_state(State.IDLE)

func face_camera(cam: Camera2D):
	camera = cam
	if sprite:
		# Billboard effect - always face camera
		var to_camera = (cam.global_position - global_position).normalized()
		sprite.flip_h = to_camera.x < 0

## Speech & Dialogue
func speak(text: String, emotion: String = "neutral", duration: float = 0.0):
	"""Queue dialogue with emotion"""
	var dialogue = {
		"text": text,
		"emotion": emotion,
		"duration": duration,
		"timestamp": Time.get_unix_time_from_system()
	}
	dialogue_queue.append(dialogue)
	
	if not awaiting_response:
		_process_dialogue_queue(0.0)

func _process_dialogue_queue(delta):
	if dialogue_queue.is_empty() or awaiting_response:
		return
	
	current_dialogue = dialogue_queue.pop_front()
	awaiting_response = true
	
	var text = current_dialogue.text
	var emotion = current_dialogue.emotion
	
	# Update expression
	_set_emotion(emotion)
	
	# Show speech bubble
	if speech_bubble:
		var bubble_pos = global_position + Vector2(-120, -120)
		speech_bubble.set_text_instant(current_dialogue.text)
		speech_bubble.global_position = bubble_pos
		speech_bubble.visible = true
	
	# TTS if enabled
	_speak_text(current_dialogue.text)
	
	# Auto-advance after duration
	var dur = current_dialogue.duration
	if dur <= 0:
		dur = max(3.0, float(current_dialogue.text.length()) * 0.05)
	
	await get_tree().create_timer(dur).timeout
	awaiting_response = false
	
	if speech_bubble:
		speech_bubble.hide()

func _set_emotion(emotion: String):
	match emotion:
		"happy": _set_state(State.CELEBRATE)
		"thinking": _set_state(State.THINK)
		"sad": _set_state(State.SAD)
		"excited": _set_state(State.CELEBRATE)
		"listening": _set_state(State.LISTEN)
		_: _set_state(State.SPEAK)

func _speak_text(text: String):
	# TTS integration
	var voice_manager = get_node_or_null("/root/VoiceManager")
	if voice_manager and voice_manager.available:
		voice_manager.speak(text)

func greet_student(name: String = ""):
	student_name = name if name != "" else student_name
	var greetings = [
		"السلام علیکم %s! آج کیا سیکھنا چاہتے ہو؟" % name,
		"سلام %s! آج کیا سیکھیں گے؟" % name,
		"سلام %s! آج کیا الجديد ہے؟" % name
	]
	var greeting = greetings[randi() % greetings.size()] % name
	speak(greeting, "happy", 4.0)

func react_to_answer(correct: bool, topic: String = ""):
	if correct:
		var responses = [
			"شاباش! بالکل درست۔",
			"زبردست! سمجھ آگیا۔",
			"واہ! بالکل صحیح۔"
		]
		speak(responses[randi() % responses.size()], "excited")
	else:
		var responses = [
			"کوئی بات نہیں، دوبارہ کوشش کرو۔",
			"قریب تھے! ایک بار پھر سوچو۔",
			"مشکل ہے، لیکن سیکھ جاؤ گے۔"
		]
		speak(responses[randi() % responses.size()], "thinking")

## Memory & Personality
func remember_fact(fact_key: String, fact_value: Variant):
	known_facts[fact_key] = fact_value

func recall_fact(fact_key: String) -> Variant:
	return known_facts.get(fact_key, null)

func set_student_name(name: String):
	student_name = name

func add_to_history(user_input: String, angel_response: String):
	conversation_history.append({
		"user": user_input,
		"angel": angel_response,
		"timestamp": Time.get_unix_time_from_system()
	})
	# Keep last 50 exchanges
	if conversation_history.size() > 50:
		conversation_history.pop_front()

func set_trust_level(level: float):
	trust_level = clamp(level, 0.0, 1.0)

func get_trust_level() -> float:
	return trust_level

## Utility
func _on_body_entered(body):
	# React to student approaching
	if body.is_in_group("student"):
		_set_state(State.GREETING)
		speak("آؤ! میں تمہارا اینجل ہوں۔", "happy")

func _on_area_entered(area):
	if area.name == "InteractionZone":
		_set_state(State.GREETING)

(End of file - total 550+ lines)