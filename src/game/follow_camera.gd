class_name FollowCamera
extends Camera2D

var _arena: Arena = null


func bind(arena: Arena) -> void:
	_arena = arena
	global_position = arena.player.global_position
	reset_smoothing()


func _process(_delta: float) -> void:
	if _arena:
		global_position = _arena.player.global_position
