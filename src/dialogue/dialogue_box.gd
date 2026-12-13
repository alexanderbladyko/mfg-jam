class_name DialogueBox
extends CanvasLayer

signal advanced

@export var chars_per_second: float = 30.0

@export var click_completes_line: bool = true

@onready var background: TextureRect = $Background
@onready var box_bg: TextureRect = $BoxBg
@onready var portrait: TextureRect = $Portrait
@onready var speaker_label: Label = get_node_or_null("SpeakerLabel") as Label
@onready var text_label: RichTextLabel = $TextLabel
@onready var voice: AudioStreamPlayer = $Voice

var _typed: float = 0.0
var _total: int = 0


func _ready() -> void:
	set_process(false)


func show_line(line: DialogueLine) -> void:
	if line == null:
		return

	background.texture = line.background
	background.visible = line.background != null

	box_bg.texture = line.text_box
	box_bg.visible = line.text_box != null

	portrait.texture = line.portrait
	portrait.visible = line.portrait != null

	if speaker_label != null:
		speaker_label.text = line.speaker.strip_edges()
	text_label.text = line.text.strip_edges()

	if line.voice != null:
		voice.stream = line.voice
		voice.play()

	_start_typing()


func is_typing() -> bool:
	return is_processing()


func complete_line() -> void:
	set_process(false)
	_typed = 0.0
	text_label.visible_characters = -1


func _start_typing() -> void:
	_total = text_label.get_total_character_count()
	if _total <= 0:
		_total = text_label.text.length()
	_typed = 0.0
	if chars_per_second <= 0.0 or _total <= 0:
		complete_line()
		return
	text_label.visible_characters = 0
	set_process(true)


func _process(delta: float) -> void:
	_typed += chars_per_second * delta
	if _typed >= float(_total):
		complete_line()
		return
	text_label.visible_characters = int(_typed)


func _on_catcher_gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button == null or not button.pressed or button.button_index != MOUSE_BUTTON_LEFT:
		return
	if click_completes_line and is_typing():
		complete_line()
		return
	advanced.emit()
