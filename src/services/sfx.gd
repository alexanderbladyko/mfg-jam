extends Node

const ENEMY_SHOOT: AudioStream = preload("res://assets/sounds/enemy_shoot.wav")
const PARRY: AudioStream = preload("res://assets/sounds/parry.wav")
const PLAYER_HIT: AudioStream = preload("res://assets/sounds/player_hit.wav")
const HOVER: AudioStream = preload("res://assets/sounds/hover.wav")
const SELECTION: AudioStream = preload("res://assets/sounds/menu_selection.wav")

const BUS := &"SFX"
const VOICES := 16

var _voices: Array[AudioStreamPlayer] = []
var _next: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in VOICES:
		var voice := AudioStreamPlayer.new()
		voice.bus = BUS
		add_child(voice)
		_voices.append(voice)
	get_tree().node_added.connect(_on_node_added)
	_wire_tree(get_tree().root)


func play(stream: AudioStream, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	if stream == null:
		return
	var voice := _voices[_next]
	_next = (_next + 1) % _voices.size()
	voice.stream = stream
	voice.volume_db = volume_db
	voice.pitch_scale = pitch
	voice.play()


func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		_wire_button(node as BaseButton)


func _wire_tree(node: Node) -> void:
	if node is BaseButton:
		_wire_button(node as BaseButton)
	for child in node.get_children():
		_wire_tree(child)


func _wire_button(button: BaseButton) -> void:
	if button.has_meta("sfx_wired"):
		return
	button.set_meta("sfx_wired", true)
	button.mouse_entered.connect(func() -> void:
		if not button.disabled:
			play(HOVER))
	button.pressed.connect(func() -> void: play(SELECTION))
