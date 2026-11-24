class_name UrduRenderer

## Renders mixed Urdu (Nastaliq) + English text with proper RTL/LTR handling

@tool
static var urdu_font: Font
static var english_font: Font
static var glossary_color = Color(0.98, 0.72, 0.25, 1.0)  # Gold for glossary terms

func _init():
	urdu_font = load("res://fonts/NotoNastaliqUrdu-Regular.ttf")
	english_font = load("res://fonts/Inter-Regular.ttf")
	if urdu_font == null:
		push_warning("UrduRenderer: Noto Nastaliq font not found at res://fonts/NotoNastaliqUrdu-Regular.ttf")
	if english_font == null:
		push_warning("UrduRenderer: Inter font not found at res://fonts/Inter-Regular.ttf")

## Segments mixed text into renderable segments with proper font/direction
## Input: "دیکھو name، rational number وہ ہے جو fraction کی صورت میں لکھا جا سکے۔"
## Output: Array of {text, font, dir, color, glossary_data}
static func segment_mixed_text(text: String, glossary_db: Dictionary = {}) -> Array[Dictionary]:
	var segments = []
	var current_urdu = ""
	var current_english = ""
	var in_urdu = true  # Default to Urdu for Pakistani context
	
	for char in text:
		if is_urdu_char(char):
			if current_english != "":
				segments.append(_make_segment(current_english, english_font, "ltr", Color.WHITE, {}))
				current_english = ""
			current_urdu += char
			in_urdu = true
		elif is_english_char(char) or char in "0123456789.,!?%()[]{}:;/-+=":
			if current_urdu != "":
				segments.append(_make_segment(current_urdu, urdu_font, "rtl", Color(0.95, 0.95, 1.0), {}))
				current_urdu = ""
			current_english += char
			in_urdu = false
		else:  # punctuation, spaces, other
			if in_urdu:
				current_urdu += char
			else:
				current_english += char
	
	# Flush remaining
	if current_urdu != "":
		segments.append(_make_segment(current_urdu, urdu_font, "rtl", Color(0.95, 0.95, 1.0), {}))
	if current_english != "":
		segments.append(_make_segment(current_english, english_font, "ltr", Color.WHITE, {}))
	
	# Post-process: check for glossary terms in English segments
	if glossary_db:
		segments = _inject_glossary_links(segments, glossary_db)
	
	return segments

static func _make_segment(text: String, font: Font, dir: String, color: Color, glossary_data: Dictionary) -> Dictionary:
	return {
		"text": text,
		"font": font,
		"dir": dir,
		"color": color,
		"glossary_data": glossary_data
	}

static func _inject_glossary_links(segments: Array, glossary_db: Dictionary) -> Array:
	var result = []
	for seg in segments:
		if seg.font == english_font and seg.text.length() > 2:
			# Check if any glossary term exists in this segment
			var words = seg.text.split(" ")
			var processed = ""
			for word in words:
				var clean_word = word.strip_edges().to_lower()
				if glossary_db.has(clean_word):
					# Split and add glossary link
					if processed != "":
						result.append(_make_segment(processed.strip_edges(), english_font, "ltr", Color.WHITE, {}))
						processed = ""
					result.append({
						"text": word,
						"font": english_font,
						"dir": "ltr",
						"color": Color(0.98, 0.72, 0.25, 1.0),  # Gold
						"underline": true,
						"glossary_data": glossary_db[clean_word]
					})
				else:
					processed += word + " "
			if processed != "":
				result.append(_make_segment(processed.strip_edges(), english_font, "ltr", Color.WHITE, {}))
		else:
			result.append(seg)
	return result

static func is_urdu_char(char: String) -> bool:
	var code = char.ord_at(0)
	# Urdu Unicode blocks
	return (code >= 0x0600 and code <= 0x06FF) or \
	       (code >= 0x0750 and code <= 0x077F) or \
	       (code >= 0x08A0 and code <= 0x08FF) or \
	       (code >= 0xFB50 and code <= 0xFDFF) or \
	       (code >= 0xFE70 and code <= 0xFEFF)

static func is_english_char(char: String) -> bool:
	var code = char.ord_at(0)
	return (code >= 0x0041 and code <= 0x005A) or (code >= 0x0061 and code <= 0x007A)

## Render segments to RichTextLabel BBCode
static func to_bbcode(segments: Array) -> String:
	var bbcode = ""
	for seg in segments:
		var color_hex = _color_to_hex(seg.color)
		var font_tag = ""
		if seg.font == urdu_font:
			font_tag = "[font=res://fonts/NotoNastaliqUrdu-Regular.ttf]"
		elif seg.font == english_font:
			font_tag = "[font=res://fonts/Inter-Regular.ttf]"
		
		var dir_tag = ""
		if seg.dir == "rtl":
			dir_tag = "[right]"
		
		var underline = ""
		if seg.underline:
			underline = "[u]"
		
		var glossary_click = ""
		if seg.glossary_data:
			# Add clickable link for glossary
			glossary_click = "[url=glossary://%s]%s[/url]"
		
		bbcode += "%s%s%s%s%s[/u]%s[/right][/font]" % [font_tag, dir_tag, underline, color_tag, seg.text, underline, dir_tag]
	return bbcode

static func _color_to_hex(color: Color) -> String:
	var r = int(color.r * 255)
	var g = int(color.g * 255)
	var b = int(color.b * 255)
	return "#%02x%02x%02x" % [r, g, b]

## New: Render segments directly to RichTextLabel via append_text
static func append_to_richtext(rich_text: RichTextLabel, segments: Array) -> void:
	rich_text.clear()
	rich_text.bbcode_enabled = true
	
	for seg in segments:
		var color_hex = _color_to_hex(seg.color)
		var font_path = ""
		if seg.font == urdu_font:
			rich_text.push_font(urdu_font)
		elif seg.font == english_font:
			rich_text.push_font(english_font)
		
		if seg.dir == "rtl":
			rich_text.push_align(RichTextLabel.ALIGN_RIGHT)
		
		if seg.underline:
			rich_text.push_underline()
		
		if seg.glossary_data:
			# Add clickable link for glossary
			rich_text.push_meta(seg.glossary_data.get("english", ""))
			rich_text.add_text(seg.text)
			rich_text.pop()
		else:
			rich_text.add_text(seg.text)
		
		if seg.underline:
			rich_text.pop()  # underline
		if seg.dir == "rtl":
			rich_text.pop()  # alignment
		if seg.font:
			rich_text.pop()  # font

## Helper: Get glossary entry for a term
static func get_glossary_entry(term: String, glossary_db: Dictionary) -> Dictionary:
	var clean = term.strip_edges().to_lower()
	if glossary_db.has(clean):
		return glossary_db[clean]
	return {}