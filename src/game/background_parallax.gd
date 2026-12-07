class_name BackgroundParallax
extends Sprite2D

@export var factor: float = 0.3

var _arena: Arena = null


func bind(arena: Arena) -> void:
	_arena = arena
	update_shift()


func _process(_delta: float) -> void:
	if _arena:
		update_shift()


func update_shift() -> void:
	var view := get_viewport_rect().size
	var origin := _arena.camera.get_screen_center_position() - view * 0.5
	var tex_size := texture.get_size() * scale
	var max_shift := Vector2(maxf(tex_size.x - view.x, 0.0), maxf(tex_size.y - view.y, 0.0))
	var shift := (origin * factor).clamp(Vector2.ZERO, max_shift)
	global_position = origin - shift
