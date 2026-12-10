extends RefCounted
class_name MimiMemory

const SAVE_PATH := "user://mimi_learning.cfg"
var facts: Array[String] = []
var preferences: Array[String] = []
var experiences: Array[String] = []
var recent_dialogue: Array[Dictionary] = []

func _init() -> void:
    _load()

func learn(fact: String) -> void:
    var clean := fact.strip_edges()
    if clean == "":
        return
    if not facts.has(clean):
        facts.append(clean)
        while facts.size() > 80:
            facts.pop_front()
        _save()

func note_preference(preference: String) -> void:
    var clean := preference.strip_edges()
    if clean == "":
        return
    if not preferences.has(clean):
        preferences.append(clean)
        while preferences.size() > 40:
            preferences.pop_front()
        _save()

func add_experience(experience: String) -> void:
    var clean := experience.strip_edges()
    if clean == "":
        return
    experiences.append(clean)
    while experiences.size() > 50:
        experiences.pop_front()
    _save()

func add_dialogue(role: String, content: String) -> void:
    var clean := content.strip_edges()
    if clean == "":
        return
    recent_dialogue.append({"role": "assistant" if role == "assistant" else "user", "content": clean.substr(0, 600)})
    while recent_dialogue.size() > 20:
        recent_dialogue.pop_front()
    _save()

func get_recent_dialogue() -> Array:
    return recent_dialogue.duplicate(true)

func context_for_ai() -> Dictionary:
    return {
        "known_facts": facts.slice(maxi(0, facts.size() - 40), facts.size()),
        "preferences": preferences.slice(maxi(0, preferences.size() - 25), preferences.size()),
        "experiences": experiences.slice(maxi(0, experiences.size() - 20), experiences.size())
    }

func clear_all() -> void:
    facts.clear()
    preferences.clear()
    experiences.clear()
    recent_dialogue.clear()
    _save()

func _load() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(SAVE_PATH) != OK:
        return
    facts.assign(cfg.get_value("learning", "facts", []))
    preferences.assign(cfg.get_value("learning", "preferences", []))
    experiences.assign(cfg.get_value("learning", "experiences", []))
    recent_dialogue.assign(cfg.get_value("learning", "recent_dialogue", []))

func _save() -> void:
    var cfg := ConfigFile.new()
    cfg.set_value("learning", "facts", facts)
    cfg.set_value("learning", "preferences", preferences)
    cfg.set_value("learning", "experiences", experiences)
    cfg.set_value("learning", "recent_dialogue", recent_dialogue)
    var err := cfg.save(SAVE_PATH)
    if err != OK:
        push_warning("Mimi could not save local memory: %s" % err)
