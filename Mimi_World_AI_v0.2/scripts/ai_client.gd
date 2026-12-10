extends Node
class_name MimiAIClient

signal reply_received(reply: Dictionary)
signal request_failed(message: String)
signal connection_checked(available: bool, message: String)

var endpoint_url := ""
var _http: HTTPRequest
var _mode := "interact"

func _ready() -> void:
    _http = HTTPRequest.new()
    _http.timeout = 75.0
    _http.body_size_limit = 8 * 1024 * 1024
    add_child(_http)
    _http.request_completed.connect(_on_request_completed)

func configure(url: String) -> void:
    endpoint_url = url.strip_edges().trim_suffix("/")

func check_connection() -> void:
    if endpoint_url.is_empty():
        connection_checked.emit(false, "Enter your AI server address first.")
        return
    _mode = "health"
    var err := _http.request(endpoint_url + "/health")
    if err != OK:
        connection_checked.emit(false, "Could not contact the server (error %s)." % err)

func send_interaction(message: String, object_name: String, memory_context: Dictionary, recent_messages: Array, image_data_url: String = "") -> void:
    if endpoint_url.is_empty():
        request_failed.emit("Mimi's online thinking connection is not connected yet. Set the AI server address and press Connect.")
        return
    var payload := {
        "message": message.strip_edges().substr(0, 1000),
        "object_name": object_name.substr(0, 100),
        "memory": memory_context,
        "recent_messages": recent_messages.slice(maxi(0, recent_messages.size() - 12), recent_messages.size()),
        "image_data_url": image_data_url
    }
    _mode = "interact"
    var headers := PackedStringArray(["Content-Type: application/json"])
    var err := _http.request(endpoint_url + "/interact", headers, HTTPClient.METHOD_POST, JSON.stringify(payload))
    if err != OK:
        request_failed.emit("Could not start Mimi's thinking request (error %s)." % err)

func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
    var parsed = JSON.parse_string(body.get_string_from_utf8())
    if _mode == "health":
        if result == HTTPRequest.RESULT_SUCCESS and response_code >= 200 and response_code < 300 and typeof(parsed) == TYPE_DICTIONARY and bool(parsed.get("configured", false)):
            connection_checked.emit(true, "Connected. Mimi's online brain is ready.")
        elif result == HTTPRequest.RESULT_SUCCESS and typeof(parsed) == TYPE_DICTIONARY:
            connection_checked.emit(false, "Server reached, but its API key is not configured yet.")
        else:
            connection_checked.emit(false, "Could not reach the AI server.")
        return
    if result != HTTPRequest.RESULT_SUCCESS:
        request_failed.emit("Network request failed. Check the server address and connection.")
        return
    if response_code < 200 or response_code >= 300:
        var detail := "The AI server returned HTTP %s." % response_code
        if typeof(parsed) == TYPE_DICTIONARY and parsed.has("error"):
            detail = str(parsed.error)
        request_failed.emit(detail)
        return
    if typeof(parsed) != TYPE_DICTIONARY:
        request_failed.emit("Mimi's brain returned a response the app could not read.")
        return
    reply_received.emit(parsed)
