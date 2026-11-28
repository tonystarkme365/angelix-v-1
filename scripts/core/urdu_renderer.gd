extends Node
class_name UrduRenderer

## Urdu text renderer using Noto Nastaliq Urdu font
## Handles RTL layout, inline English, and mixed Urdu/English text

## Font paths
const URDU_FONT_PATH = "res://resources/fonts/NotoNastaliqUrdu-Regular.ttf"
const ENGLISH_FONT_PATH = "res://resources/fonts/Inter-Regular.ttf"

## Cache for loaded fonts
static var _urdu_font: Font = null
static var _english_font: Font = null

## Urdu RTL mark
const RLM = "\u200F"
## English LTR mark
const LRM = "\u200E"

## Initialize static fonts
func _init():
	if _urdu_font == null:
		_urdu_font = load(URDU_FONT_PATH)
	if _english_font == null:
		_english_font = load(ENGLISH_FONT_PATH)

## Render mixed Urdu/English text as RichTextLabel BBCode
## Urdu segments are wrapped with [font] and RTL marks
## English segments remain LTR
static func render_mixed_text(urdu_text: String, english_text: String = "") -> String:
	var result = ""
	
	if urdu_text != "":
		# Wrap Urdu in RTL marks and font
		result += "[font=" + URDU_FONT_PATH + "]" + RLM + urdu_text + LRM + "[/font]"
	
	if english_text != "":
		if result != "":
			result += " "
		result += english_text
	
	return result

## Split mixed Roman Urdu/English text into segments
## Uses heuristics to detect Urdu words (common patterns)
static func parse_mixed_text(text: String) -> Array:
	var segments = []
	var words = text.split(" ")
	var current_urdu = ""
	var current_english = ""
	
	## Common Urdu words (Roman Urdu) that should be rendered in Nastaliq
	var urdu_words = {
		"chalo": true, "dekho": true, "samajh": true, "aya": true, "beta": true, "shabash": true, "koi": true, "baat": true, "nahi": true,
		"main": true, "aapke": true, "saath": true, "hoon": true, "kaam": true, "karein": true, "theek": true, "hai": true,
		"shukriya": true, "kaise": true, "ho": true, "kya": true, "haal": true, "tum": true, "kaun": true, "aur": true,
		"hua": true, "hui": true, "hain": true, "hoon": true,
		"yeh": true, "woh": true, "ye": true, "wo": true, "hai": true, "hain": true, "tha": true, "thi": true, "the": true,
		"ya": true, "lekin": true, "par": true, "ki": true, "ka": true, "ke": true, "kuch": true,
		"sab": true, "sabse": true, "zyada": true, "kam": true, "bahut": true, "thoda": true, "thodi": true,
		"acha": true, "accha": true, "bura": true, "buri": true, "achha": true,
		"bilkul": true, "zaroor": true, "zaroori": true, "zarur": true, "zaruri": true,
		"bas": true, "bus": true, "abhi": true, "ab": true, "phir": true, "fir": true, "bad": true, "baad": true,
		"pehle": true, "pehla": true, "pehli": true, "aakhri": true,
		"naya": true, "naye": true, "nayi": true, "purana": true, "purane": true, "purani": true,
		"bada": true, "bade": true, "badi": true, "chota": true, "chote": true, "choti": true,
		"lamba": true, "lambe": true, "lambi": true,
		"mool": true, "moolya": true, "mooly": true, "kimat": true, "dam": true, "mehengai": true,
		"sasta": true, "saste": true, "sasti": true, "mehnga": true, "mehenge": true, "mehngi": true,
		"theek": true, "sahi": true, "galat": true, "ghalat": true, "sach": true, "jhooth": true,
		"haan": true, "han": true, "ji": true, "nahi": true, "nahin": true, "na": true,
		"kya": true, "kyun": true, "kyon": true, "kaise": true, "kaisa": true, "kaisi": true,
		"kahan": true, "kidhar": true, "kab": true, "kabhi": true,
		"kon": true, "kaun": true, "kis": true, "kiska": true, "kiske": true, "kisko": true,
		"iska": true, "uska": true, "unka": true, "unki": true, "unke": true,
		"mera": true, "mere": true, "meri": true, "tera": true, "tere": true, "teri": true,
		"hamara": true, "hamare": true, "hamari": true, "tumhara": true, "tumhare": true, "tumhari": true,
		"unka": true, "unki": true, "unke": true, "inka": true, "inki": true, "inke": true
	}
	var words = text.split(" ")
	for word in words:
		var clean_word = word.to_lower().strip_edges(".,!?;:()[]{}\"'")
		var is_urdu = urdu_words.has(clean_word)
		
		if is_urdu:
			if current_english != "":
				segments.append({"text": current_english, "type": "english"})
				current_english = ""
			current_urdu += word + " "
		else:
			if current_urdu != "":
				segments.append({"text": current_urdu.strip(), "type": "urdu"})
				current_urdu = ""
			current_english += word + " "
	
	if current_urdu != "":
		segments.append({"text": current_urdu.strip(), "type": "urdu"})
	if current_english != "":
		segments.append({"text": current_english.strip(), "type": "english"})
	
	return segments

## Render text segments as BBCode for RichTextLabel
static func segments_to_bbcode(segments: Array) -> String:
	var bbcode = ""
	for seg in segments:
		if seg.type == "urdu":
			bbcode += "[font=res://resources/fonts/NotoNastaliqUrdu-Regular.ttf]\u200F" + seg.text + "\u200E[/font]"
		else:
			bbcode += seg.text
		bbcode += " "
	return bbcode.strip()

## Create a RichTextLabel with proper Urdu rendering
static func create_urdu_label(text: String, font_size: int = 16) -> RichTextLabel:
	var label = RichTextLabel.new()
	label.bbcode_enabled = true
	label.fit_content = true
	
	var segments = parse_mixed_text(text)
	var bbcode = segments_to_bbcode(segments)
	
	# Add font size
	bbcode = "[font_size=" + str(font_size) + "]" + bbcode + "[/font_size]"
	
	label.bbcode_text = bbcode
	return label

## Replace Roman Urdu in text with actual Urdu Nastaliq from glossary
static func replace_with_nastaliq(text: String, glossary: Dictionary) -> String:
	var result = text
	for term in glossary:
		var english = term.get("english", "").to_lower()
		var nastaliq = term.get("urdu_nastaliq", "")
		if nastaliq != "" and english != "":
			# Case-insensitive replacement
			var pattern = "(?i)\\b" + english + "\\b"
			result = result.regsub(pattern, nastaliq)
	return result

## Get Nastaliq for a term from glossary
static func get_nastaliq(term: String, glossary: Dictionary) -> String:
	var lower = term.to_lower()
	for t in glossary:
		if t.get("english", "").to_lower() == lower:
			return t.get("urdu_nastaliq", "")
	return ""

## Check if text contains Urdu words that should be rendered in Nastaliq
static func has_urdu_words(text: String) -> bool:
	var urdu_words = {
		"chalo": true, "dekho": true, "samajh": true, "aya": true, "beta": true, "shabash": true, "koi": true, "baat": true, "nahi": true,
		"main": true, "aapke": true, "saath": true, "hoon": true, "kaam": true, "karein": true, "theek": true, "hai": true,
		"shukriya": true, "kaise": true, "ho": true, "kya": true, "haal": true, "tum": true, "kaun": true, "aur": true,
		"hua": true, "hui": true, "hain": true, "hoon": true,
		"yeh": true, "woh": true, "ye": true, "wo": true, "hai": true, "hain": true, "tha": true, "thi": true, "the": true,
		"ya": true, "lekin": true, "par": true, "ki": true, "ka": true, "ke": true, "kuch": true,
		"sab": true, "sabse": true, "zyada": true, "kam": true, "bahut": true, "thoda": true, "thodi": true,
		"acha": true, "accha": true, "bura": true, "buri": true, "achha": true,
		"bilkul": true, "zaroor": true, "zaroori": true, "zarur": true, "zaruri": true,
		"bas": true, "bus": true, "abhi": true, "ab": true, "phir": true, "fir": true, "bad": true, "baad": true,
		"pehle": true, "pehla": true, "pehli": true, "aakhri": true,
		"naya": true, "naye": true, "nayi": true, "purana": true, "purane": true, "purani": true,
		"bada": true, "bade": true, "badi": true, "chota": true, "chote": true, "choti": true,
		"lamba": true, "lambe": true, "lambi": true,
		"mool": true, "moolya": true, "mooly": true, "kimat": true, "dam": true, "mehengai": true,
		"sasta": true, "saste": true, "sasti": true, "mehnga": true, "mehenge": true, "mehngi": true,
		"theek": true, "sahi": true, "galat": true, "ghalat": true, "sach": true, "jhooth": true,
		"haan": true, "han": true, "ji": true, "nahi": true, "nahin": true, "na": true,
		"kya": true, "kyun": true, "kyon": true, "kaise": true, "kaisa": true, "kaisi": true,
		"kahan": true, "kidhar": true, "kab": true, "kabhi": true,
		"kon": true, "kaun": true, "kis": true, "kiska": true, "kiske": true, "kisko": true,
		"iska": true, "uska": true, "unka": true, "unki": true, "unke": true,
		"mera": true, "mere": true, "meri": true, "tera": true, "tere": true, "teri": true,
		"hamara": true, "hamare": true, "hamari": true, "tumhara": true, "tumhare": true, "tumhari": true,
		"unka": true, "unki": true, "unke": true, "inka": true, "inki": true, "inke": true
	}
	var words = text.to_lower().split(" ")
	for word in words:
		var clean = word.strip_edges(".,!?;:()[]{}\"'")
		if clean in urdu_words:
			return true
	return false