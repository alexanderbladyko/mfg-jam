class_name WorldButton
extends Button

const SELECTED_SCALE := 1.2

@export var world_index: int = 1

var _base_size: Vector2 = Vector2.ZERO

const WORLD_NAMES = [
	"EASY",
	"HARD",
	"INSANE",
]

func _ready() -> void:
	_base_size = custom_minimum_size
	pressed.connect(_on_pressed)
	Progress.changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	var blocked = "\nBeat %s to unlock" % WORLD_NAMES[world_index - 1] if not Progress.is_world_unlocked(world_index) else ""
	text = "%s %s" % [WORLD_NAMES[world_index - 1], blocked]
	disabled = not Progress.is_world_unlocked(world_index)
	var selected := Progress.selected_world == world_index
	custom_minimum_size = _base_size * (SELECTED_SCALE if selected else 1.0)


func _on_pressed() -> void:
	Progress.select_world(world_index)
