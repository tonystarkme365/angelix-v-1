extends Node

## Optional local LLM client for grounded conversation
## Connects to localhost:11434, silent fallback to AngelBrain

var host: String = "http://localhost:11434"
var model: String = ""
var system_prompt: String = ""

var _http: HTTPRequest
var _pending_callback: Callable
var _generating: bool = false

func _ready():
    _http = HTTPRequest.new()
    add_child(_http)
    _http.request_completed.connect(_on_request_completed)

func setup(model_id: String, system: String):
    model = model_id
    system_prompt = system

func is_available() -> bool:
    return _http != null and is_instance_valid(_http) and not _generating

func generate(prompt: String, callback: Callable) -> void:
    if _generating or model.is_empty() or _http == null:
        if callback.is_valid():
            callback.call("")
        return
    
    var payload = {
        "model": model,
        "system": system_prompt,
        "prompt": prompt,
        "stream": false,
        "options": {
            "temperature": 0.7,
            "num_predict": 256
        }
    }
    
    var json = JSON.stringify(payload)
    var headers = PackedStringArray(["Content-Type: application/json"])
    var err = _http.request(host + "/api/generate", headers, HTTPClient.METHOD_POST, json)
    _generating = err == OK
    _pending_callback = callback
    
    if err != OK:
        _generating = false
        _pending_callback = Callable()
        if callback.is_valid():
            callback.call("")

func _on_request_completed(result: int, code: int, headers: PackedStringArray, body: PackedByteArray):
    _generating = false
    var cb = _pending_callback
    _pending_callback = Callable()
    
    if not cb.is_valid():
        return
    
    if result != HTTPRequest.RESULT_SUCCESS or code != 200:
        cb.call("")
        return
    
    var text = body.get_string_from_utf8()
    var parsed = JSON.parse_string(text)
    if not (parsed is Dictionary):
        cb.call("")
        return
    
    var data = parsed
    cb.call(String(data.get("response", "")))

func stop():
    if _generating and _http != null:
        _http.cancel_request()
        _generating = false
        var cb = _pending_callback
        _pending_callback = Callable()
        if cb.is_valid():
            cb.call("")