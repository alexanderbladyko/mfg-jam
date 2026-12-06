class_name Ability
extends Resource

@export var beats_per_use: int = 0
@export var beat_offset: int = 0

var host: Enemy = null


func setup(enemy: Enemy) -> void:
	host = enemy


func tick(_delta: float) -> void:
	pass


func on_beat(index: int) -> void:
	if beats_per_use > 0 and (index + beat_offset) % beats_per_use == 0:
		use()


func use() -> void:
	pass
