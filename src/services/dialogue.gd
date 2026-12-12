extends Node

signal started(id: String)
signal line_changed(line: DialogueLine)
signal finished(id: String)

const DIALOGUE_DIR := "res://src/dialogue"
const BOX_SCENE: PackedScene = preload("res://src/dialogue/dialogue_box.tscn")

var is_active: bool = false

var _box: DialogueBox = null
var _id: String = ""
var _lines: Array[DialogueLine] = []
var _index: int = -1
var _was_paused: bool = false
var _paths: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_index_dialogues()


func start_dialogue(id: String) -> void:
	if is_active:
		push_warning("Dialogue: '%s' is already playing, ignoring '%s'" % [_id, id])
		return

	var data := _load(id)
	if data == null:
		return
	if data.lines.is_empty():
		push_warning("Dialogue: '%s' has no lines" % id)
		return

	_id = id
	_lines = data.lines
	_index = -1
	is_active = true
	_was_paused = get_tree().paused
	get_tree().paused = true

	_box = BOX_SCENE.instantiate() as DialogueBox
	_box.advanced.connect(_advance)
	add_child(_box)

	started.emit(id)
	_advance()
	await finished


func start_dialogue_once(id: String) -> void:
	if Progress.has_seen_dialogue(id) or _load(id) == null:
		return
	Progress.mark_dialogue_seen(id)
	await start_dialogue(id)


func skip() -> void:
	if is_active:
		_stop()


func _advance() -> void:
	_index += 1
	if _index >= _lines.size():
		_stop()
		return
	var line := _lines[_index]
	_box.show_line(line)
	line_changed.emit(line)


func _stop() -> void:
	var id := _id
	if _box != null:
		_box.queue_free()
		_box = null
	_lines = []
	_index = -1
	_id = ""
	is_active = false
	get_tree().paused = _was_paused
	finished.emit(id)


func _load(id: String) -> DialogueData:
	var path: String = _paths.get(id.to_lower(), "")
	if path.is_empty() or not ResourceLoader.exists(path):
		push_error("Dialogue: no dialogue named '%s' in %s" % [id, DIALOGUE_DIR])
		return null
	var data := load(path) as DialogueData
	if data == null:
		push_error("Dialogue: %s is not a DialogueData resource" % path)
	return data


func _index_dialogues() -> void:
	_paths.clear()
	var dir := DirAccess.open(DIALOGUE_DIR)
	if dir == null:
		push_error("Dialogue: cannot open %s" % DIALOGUE_DIR)
		return
	for file in dir.get_files():
		var name := file.trim_suffix(".remap")
		if not name.ends_with(".tres"):
			continue
		_paths[name.trim_suffix(".tres").to_lower()] = "%s/%s" % [DIALOGUE_DIR, name]
