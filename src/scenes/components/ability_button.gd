class_name AbilityButton
extends VBoxContainer

signal hovered(description: String)
signal unhovered

const SELECTED_SCALE := 1.5

@export var upgrade_id: String = ""

@onready var button := find_child("Button") as Button

var _base_size: Vector2 = Vector2.ZERO


func _ready() -> void:
	_base_size = button.custom_minimum_size
	button.pressed.connect(_on_pressed)
	button.mouse_entered.connect(_on_mouse_entered)
	button.mouse_exited.connect(_on_mouse_exited)
	Progress.changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	var upgrade := Upgrades.get_upgrade(upgrade_id)
	visible = upgrade != null and Progress.has_upgrade(upgrade_id)
	if upgrade == null:
		return

	button.icon = upgrade.icon
	button.text = "" if upgrade.icon else upgrade_id
	button.tooltip_text = _description()
	var selected := Progress.selected_ability == upgrade_id
	button.custom_minimum_size = _base_size * (SELECTED_SCALE if selected else 1.0)


func _description() -> String:
	var upgrade := Upgrades.get_upgrade(upgrade_id)
	if upgrade == null:
		return ""
	return upgrade.ability.description if upgrade.ability else upgrade.description


func _on_pressed() -> void:
	Progress.select_ability(upgrade_id)


func _on_mouse_entered() -> void:
	hovered.emit(_description())


func _on_mouse_exited() -> void:
	unhovered.emit()
