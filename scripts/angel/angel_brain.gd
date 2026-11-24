class_name AngelBrain extends RefCounted

## Offline keyword-based intent detection with reviewed replies
## No cloud, no API keys, graceful fallback for any input

static var Moods = ["happy", "thinking", "excited", "neutral"]

static var IntentKeywords = {
	"explain_again": {
		"dobara samjhao": 5.0, "dobara samjha": 5.0, "phir samjhao": 5.0,
		"explain again": 5.0, "explain it again": 6.0, "samjhao dobara": 5.0,
		"once more": 3.0, "repeat": 3.0, "dobara": 2.0, "samjhao": 2.0,
		"explain": 2.0, "samjha": 1.5, "again please": 3.0
	},
	"give_hint": {
		"hint": 6.0, "hint do": 7.0, "koi hint": 7.0, "help me": 4.0,
		"madad": 4.0, "help": 2.5, "mushkil": 2.0, "stuck": 3.0,
		"atta nahi": 3.0, "nhi ata": 3.0, "confused": 2.0
	},
	"quiz_me": {
		"test lo": 7.0, "quiz": 6.0, "quiz do": 7.0, "test do": 6.0,
		"test": 4.0, "mcq": 5.0, "questions pucho": 5.0, "ask me": 4.0,
		"start quiz": 7.0, "exam": 3.0, "check me": 3.0
	},
	"why_wrong": {
		"why wrong": 6.0, "ghalat kyun": 6.0, "ghalat kio": 6.0,
		"why is it wrong": 6.0, "why not": 3.0, "kyun ghalat": 5.0,
		"mistake": 3.0, "ghalat kaha": 5.0, "why incorrect": 5.0,
		"where did i go wrong": 7.0
	},
	"encouragement": {
		"mushkil hai": 3.0, "i can't": 4.0, "nahi ho raha": 4.0,
		"nh ho raha": 4.0, "give up": 4.0, "himmat": 4.0,
		"depress": 4.0, "difficult": 2.5, "hard hai": 3.5, "tired": 3.0,
		"thak gaya": 4.0, "boring": 2.0
	},
	"smalltalk": {
		"hello": 4.0, "hi": 3.0, "assalam": 5.0, "salam": 4.0,
		"kaise ho": 5.0, "kya haal": 5.0, "how are you": 5.0,
		"tum kaun": 5.0, "who are you": 4.0, "thanks": 3.0, "shukriya": 4.0,
		"good morning": 3.0, "bye": 2.0, "khuda hafiz": 3.0
	},
	"switch_language": {
		"urdu mein": 6.0, "roman urdu": 6.0, "in urdu": 5.0,
		"english mein": 6.0, "in english": 5.0, "urdu karo": 6.0,
		"english karo": 6.0, "translate": 3.0, "language": 2.0
	}
}

static var Fallbacks = {
	"explain_again": "Chalo, main dobara samjhati hoon! %s",
	"give_hint": "Yeh lo ek hint: %s",
	"quiz_me": "Test time! %s",
	"why_wrong": "Koi baat nahi, galti se hi seekhte hain. %s",
	"encouragement": "Himmat rakho! %s",
	"smalltalk": "%s",
	"switch_language": "Theek hai, main English aur Roman Urdu dono samajh sakti hoon! %s",
	"unclear": "Sorry, yeh samajh nahi aya. Aap 'dobara samjhao', 'hint do', 'test lo' ya 'why wrong' keh sakti hain — ya apna sawal thoda aur clearly likho."
}

var _topic_title: String = ""
var _replies_by_intent: Dictionary = {}
var _last_reply_ids: Dictionary = {}

func setup(topic_data: Dictionary) -> void:
	_replies_by_intent.clear()
	_last_reply_ids.clear()
	_topic_title = String(topic_data.get("title", "this topic"))
	
	if topic_data.has("angel_replies"):
		var replies = topic_data["angel_replies"]
		if replies is Array:
			for r in replies:
				if r is Dictionary and r.has("intent") and r.has("text"):
					var intent = String(r["intent"])
					if not _replies_by_intent.has(intent):
						_replies_by_intent[intent] = []
					_replies_by_intent[intent].append(r)

func respond(user_text: String, context: Dictionary = {}) -> Dictionary:
	context = context if context else {}
	var intent = _detect_intent(user_text)
	
	# Frustration recovery: if unclear and wrong_streak >= 2, give hint
	var streak = int(context.get("wrong_streak", 0))
	if intent == "unclear" and streak >= 2:
		intent = "give_hint"
	
	var mood = "neutral"
	var text = ""
	var reply_id = ""
	
	# Try reviewed reply first
	var candidates = _replies_by_intent.get(intent, [])
	var reply = _pick_reply(candidates, intent)
	if reply.size() > 0:
		text = String(reply.get("text", ""))
		reply_id = String(reply.get("id", ""))
		mood = _verified_mood(String(reply.get("mood", "neutral")))
	else:
		# Built-in fallback
		var tmpl = Fallbacks.get(intent, Fallbacks["unclear"])
		var seed_text = _context_line(intent, context)
		text = tmpl.replace("%s", seed_text)
		mood = _default_mood(intent)
		reply_id = "fallback." + intent
	
	# Quiz score mood override
	if "quiz_score" in context and (intent == "encouragement" or intent == "why_wrong"):
		var score = int(context["quiz_score"])
		if score >= 3:
			mood = "excited"
		elif score <= 1:
			mood = "neutral"
	
	return {
		"intent": intent,
		"mood": mood,
		"text": text,
		"reply_id": reply_id
	}

func _detect_intent(user_text: String) -> String:
	var norm = " " + user_text.to_lower().strip_edges()
	norm = norm.replace(",", " ").replace("?", " ").replace("!", " ")
	norm = norm.replace(".", " ").replace("  ", " ").strip_edges()
	if norm.is_empty():
		return "unclear"
	
	var best_intent = "unclear"
	var best_score = 0.0
	
	for kvp in IntentKeywords:
		var intent = kvp.key
		var phrases = kvp.value
		var score = 0.0
		for phrase_kvp in phrases:
			if norm.contains(phrase_kvp.key):
				score += phrase_kvp.value
		if score > best_score:
			best_score = score
			best_intent = intent
	
	if best_score < 1.5:
		return "unclear"
	return best_intent

func _pick_reply(candidates: Array, intent: String) -> Dictionary:
	if candidates.size() == 0:
		return {}
	
	var idx = _last_reply_ids.get(intent, -1) + 1
	if idx >= candidates.size():
		idx = 0
	_last_reply_ids[intent] = idx
	
	var reply = candidates[idx]
	return reply if reply.has("text") else {}

func _verified_mood(mood: String) -> String:
	return mood if Moods.has(mood) else "neutral"

func _default_mood(intent: String) -> String:
	match intent:
		"quiz_me": return "excited"
		"give_hint", "why_wrong": return "thinking"
		"explain_again", "encouragement": return "happy"
		_: return "neutral"

func _context_line(intent: String, context: Dictionary) -> String:
	var subject = _topic_title
	var last_wrong = String(context.get("last_wrong_topic_point", ""))
	
	match intent:
		"explain_again":
			return "Real numbers = rationals (decimals stop ya repeat hote hain) + irrationals (kabhi stop nahi hote, jaise sqrt(2)). " + subject + " ka number line wala part yaad rakho."
		"give_hint":
			return "poochho khud se — decimal STOP karta hai, REPEAT karta hai, ya FOREVER chalta hai? Pehla do = rational, teesra = irrational." if last_wrong.is_empty() \
				else "Is dafa " + last_wrong + " par dhyan do — decimal stop karta hai ya repeat?"
		"quiz_me":
			return "3 questions hain, " + subject + " se hi. Ready? Chalo shuru!"
		"why_wrong":
			return "Ek nazar check karo: kya decimal terminate ya repeat ho raha tha? Wahi rational aur irrational ka farq hai."
		"encouragement":
			return "Yeh topic mushkil lagta hai par tum ne sab se mushkil hissa already parh liya hai. Ek step aur!"
		"smalltalk":
			return "Main Angel hoon, aapki study buddy. Chalo " + subject + " par kaam karein."
		"switch_language":
			return "Aap Urdu ya English mein likh sakti hain."
		_:
			return ""

# Checkpoint answer matching
func check_checkpoint_answer(answer: String, checkpoint: Dictionary) -> Dictionary:
	var norm = _normalize_answer(answer)
	if norm.is_empty():
		return {
			"correct": false,
			"mood": "neutral",
			"text": String(checkpoint.get("retry_feedback", "Kuch likho — try again!"))
		}
	
	var accepted = checkpoint.get("accepted_answers", [])
	if accepted is Array:
		for a in accepted:
			if a is String and _answer_matches(norm, _normalize_answer(a)):
				return {
					"correct": true,
					"mood": "happy",
					"text": String(checkpoint.get("correct_feedback", ""))
				}
	
	return {
		"correct": false,
		"mood": "thinking",
		"text": String(checkpoint.get("retry_feedback", ""))
	}

func _normalize_answer(answer: String) -> String:
	var norm = answer.to_lower().strip_edges()
	for ch in [",", "?", "!", ".", ";", ":", "\"", "'"]:
		norm = norm.replace(ch, " ")
	while norm.contains("  "):
		norm = norm.replace("  ", " ")
	return norm.trim()

func _answer_matches(answer: String, accepted: String) -> bool:
	if accepted.is_empty():
		return false
	return answer == accepted
