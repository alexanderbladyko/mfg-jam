class_name BeatSphere
extends Node2D

@export var radius: float = 64.0
@export var pulse: float = 0.45
@export var idle_color: Color = Color(0.45, 0.55, 0.7, 0.25)
@export var parry_color: Color = Color(0.5, 1.0, 1.0, 0.45)

var _player: Player = null
var _conductor: Conductor = null
var _beat_scale: float = 1.0


func _ready() -> void:
	z_index = -1
	_player = get_parent() as Player
	_bind.call_deferred()


func _bind() -> void:
	if Arena.current:
		_conductor = Arena.current.conductor


func _process(_delta: float) -> void:
	if _conductor == null:
		return
	var t := clampf(_conductor.time_since_beat / _conductor.duration(), 0.0, 1.0)
	_beat_scale = 1.0 + pulse * pow(1.0 - t, 4.0)
	queue_redraw()


func _draw() -> void:
	var color := idle_color
	if _player and _player.in_parry_window():
		color = parry_color
	draw_circle(Vector2.ZERO, radius * _beat_scale, color)
