class_name SlowdownAbility
extends PlayerAbility

@export var duration: float = 3.0
@export_range(0.05, 1.0, 0.05) var time_scale: float = 0.4
@export var affect_music: bool = true
@export var popup_text: String = "SLOW-MO"
@export var popup_color: Color = Color(0.8, 0.7, 1.0)

var _until_msec: int = 0


func setup(player: Player) -> void:
	super(player)
	_until_msec = 0


func on_activate() -> void:
	Engine.time_scale = time_scale
	_set_music_pitch(time_scale)
	_until_msec = Time.get_ticks_msec() + int(maxf(duration, 0.0) * 1000.0)
	if not popup_text.is_empty():
		Arena.current.popup(popup_text, host.global_position, popup_color)


func tick(_delta: float) -> void:
	if _until_msec == 0:
		return
	if Time.get_ticks_msec() >= _until_msec:
		_until_msec = 0
		Engine.time_scale = 1.0
		_set_music_pitch(1.0)


func _set_music_pitch(value: float) -> void:
	if not affect_music:
		return
	var music := Arena.current.music
	if music:
		music.pitch_scale = value
