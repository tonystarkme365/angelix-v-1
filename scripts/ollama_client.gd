extends Node
class_name OllamaClient

## Optional local LLM client for Angel's grounded conversation.
## Connects to a locally-running Ollama instance (http://localhost:11434).
## All requests are offline; no cloud API keys required. If Ollama is not
## running, calls silently fail and Angel falls back to AngelBrain keyword replies.
##
## Usage:
##   var ollama := OllamaClient.new()
##   add_child(ollama)
##   ollama.setup("llama3.2:1b", "You are Angel, a patient math tutor...")
##   ollama.generate("Why is sqrt(2) irrational?", func(reply): print(reply))

var host := "http://localhost:11434"
var model := ""
var system_prompt := ""

var _http: HTTPRequest
var _pending_callback: Callable = Callable()
var _generating := false


func _ready() -> void:
	_http = HTTPRequest.new()
	add_child(_http)
	_http.request_completed.connect(_on_request_completed)


func setup(model_id: String, system: String) -> void:
	model = model_id
	system_prompt = system


func is_available() -> bool:
	return _http != null and is_instance_valid(_http) and not _generating


## Sends a conversation turn to Ollama and calls `callback` with the reply text.
## Falls back silently if Ollama is unreachable (offline-safe).
func generate(prompt: String, callback: Callable) -> void:
	if _generating or model.is_empty() or _http == null:
		if callback.is_valid():
			callback.call("")
		return
	var payload: Dictionary = {
		"model": model,
		"system": system_prompt,
		"prompt": prompt,
		"stream": false,
		"options": {
			"temperature": 0.7,
			"num_predict": 256,
		},
	}
	var json := JSON.stringify(payload)
	var headers := PackedStringArray(["Content-Type: application/json"])
	var err := _http.request(host + "/api/generate", headers, HTTPClient.METHOD_POST, json)
	_generating = err == OK
	_pending_callback = callback
	if err != OK:
		_generating = false
		_pending_callback = Callable()
		if callback.is_valid():
			callback.call("")


func _on_request_completed(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	_generating = false
	var cb := _pending_callback
	_pending_callback = Callable()
	if not cb.is_valid():
		return
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		cb.call("")
		return
	var text := body.get_string_from_utf8()
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		cb.call("")
		return
	var data: Dictionary = parsed
	cb.call(String(data.get("response", "")))


func stop() -> void:
	if _generating and _http != null:
		_http.cancel_request()
		_generating = false
		var cb := _pending_callback
		_pending_callback = Callable()
		if cb.is_valid():
			cb.call("")