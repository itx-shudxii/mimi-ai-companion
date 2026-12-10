extends Node2D

const MEMORY_SCRIPT = preload("res://scripts/mimi_memory.gd")
const AI_CLIENT_SCRIPT = preload("res://scripts/ai_client.gd")
const FRAMES := {
    "idle": preload("res://assets/character/idle.png"),
    "blink": preload("res://assets/character/blink.png"),
    "curious": preload("res://assets/character/curious.png"),
    "happy": preload("res://assets/character/happy.png"),
    "confused": preload("res://assets/character/confused.png"),
    "thinking": preload("res://assets/character/thinking.png"),
    "surprised": preload("res://assets/character/surprised.png"),
    "shy": preload("res://assets/character/shy.png"),
    "sad": preload("res://assets/character/sad.png"),
    "side": preload("res://assets/character/side.png"),
    "back": preload("res://assets/character/back.png"),
    "inspect": preload("res://assets/character/inspect.png")
}

const OBJECTS := ["Seashell", "Flower", "Letter", "Music box", "Little toy", "Smooth stone"]

var mimi: Sprite2D
var memory
var ai: Node
var dialogue_label: Label
var status_label: Label
var memory_label: Label
var message_input: LineEdit
var note_input: LineEdit
var server_input: LineEdit
var photo_dialog: FileDialog
var current_object := ""
var current_photo_data := ""
var current_photo_name := ""
var busy := false
var current_mood := "curious"
var blink_clock := 0.0
var idle_clock := 0.0
var scene_object_position := Vector2(880, 474)
var _last_reply: Dictionary = {}

func _ready() -> void:
    randomize()
    memory = MEMORY_SCRIPT.new()
    ai = AI_CLIENT_SCRIPT.new()
    add_child(ai)
    ai.reply_received.connect(_on_ai_reply)
    ai.request_failed.connect(_on_ai_failed)
    ai.connection_checked.connect(_on_connection_checked)
    _create_world()
    _create_hud()
    _set_pose("idle")
    _say("...Oh! Hello. Is there something you'd like to show me?", "curious")
    _update_memory_label()

func _process(delta: float) -> void:
    idle_clock += delta
    blink_clock += delta
    if mimi and not busy:
        mimi.position.y = 465.0 + sin(idle_clock * 1.6) * 2.0
        if blink_clock > randf_range(3.5, 6.0):
            blink_clock = 0.0
            var previous := current_mood
            _set_pose("blink")
            await get_tree().create_timer(0.13).timeout
            if is_instance_valid(mimi) and not busy:
                _set_pose(previous if previous != "idle" else "idle")

func _draw() -> void:
    draw_rect(Rect2(0, 0, 1280, 720), Color("#f8f7f2"), true)
    # A quiet, sparse sketch-world inspired by the reference clips.
    draw_line(Vector2(0, 506), Vector2(1280, 493), Color("#68646d"), 2.0, true)
    draw_line(Vector2(0, 511), Vector2(1280, 498), Color("#d4d0ca"), 1.0, true)
    # A little bench in the far background.
    draw_line(Vector2(165, 367), Vector2(390, 367), Color("#817d80"), 2.0, true)
    draw_line(Vector2(182, 367), Vector2(182, 414), Color("#817d80"), 2.0, true)
    draw_line(Vector2(372, 367), Vector2(372, 414), Color("#817d80"), 2.0, true)
    draw_line(Vector2(164, 356), Vector2(390, 356), Color("#817d80"), 2.0, true)
    # Sparse little grass marks.
    for i in range(20):
        var x := 32.0 + i * 63.0
        var y := 535.0 + sin(i * 1.7) * 12.0
        draw_line(Vector2(x, y), Vector2(x + 4, y - 8), Color("#aaa6a0"), 1.2, true)
        draw_line(Vector2(x + 4, y - 8), Vector2(x + 8, y), Color("#aaa6a0"), 1.2, true)
    if not current_object.is_empty():
        _draw_current_object(scene_object_position)

func _draw_current_object(p: Vector2) -> void:
    var ink := Color("#625e66")
    match current_object.to_lower():
        "flower":
            draw_colored_polygon(PackedVector2Array([p + Vector2(-22,-10),p + Vector2(22,-10),p + Vector2(17,17),p + Vector2(-17,17)]), Color("#d5c8b7"))
            draw_line(p + Vector2(0,-10), p + Vector2(-4,-73), Color("#738c68"), 3.0, true)
            for n in range(6):
                var a := TAU * n / 6.0
                draw_circle(p + Vector2(-4,-78) + Vector2(cos(a),sin(a))*12.0, 8.0, Color("#df9aa8"))
            draw_circle(p + Vector2(-4,-78), 5.0, Color("#e6c57e"))
        "letter":
            draw_rect(Rect2(p + Vector2(-40,-62), Vector2(80,56)), Color("#fffdf7"), true)
            draw_rect(Rect2(p + Vector2(-40,-62), Vector2(80,56)), ink, false, 2.0)
            draw_line(p + Vector2(-40,-62), p + Vector2(0,-28), Color("#a59ca4"), 1.5, true)
            draw_line(p + Vector2(40,-62), p + Vector2(0,-28), Color("#a59ca4"), 1.5, true)
        "music box":
            draw_rect(Rect2(p + Vector2(-42,-49), Vector2(84,49)), Color("#b8a080"), true)
            draw_rect(Rect2(p + Vector2(-42,-49), Vector2(84,49)), ink, false, 2.0)
            draw_circle(p + Vector2(0,-27), 8, Color("#e0c17b"))
            draw_line(p + Vector2(0,-65), p + Vector2(0,-49), ink, 2.0, true)
        "seashell":
            draw_colored_polygon(PackedVector2Array([p+Vector2(-35,0),p+Vector2(-28,-25),p+Vector2(-7,-39),p+Vector2(18,-32),p+Vector2(36,-4),p+Vector2(23,17),p+Vector2(-19,18)]), Color("#e8d8c8"))
            draw_arc(p + Vector2(0,-4), 27, PI, TAU, 24, ink, 1.8, true)
            for n in range(5): draw_line(p+Vector2(-20+n*10,-2),p+Vector2(-13+n*7,-29),Color("#b8a9a0"),1.2,true)
        "little toy":
            draw_circle(p + Vector2(0,-30), 25, Color("#e3c8aa"))
            draw_circle(p + Vector2(-9,-35), 3, ink)
            draw_circle(p + Vector2(9,-35), 3, ink)
            draw_arc(p + Vector2(0,-24), 8, 0.2, PI-0.2, 16, ink, 1.4, true)
        "smooth stone":
            draw_colored_polygon(PackedVector2Array([p+Vector2(-35,0),p+Vector2(-29,-24),p+Vector2(-8,-35),p+Vector2(22,-27),p+Vector2(39,-4),p+Vector2(20,13),p+Vector2(-20,12)]), Color("#cbc8c2"))
            draw_arc(p + Vector2(0,-5), 28, PI+0.2, TAU-0.2, 20, Color("#99959a"), 1.2, true)
        _:
            draw_rect(Rect2(p + Vector2(-24,-45), Vector2(48,45)), Color("#d7d3cd"), true)
            draw_rect(Rect2(p + Vector2(-24,-45), Vector2(48,45)), ink, false, 2.0)

func _create_world() -> void:
    mimi = Sprite2D.new()
    mimi.texture = FRAMES["idle"]
    mimi.position = Vector2(545, 465)
    mimi.scale = Vector2(0.9, 0.9)
    mimi.z_index = 5
    add_child(mimi)

func _create_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var ui := Control.new()
    ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layer.add_child(ui)

    var title := Label.new()
    title.text = "MIMI'S LITTLE WORLD"
    title.position = Vector2(34, 18)
    title.add_theme_font_size_override("font_size", 23)
    title.add_theme_color_override("font_color", Color("#51485f"))
    ui.add_child(title)

    var bubble := PanelContainer.new()
    bubble.position = Vector2(350, 20)
    bubble.size = Vector2(620, 105)
    bubble.add_theme_stylebox_override("panel", _panel_style(Color("#fffefa"), Color("#d6d0c9"), 18))
    ui.add_child(bubble)
    dialogue_label = Label.new()
    dialogue_label.text = "..."
    dialogue_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    dialogue_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    dialogue_label.add_theme_font_size_override("font_size", 19)
    dialogue_label.add_theme_color_override("font_color", Color("#514b56"))
    bubble.add_child(dialogue_label)

    var item_panel := PanelContainer.new()
    item_panel.position = Vector2(30, 570)
    item_panel.size = Vector2(1220, 125)
    item_panel.add_theme_stylebox_override("panel", _panel_style(Color("#fffefa"), Color("#dcd7d1"), 16))
    ui.add_child(item_panel)
    var vb := VBoxContainer.new()
    vb.add_theme_constant_override("separation", 8)
    item_panel.add_child(vb)

    var item_row := HBoxContainer.new()
    item_row.add_theme_constant_override("separation", 8)
    vb.add_child(item_row)
    for item in OBJECTS:
        var b := Button.new()
        b.text = "Show " + item.to_lower()
        b.custom_minimum_size = Vector2(150, 38)
        b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        b.pressed.connect(_on_object_button.bind(item))
        item_row.add_child(b)
    var photo_btn := Button.new()
    photo_btn.text = "Show a photo..."
    photo_btn.custom_minimum_size = Vector2(145, 38)
    photo_btn.pressed.connect(_open_photo_picker)
    item_row.add_child(photo_btn)
    var clear_btn := Button.new()
    clear_btn.text = "Clear memory"
    clear_btn.custom_minimum_size = Vector2(115, 38)
    clear_btn.pressed.connect(_on_clear_memory)
    item_row.add_child(clear_btn)

    var chat_row := HBoxContainer.new()
    chat_row.add_theme_constant_override("separation", 8)
    vb.add_child(chat_row)
    server_input = LineEdit.new()
    server_input.placeholder_text = "AI server URL (e.g. http://127.0.0.1:8080)"
    server_input.text = "http://127.0.0.1:8080"
    server_input.custom_minimum_size = Vector2(280, 32)
    chat_row.add_child(server_input)
    var connect_btn := Button.new()
    connect_btn.text = "Connect"
    connect_btn.pressed.connect(_connect_ai)
    chat_row.add_child(connect_btn)
    note_input = LineEdit.new()
    note_input.placeholder_text = "Tell Mimi a little about it (optional)..."
    note_input.custom_minimum_size = Vector2(290, 32)
    note_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    chat_row.add_child(note_input)
    message_input = LineEdit.new()
    message_input.placeholder_text = "Talk with Mimi..."
    message_input.custom_minimum_size = Vector2(230, 32)
    message_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    message_input.text_submitted.connect(_on_message_submitted)
    chat_row.add_child(message_input)
    var send_btn := Button.new()
    send_btn.text = "Send"
    send_btn.pressed.connect(_on_send_pressed)
    chat_row.add_child(send_btn)

    status_label = Label.new()
    status_label.position = Vector2(38, 535)
    status_label.add_theme_font_size_override("font_size", 13)
    status_label.add_theme_color_override("font_color", Color("#79717d"))
    status_label.text = "Mimi waits for you to introduce something. Connect the online brain to let her reason and learn."
    ui.add_child(status_label)

    memory_label = Label.new()
    memory_label.position = Vector2(990, 18)
    memory_label.size = Vector2(260, 34)
    memory_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    memory_label.add_theme_font_size_override("font_size", 12)
    memory_label.add_theme_color_override("font_color", Color("#8a828b"))
    ui.add_child(memory_label)

    photo_dialog = FileDialog.new()
    photo_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
    photo_dialog.access = FileDialog.ACCESS_FILESYSTEM
    photo_dialog.filters = PackedStringArray(["*.png ; PNG Images", "*.jpg, *.jpeg ; JPEG Images", "*.webp ; WebP Images"])
    photo_dialog.file_selected.connect(_on_photo_selected)
    ui.add_child(photo_dialog)

func _panel_style(bg: Color, border: Color, radius: int) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = bg
    s.border_color = border
    s.set_border_width_all(1)
    s.set_corner_radius_all(radius)
    s.content_margin_left = 12
    s.content_margin_right = 12
    s.content_margin_top = 8
    s.content_margin_bottom = 8
    return s

func _on_object_button(item: String) -> void:
    if busy: return
    current_object = item
    current_photo_data = ""
    current_photo_name = ""
    note_input.text = ""
    queue_redraw()
    _begin_ai_interaction("You have brought Mimi a %s. Let her approach it and decide what she wants to notice or ask." % item.to_lower())

func _open_photo_picker() -> void:
    if not busy:
        photo_dialog.popup_centered(Vector2i(760, 520))

func _on_photo_selected(path: String) -> void:
    var image := Image.load_from_file(path)
    if image == null or image.is_empty():
        _say("Oh... I couldn't make out that picture. Could we try another one?", "confused")
        return
    image.resize(640, 640, Image.INTERPOLATE_LANCZOS)
    var bytes := image.save_png_to_buffer()
    current_photo_data = "data:image/png;base64," + Marshalls.raw_to_base64(bytes)
    current_photo_name = path.get_file()
    current_object = "something in the picture"
    queue_redraw()
    _begin_ai_interaction("You show Mimi a picture named '%s'. Look carefully at the image, describe only what is visible, and respond with curiosity." % current_photo_name)

func _connect_ai() -> void:
    ai.configure(server_input.text)
    status_label.text = "Checking Mimi's online brain..."
    ai.check_connection()

func _on_connection_checked(available: bool, message: String) -> void:
    status_label.text = message
    if available:
        _set_pose("happy")
        _say("Oh! I can think about things with you now.", "happy")

func _begin_ai_interaction(message: String) -> void:
    if busy: return
    busy = true
    status_label.text = "Mimi is taking a closer look..."
    _set_pose("curious")
    var target := Vector2(760, 465) if not current_object.is_empty() else Vector2(545, 465)
    var tween := create_tween()
    tween.tween_property(mimi, "position", target, 1.05).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    await tween.finished
    if not is_instance_valid(mimi): return
    _set_pose("side")
    await get_tree().create_timer(0.35).timeout
    _set_pose("inspect")
    ai.configure(server_input.text)
    var note := note_input.text.strip_edges()
    var combined := message
    if not note.is_empty():
        combined += "\nThe owner's extra explanation: " + note
    memory.add_dialogue("user", combined)
    ai.send_interaction(combined, current_object, memory.context_for_ai(), memory.get_recent_dialogue(), current_photo_data)
    status_label.text = "Mimi is thinking about what she noticed..."

func _on_send_pressed() -> void:
    _on_message_submitted(message_input.text)

func _on_message_submitted(text: String) -> void:
    var clean := text.strip_edges()
    if clean.is_empty() or busy: return
    message_input.clear()
    _begin_ai_interaction(clean)

func _on_ai_reply(reply: Dictionary) -> void:
    busy = false
    _last_reply = reply
    var mood := str(reply.get("emotion", "curious"))
    var animation := str(reply.get("animation", "inspect"))
    _set_pose(mood)
    _say(str(reply.get("dialogue", "...")), mood)
    memory.add_dialogue("assistant", str(reply.get("dialogue", "")))
    memory.learn(str(reply.get("new_knowledge", "")))
    memory.note_preference(str(reply.get("preference", "")))
    memory.add_experience(str(reply.get("experience", "")))
    _play_ai_action(animation)
    status_label.text = str(reply.get("noticed", "Mimi is thinking about what she noticed."))
    _update_memory_label()

func _play_ai_action(action: String) -> void:
    match action:
        "turn_away":
            _set_pose("back")
            await get_tree().create_timer(0.8).timeout
            _set_pose("curious")
        "crouch":
            _set_pose("inspect")
        "think":
            _set_pose("thinking")
        "step_back":
            var tween := create_tween()
            tween.tween_property(mimi, "position:x", mimi.position.x - 34, 0.45)
            await tween.finished
            _set_pose("surprised")
        "smile":
            _set_pose("happy")
        "look_closer":
            _set_pose("inspect")
        _:
            _set_pose(current_mood)

func _on_ai_failed(message: String) -> void:
    busy = false
    _set_pose("confused")
    _say("Oh... I can't reach my thinking place right now. Could you check the connection?", "confused")
    status_label.text = message

func _set_pose(name: String) -> void:
    var pose := name
    if not FRAMES.has(pose): pose = "curious"
    current_mood = pose
    mimi.texture = FRAMES[pose]

func _say(text: String, mood: String) -> void:
    dialogue_label.text = text
    _set_pose(mood)

func _update_memory_label() -> void:
    var ctx: Dictionary = memory.context_for_ai()
    memory_label.text = "Remembered: %d discoveries · %d preferences" % [ctx.known_facts.size(), ctx.preferences.size()]

func _on_clear_memory() -> void:
    memory.clear_all()
    _update_memory_label()
    _say("Oh... my little notebook is empty again. We can discover things anew.", "curious")
