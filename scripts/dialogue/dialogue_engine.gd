class_name DialogueEngine

## Natural bilingual dialogue engine with personality, glossary integration, and context awareness
## Supports Urdu (Nastaliq) + English inline, glossary auto-linking, and personality-driven responses

## Template categories with full bilingual support
enum Intent {
	GREETING,
	EXPLAIN_RATIONAL,
	EXPLAIN_IRRATIONAL,
	HINT,
	ENCOURAGE,
	CELEBRATE,
	EXPLAIN_AGAIN,
	FRUSTRATION_RECOVERY,
	TEACH_BACK,
	SOCRATIC,
	JOKE,
	FUN_FACT,
	CHECKPOINT_QUESTION,
	CHECKPOINT_CORRECT,
	CHECKPOINT_INCORRECT,
	PRACTICE_PROMPT,
	PRACTICE_SUCCESS,
	PRACTICE_HINT,
	QUIZ_START,
	QUIZ_QUESTION,
	QUIZ_CORRECT,
	QUIZ_INCORRECT,
	QUIZ_COMPLETE,
	TOPIC_TRANSITION,
	SESSION_END,
	FRUSTRATION_HIGH,
	IDLE_CHAT
}

## Mood affects response style
enum Mood {
	HAPPY,
	EXCITED,
	THINKING,
	ENCOURAGING,
	CURIOUS,
	SAD,
	NEUTRAL,
	PATIENT
}

## Personality types
enum Personality {
	FRIENDLY,
	ENCOURAGING,
	CURIOUS,
	WISE,
	PLAYFUL
}

## Template with full bilingual support
class DialogueTemplate:
	var intent: Intent
	var mood: Mood
	var weight: float = 1.0
	var variables: Array[String] = []
	
	# Urdu (Nastaliq) - primary for Pakistani students
	var urdu: String = ""
	
	# English - inline or alternative
	var english: String = ""
	
	# Optional: formal/informal variants
	var formal_urdu: String = ""
	var formal_english: String = ""
	
	# Context where this template applies
	var contexts: Array[String] = []  # e.g., ["checkpoint", "practice", "quiz"]
	var excluded_contexts: Array[String] = []  # e.g., ["frustration_high"]

	var weight: float = 1.0
	var cooldown: float = 0.0
	var last_used: float = 0.0
	var min_trust: float = 0.0

	# Urdu (Nastaliq) primary response
	var urdu_text: String = ""
	
	# English inline/alternative
	var english_text: String = ""
	
	# Variables used in template
	var variables: Array[String] = []


var templates: Dictionary = {}
var last_used: Dictionary = {}
var glossary_db: Dictionary = {}
var personality: Personality = Personality.FRIENDLY
var student_name: String = ""
var trust_level: float = 0.0
var conversation_history: Array = []
var current_context: String = ""
var current_mood: Mood = Mood.NEUTRAL
var last_intent: Intent = Intent.GREETING
var frustration_level: float = 0.0
var trust_level: float = 0.0
var student_name: String = ""

func _init():
	_load_templates()
	load_glossary()

func load_glossary():
	var f = FileAccess.open("user://glossary.json", FileAccess.READ)
	if f:
		var text = f.get_as_text()
		f.close()
		var parsed = JSON.parse_string(text)
		if parsed and parsed is Dictionary:
			glossary_db = parsed.get("terms", {})

func set_student_name(name: String):
	student_name = name

func set_personality(p: Personality):
	personality = p

func set_trust_level(level: float):
	trust_level = clamp(level, 0.0, 1.0)

func set_context(ctx: String):
	current_context = ctx

func set_mood(m: Mood):
	current_mood = m

func set_frustration(level: float):
	frustration_level = clamp(level, 0.0, 1.0)

func set_trust(level: float):
	trust_level = clamp(level, 0.0, 1.0)

func _load_templates():
	templates = {
		Intent.GREETING: [
			_create_template("گ_title", Intent.GREETING, Mood.HAPPY, 
				"السلام علیکم {name}! آج ہم {topic} سیکھیں گے۔ Ready?",
				"Assalam-o-alaikum {name}! Today we'll learn {topic}. Ready?",
				["name", "topic"], ["greeting", "session_start"], 1.0),
			
			_create_template("گ_casual", Intent.GREETING, Mood.FRIENDLY,
				"سلام {name}! آج {topic} کا سفر شروع کرتے ہیں۔ Chalo?",
				"Salam {name}! Let's start the {topic} journey. Chalo?",
				["name", "topic"], ["greeting", "session_start"], 0.9),
			
			_create_template("گ_casual2", Intent.GREETING, Mood.FRIENDLY,
				"Walaykum salam {name}! {topic} سمجھاتے ہیں۔ Shuru karein?",
				"Walaikum salam {name}! Let's understand {topic}. Shuru karein?",
				["name", "topic"], ["greeting", "returning"], 0.8)
		],
		
		Intent.EXPLAIN_RATIONAL: [
			_create_template("rational_def1", Intent.EXPLAIN_RATIONAL, Mood.THINKING,
				"دیکھو {name}، ناطق عدد وہ ہے جو کسر کی صورت میں لکھا جا سکے — جیسے ۰.۲۵ = ۱/۴۔ Decimal rukta hai ya repeat hota hai. In English: terminating or repeating = rational.",
				"Look {name}, a rational number can be written as a fraction — like 0.25 = 1/4. Decimal stops or repeats = rational.",
				["name"], ["explain", "checkpoint"], 1.0),
			
			_create_template("rational_decimal", Intent.EXPLAIN_RATIONAL, Mood.THINKING,
				"{name}، سوچو: چائے کی قیمت ۱۲ روپے — ایک مکمل عدد، decimal ruk gaya. یے ناطق عدد ہے۔ In English: terminating decimal = rational number.",
				"{name}, think: chai costs 12 rupees — a whole number, decimal stops. That's a rational number.",
				["name"], ["explain", "practice"], 0.9),
			
			_create_template("rational_recurring", Intent.EXPLAIN_RATIONAL, Mood.THINKING,
				"{name}، cricket کا average ۴۵.۳۳۳... — digits repeat hoti hain. یے بھی ناطق ہے۔ Recurring decimal = rational number.",
				"{name}, cricket average 45.333... — digits repeat. That's also rational. Recurring decimal = rational.",
				["name"], ["explain", "checkpoint"], 0.8)
		],
		
		Intent.EXPLAIN_IRRATIONAL: [
			_create_template("irrational_def1", Intent.EXPLAIN_IRRATIONAL, Mood.THINKING,
				"{name}، غیر ناطق عدد وہ ہے جو کسر نہیں بن سکتا — decimal کبھی نہیں rukti، کبھی repeat nahi hoti. جیسے √2 = 1.41421356... kabhi khatam nahi hoti. English: non-terminating, non-repeating = irrational.",
				"{name}, an irrational number can't be a fraction — decimal never stops, never repeats. Like √2 = 1.41421356... never ends. Non-terminating, non-repeating = irrational.",
				["name"], ["explain", "checkpoint"], 1.0),
			
			_create_template("irrational_sqrt2", Intent.EXPLAIN_IRRATIONAL, Mood.THINKING,
				"{name}، مسجد کی منارے کا قطر √2 ہوتا ہے — کبھی مکمل measure nahi kar sakte. Decimal chalti rehti hai. یے irrational ہے. In math: non-terminating, non-recurring.",
				"{name}, a mosque's minaret diagonal is √2 — never fully measurable. Decimal goes on forever. That's irrational.",
				["name"], ["explain", "checkpoint"], 0.9)
		],
		
		Intent.HINT: [
			_create_template("hint_decimal", Intent.HINT, Mood.THINKING,
				"ہنس {name}، سوچو: decimal rukta hai? repeat hota hai? ya chalta rehta hai? Bas yeh teen sawal puch lo khud se.",
				"Think {name}: does the decimal stop? repeat? or go forever? Just ask yourself these three questions.",
				["name"], ["hint", "checkpoint", "practice"], 1.0),
			
			_create_template("hint_rule", Intent.HINT, Mood.THINKING,
				"Hint: terminating = rational. Recurring = rational. Non-terminating non-recurring = irrational. Bas itna yaad rakho {name}!",
				"Hint: terminating = rational. Recurring = rational. Non-terminating non-recurring = irrational. Just remember that {name}!",
				["name"], ["hint", "checkpoint"], 0.8)
		],
		
		Intent.ENCOURAGE: [
			_create_template("encourage1", Intent.ENCOURAGE, Mood.ENCOURAGING,
				"شاباش {name}! Tum seekh rahay ho. Har mistake seekhne ka hissa hai.",
				"Well done {name}! You're learning. Every mistake is part of learning.",
				["name"], ["encourage", "practice", "quiz"], 1.0),
			
			_create_template("encourage2", Intent.ENCOURAGE, Mood.ENCOURAGING,
				"Zabardast {name}! Har galati seekhne ka moqa hai. Chalo agla sawal!",
				"Awesome {name}! Every mistake is a chance to learn. Next question!",
				["name"], ["encourage", "checkpoint_incorrect"], 0.9)
		],
		
		Intent.CELEBRATE: [
			_create_template("celebrate1", Intent.CELEBRATE, Mood.EXCITED,
				"واہ {name}! Tumne {topic} master kar liya! ★ صدر اچھا کام!",
				"Wah {name}! You mastered {topic}! ★ Excellent work!",
				["name", "topic"], ["celebrate", "quiz_complete", "topic_complete"], 1.0),
			
			_create_template("celebrate2", Intent.CELEBRATE, Mood.EXCITED,
				"شاندار {name}! {topic} master ho gaya tumse. اگلا topic چلو?",
				"Shandaar {name}! You mastered {topic}. Next topic chalo?",
				["name", "topic"], ["celebrate", "topic_complete"], 0.9)
		],
		
		Intent.EXPLAIN_AGAIN: [
			_create_template("explain_again1", Intent.EXPLAIN_AGAIN, Mood.PATIENT,
				"کوئی بات نہیں {name}۔ پھیر سے سمجھاتا ہوں: {concept} مطلب {explanation}۔",
				"No worries {name}. Let me explain again: {concept} means {explanation}.",
				["name", "concept", "explanation"], ["explain_again", "frustration_recovery"], 1.0)
		],
		
		Intent.FRUSTRATION_RECOVERY: [
			_create_template("frustration1", Intent.FRUSTRATION_RECOVERY, Mood.PATIENT,
				"کچھ نہیں ہوتا {name}، غصہ نہیں۔ ایک بار پھر کوشش کرو۔ چلو؟",
				"No worries {name}, don't get frustrated. Try once more. Chalo?",
				["name"], ["frustration_high", "checkpoint_incorrect"], 1.0),
			
			_create_template("frustration2", Intent.FRUSTRATION_RECOVERY, Mood.ENCOURAGING,
				"Arre {name}, ghabrana nahi. Ek baar dekh: kya decimal terminate ya repeat ho raha tha? Wahi rational aur irrational ka farq hai.",
				"Hey {name}, don't worry. Just check: did the decimal stop or repeat? That's the rational vs irrational difference.",
				["name"], ["frustration_high", "checkpoint_incorrect"], 0.9)
		],
		
		Intent.TEACH_BACK: [
			_create_template("teach_back1", Intent.TEACH_BACK, Mood.CURIOUS,
				"Ab tum mujhe samjhao {name} — {concept} kaise kaam karta hai?",
				"Now you teach me {name} — how does {concept} work?",
				["name", "concept"], ["teach_back", "practice"], 1.0)
		],
		
		Intent.SOCRATIC: [
			_create_template("socratic1", Intent.SOCRATIC, Mood.THINKING,
				"Acha {name}, ye batao: agar decimal terminate hota hai to kya hota?",
				"Okay {name}, tell me: if a decimal terminates, what does that mean?",
				["name"], ["socratic", "checkpoint", "practice"], 1.0),
			
			_create_template("socratic2", Intent.SOCRATIC, Mood.THINKING,
				"Socho {name}: √2 کا decimal کبھی ختم ہوتا ہے؟ Kyun?",
				"Think {name}: does √2's decimal ever end? Why?",
				["name"], ["socratic", "checkpoint"], 0.8)
		],
		
		Intent.JOKE: [
			_create_template("joke1", Intent.JOKE, Mood.HAPPY,
				"چلو ایک joke: 2 + 2 = 5 kyun? Kyun ke 2 friends mil kar 5 ban gaye! 😄",
				"Joke: 2 + 2 = 5 why? Because 2 friends became 5! 😄",
				[], ["joke", "idle_chat"], 0.7),
			
			_create_template("joke2", Intent.JOKE, Mood.HAPPY,
				"Maths ka teacher sad kyun tha? Kyun ke uske paas bohot problems the! 😂",
				"Why was the math teacher sad? Because he had too many problems! 😂",
				[], ["joke", "idle_chat"], 0.6)
		],
		
		Intent.FUN_FACT: [
			_create_template("fact1", Intent.FUN_FACT, Mood.EXCITED,
				"Fun fact: صفر کا افضال ہندوستان میں ہوا تھا! Zero was invented in India! 🌟",
				"Fun fact: Zero was invented in India! 🌟",
				[], ["fun_fact", "idle_chat", "topic_transition"], 0.8),
			
			_create_template("fact2", Intent.FUN_FACT, Mood.EXCITED,
				"پتہ تھا؟ π (pi) کے پہلے 10 digits ہیں 3.141592653 — yaad rakhna!",
				"Did you know? Pi's first 10 digits: 3.141592653 — remember it!",
				[], ["fun_fact", "idle_chat"], 0.7)
		],
		
		Intent.CHECKPOINT_QUESTION: [
			_create_template("cp_q1", Intent.CHECKPOINT_QUESTION, Mood.THINKING,
				"Checkpoint time {name}! اگر decimal terminate hota hai to rational ya irrational?",
				"Checkpoint {name}! If a decimal terminates, is it rational or irrational?",
				["name"], ["checkpoint"], 1.0),
			
			_create_template("cp_q2", Intent.CHECKPOINT_QUESTION, Mood.THINKING,
				"{name}، √3 rational hai ya irrational? Socho...",
				"{name}, is √3 rational or irrational? Think...",
				["name"], ["checkpoint"], 0.9)
		],
		
		Intent.CHECKPOINT_CORRECT: [
			_create_template("cp_correct1", Intent.CHECKPOINT_CORRECT, Mood.HAPPY,
				"شاباش {name}! Bilkul sahi. Decimal terminate hua to rational. ∈ Q ✓",
				"Excellent {name}! Exactly right. Terminating decimal = rational. ∈ Q ✓",
				["name"], ["checkpoint_correct"], 1.0),
			
			_create_template("cp_correct2", Intent.CHECKPOINT_CORRECT, Mood.EXCITED,
				"Shabash {name}! Tumne pakar liya: terminating decimal ∈ Q. Agla sawal?",
				"Bravo {name}! You got it: terminating decimal ∈ Q. Next question?",
				["name"], ["checkpoint_correct"], 0.9)
		],
		
		Intent.CHECKPOINT_INCORRECT: [
			_create_template("cp_incorrect1", Intent.CHECKPOINT_INCORRECT, Mood.PATIENT,
				"Koi baat nahi {name}. Decimal terminate hua to rational hota hai. Phir try karo?",
				"No worries {name}. Terminating decimal = rational. Try again?",
				["name"], ["checkpoint_incorrect"], 1.0),
			
			_create_template("cp_incorrect2", Intent.CHECKPOINT_INCORRECT, Mood.PATIENT,
				"Arre {name}, decimal ruk gaya tha na? Toh rational hi hua na. Dobara socho?",
				"Hey {name}, the decimal stopped right? So it's rational. Think again?",
				["name"], ["checkpoint_incorrect"], 0.9)
		],
		
		Intent.PRACTICE_PROMPT: [
			_create_template("practice1", Intent.PRACTICE_PROMPT, Mood.ENCOURAGING,
				"Practice time {name}! Number line پر √5 کی جگہ نشان لگاؤ۔",
				"Practice time {name}! Mark √5 on the number line.",
				["name"], ["practice"], 1.0),
			
			_create_template("practice2", Intent.PRACTICE_PROMPT, Mood.ENCOURAGING,
				"{name}،Draggable points use karo. √2 کہاں ہے number line پر؟",
				"{name}, use draggable points. Where's √2 on the number line?",
				["name"], ["practice"], 0.9)
		],
		
		Intent.PRACTICE_SUCCESS: [
			_create_template("practice_success1", Intent.PRACTICE_SUCCESS, Mood.HAPPY,
				"Bilkul sahi {name}! √5 bilkul yahan tha. Number line samajh aagai!",
				"Exactly right {name}! √5 was right there. Number line makes sense now!",
				["name"], ["practice_success"], 1.0)
		],
		
		Intent.PRACTICE_HINT: [
			_create_template("practice_hint1", Intent.PRACTICE_HINT, Mood.THINKING,
				"Hint {name}: √4 = 2 اور √9 = 3. Toh √5 kahaan hoga? 2 aur 3 ke beech!",
				"Hint {name}: √4 = 2 and √9 = 3. So √5 is between 2 and 3!",
				["name"], ["practice_hint"], 1.0)
		],
		
		Intent.QUIZ_START: [
			_create_template("quiz_start1", Intent.QUIZ_START, Mood.EXCITED,
				"Quiz time {name}! 3 sawal hain. Ready? Chalo shuru karte hain! 🚀",
				"Quiz time {name}! 3 questions. Ready? Let's go! 🚀",
				["name"], ["quiz_start"], 1.0)
		],
		
		Intent.QUIZ_QUESTION: [
			_create_template("quiz_q1", Intent.QUIZ_QUESTION, Mood.THINKING,
				"Sawal 1: 0.75 rational hai ya irrational? Socho {name}...",
				"Question 1: Is 0.75 rational or irrational? Think {name}...",
				["name"], ["quiz"], 1.0)
		],
		
		Intent.QUIZ_CORRECT: [
			_create_template("quiz_correct1", Intent.QUIZ_CORRECT, Mood.HAPPY,
				"Sahi jawab {name}! 0.75 = 3/4, decimal rukta hai — rational! ✓",
				"Correct {name}! 0.75 = 3/4, decimal terminates — rational! ✓",
				["name"], ["quiz_correct"], 1.0)
		],
		
		Intent.QUIZ_INCORRECT: [
			_create_template("quiz_incorrect1", Intent.QUIZ_INCORRECT, Mood.PATIENT,
				"Koi baat nahi {name}. 0.75 = 3/4, decimal rukta hai — rational. Agla sawal?",
				"No worries {name}. 0.75 = 3/4, decimal terminates — rational. Next?",
				["name"], ["quiz_incorrect"], 1.0)
		],
		
		Intent.QUIZ_COMPLETE: [
			_create_template("quiz_complete1", Intent.QUIZ_COMPLETE, Mood.EXCITED,
				"Quiz complete {name}! {correct}/3 sahi. {understanding}% understanding. Shabash!",
				"Quiz complete {name}! {correct}/3 correct. {understanding}% understanding. Well done!",
				["name", "correct", "understanding"], ["quiz_complete"], 1.0)
		],
		
		Intent.TOPIC_TRANSITION: [
			_create_template("transition1", Intent.TOPIC_TRANSITION, Mood.HAPPY,
				"{name}, ab agla topic: {next_topic}. Chalo explore karte hain!",
				"{name}, next topic: {next_topic}. Let's explore!",
				["name", "next_topic"], ["topic_transition"], 1.0)
		],
		
		Intent.SESSION_END: [
			_create_template("end1", Intent.SESSION_END, Mood.HAPPY,
				"Aaj ka session complete {name}! XP: +{xp}. Kal phir milte hain. Khuda hafiz! 👋",
				"Session complete {name}! XP: +{xp}. See you tomorrow. Khuda hafiz! 👋",
				["name", "xp"], ["session_end"], 1.0)
		],
		
		Intent.FRUSTRATION_HIGH: [
			_create_template("frustration1", Intent.FRUSTRATION_HIGH, Mood.PATIENT,
				"{name}, ghabrana nahi. Har ek seekhta hai apni speed se. Ek break lete hain?",
				"{name}, don't worry. Everyone learns at their own pace. Want a break?",
				["name"], ["frustration_high"], 1.0)
		],
		
		Intent.IDLE_CHAT: [
			_create_template("idle1", Intent.IDLE_CHAT, Mood.FRIENDLY,
				"{name}, kuch puchna hai? Ya chai peete hain? ☕",
				"{name}, any questions? Or shall we have chai? ☕",
				["name"], ["idle_chat"], 0.5)
		]
	}

func _create_template(key: String, intent: Intent, mood: Mood, urdu: String, english: String, vars: Array, contexts: Array, weight: float) -> Dictionary:
	return {
		"key": key,
		"intent": intent,
		"mood": mood,
		"urdu": urdu,
		"english": english,
		"variables": vars,
		"contexts": contexts,
		"weight": weight,
		"cooldown": 0.0,
		"last_used": 0.0,
		"min_trust": 0.0
	}

func _init():
	_load_templates()
	load_glossary()

func load_glossary():
	var f = FileAccess.open("user://glossary.json", FileAccess.READ)
	if f:
		var text = f.get_as_text()
		f.close()
		var parsed = JSON.parse_string(text)
		if parsed and parsed is Dictionary:
			glossary_db = parsed.get("terms", {})

func generate(context: Dictionary) -> String:
	var intent = context.get("intent", Intent.GREETING)
	var template_data = templates.get(intent, templates[Intent.GREETING])
	var tpl = _pick_template(template_data)
	
	var urdu_text = tpl.urdu
	var vars = tpl.variables
	
	# Fill variables
	for var_name in vars:
		var value = context.get(var_name, "[" + var_name + "]")
		urdu_text = urdu_text.replace("{" + var_name + "}", str(value))
	
	# Inject glossary terms if available
	if glossary_db:
		urdu_text = _inject_glossary(urdu_text)
	
	# Add personality markers
	return _apply_personality(urdu_text, tpl.mood)

func _pick_template(data: Array) -> Dictionary:
	if not data or data.size() == 0:
		return _create_template("fallback", Intent.GREETING, Mood.NEUTRAL, "Hello!", "Hello!", [], [], 1.0)
	
	# Filter by context
	var valid = []
	for t in data:
		var valid_context = true
		if t.contexts and current_context != "":
			valid_context = t.contexts.has(current_context)
		if t.excluded_contexts and current_context != "":
			valid_context = valid_context and not t.excluded_contexts.has(current_context)
		if t.min_trust > trust_level:
			valid_context = false
		if Time.get_unix_time_from_system() - t.last_used < t.cooldown:
			valid_context = false
		if valid_context:
			valid.append(t)
	
	if valid.is_empty():
		return data[0]
	
	# Weighted random
	var total_weight = 0.0
	for t in valid:
		total_weight += t.weight
	
	var roll = randf() * total_weight
	var accumulated = 0.0
	for t in valid:
		accumulated += t.weight
		if roll <= accumulated:
			t.last_used = Time.get_unix_time_from_system()
			return t
	return valid[0]

func _inject_glossary(text: String) -> String:
	if not glossary_db:
		return text
	
	var result = text
	for term in glossary_db.keys():
		if result.contains(term):
			# Only replace first occurrence to avoid over-linking
			result = result.replace(term, "[glossary:%s]%s[/glossary]" % [term, term])
	return result

func _apply_personality(text: String, mood: Mood) -> String:
	match mood:
		Mood.HAPPY:
			if randf() < 0.3:
				text += " ☺️"
		Mood.EXCITED:
			if randf() < 0.4:
				text += " ✨"
		Mood.THINKING:
			if randf() < 0.3:
				text = "ہمم، " + text
		Mood.SAD:
			if randf() < 0.3:
				text += " 😔"
		Mood.ENCOURAGING:
			if randf() < 0.3:
				text = "ہمت رکھو، " + text
		Mood.CURIOUS:
			if randf() < 0.3:
				text = "سوچو، " + text
		Mood.PATIENT:
			if randf() < 0.3:
				text = "صبر کرو، " + text
		Mood.FRIENDLY:
			if randf() < 0.2:
				text = "دوستو، " + text
	return text

func set_glossary_db(db: Dictionary):
	glossary_db = db

func set_student_name(name: String):
	student_name = name

func set_personality(p: Personality):
	personality = p

func set_trust_level(level: float):
	trust_level = clamp(level, 0.0, 1.0)

func set_context(ctx: String):
	current_context = ctx

func set_mood(m: Mood):
	current_mood = m

func set_frustration(level: float):
	frustration_level = clamp(level, 0.0, 1.0)

func set_trust(level: float):
	trust_level = clamp(level, 0.0, 1.0)

func add_custom_template(intent: Intent, urdu: String, english: String = "", weight: float = 1.0, vars: Array = [], mood: Mood = Mood.NEUTRAL, contexts: Array = []):
	if not templates.has(intent):
		templates[intent] = []
	templates[intent].append({
		"urdu": urdu,
		"english": english,
		"weight": weight,
		"vars": vars,
		"mood": mood,
		"contexts": contexts,
		"cooldown": 0.0,
		"last_used": 0.0,
		"min_trust": 0.0
	})

func get_conversation_history() -> Array:
	return conversation_history

func clear_history():
	conversation_history.clear()

func set_student_name(name: String):
	student_name = name