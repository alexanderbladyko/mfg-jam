class_name Conductor
extends Node

signal beat(index: int)

@export var bpm: float = 110.0
@export var parry_window: float = 0.22

var beat_index: int = 0
var time_since_beat: float = 0.0
var running: bool = true


func duration() -> float:
	return 60.0 / bpm


func in_window() -> bool:
	return time_since_beat <= parry_window


func _process(delta: float) -> void:
	if not running:
		return
	time_since_beat += delta
	if time_since_beat >= duration():
		time_since_beat -= duration()
		beat_index += 1
		beat.emit(beat_index)
