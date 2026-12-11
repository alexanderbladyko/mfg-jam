class_name WorldButton
extends Button

const SELECTED_SCALE := 1.5

@export var world_index: int = 1

var _base_size: Vector2 = Vector2.ZERO


func _ready() -> void:
	_base_size = custom_minimum_size
	pressed.connect(_on_pressed)
	Progress.changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	var blocked = "\nBeat WORLD %d to unlock" % (world_index - 1) if not Progress.is_world_unlocked(world_index) else ""
	text = "WORLD %d %s" % [world_index, blocked]
	disabled = not Progress.is_world_unlocked(world_index)
	var selected := Progress.selected_world == world_index
	custom_minimum_size = _base_size * (SELECTED_SCALE if selected else 1.0)


func _on_pressed() -> void:
	Progress.select_world(world_index)
