extends Node

## Offline TTS wrapper using ONLY the Godot 4.7 DisplayServer API.
## Android system TTS is exposed through the same DisplayServer interface.
## If the feature is missing or no voices exist, this manager reports unavailable
## and the presentation keeps all narration visible as text.

const DEFAULT_VOLUME = 80
const DEFAULT_PITCH = 1.05
const DEFAULT_RATE = 0.95
const UTTERANCE_ID = 1

var available: bool = false
var voice_id: String = ""
var pitch: float = DEFAULT_PITCH
var rate: float = DEFAULT_RATE

func _init() -> void:
	_init_tts()

func _init_tts() -> void:
	if not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		push_warning("VoiceManager: TTS not available on this platform")
		return

	var voices = DisplayServer.tts_get_voices()
	if voices.size() == 0:
		push_warning("VoiceManager: No TTS voices found")
		return

	# Prefer an English system voice; fall back to the first listed voice.
	for v in voices:
		if v is Dictionary:
			var dict = v
			var vid = String(dict.get("id", ""))
			var lang = String(dict.get("language", ""))
			if not vid.is_empty() and lang.to_lower().begins_with("en"):
				voice_id = vid
				break

	if voice_id.is_empty() and voices.size() > 0 and voices[0] is Dictionary:
		voice_id = String(voices[0].get("id", ""))

	available = not voice_id.is_empty()
	if available:
		print("VoiceManager: TTS available with voice: %s" % voice_id)

## Speaks reviewed narration. No-ops safely when unavailable; the caller
## always shows the same text on screen, so audio is never required.
func speak(text: String) -> void:
	if not available or text.strip_edges().is_empty():
		return
	DisplayServer.tts_speak(text, voice_id, DEFAULT_VOLUME, pitch, rate, UTTERANCE_ID, false)

func stop() -> void:
	if available:
		DisplayServer.tts_stop()

func is_speaking() -> bool:
	if not available:
		return false
	return DisplayServer.tts_is_speaking()

func set_pitch(p: float):
	pitch = clamp(p, 0.5, 2.0)

func set_rate(r: float):
	rate = clamp(r, 0.5, 2.0)
