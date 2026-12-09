class_name UpgradeButton
extends VBoxContainer

signal hovered(description: String)
signal unhovered

@export var upgrade_id: String = ""

@onready var button := find_child("Button") as Button
@onready var price_control := find_child("Price") as Label


func _ready() -> void:
	button.pressed.connect(_on_pressed)
	button.mouse_entered.connect(_on_mouse_entered)
	button.mouse_exited.connect(_on_mouse_exited)
	Progress.changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	var upgrade := Upgrades.get_upgrade(upgrade_id)
	if upgrade == null:
		button.disabled = true
		button.text = upgrade_id
		price_control.text = "?"
		return

	button.disabled = not Upgrades.can_buy(upgrade_id)
	button.icon = upgrade.icon
	button.text = "" if upgrade.icon else upgrade_id
	button.tooltip_text = upgrade.description

	price_control.text = str(upgrade.price)
	var affordable := Progress.currency >= upgrade.price
	price_control.modulate = Color.WHITE if affordable else Color(1.0, 0.45, 0.45)


func _on_pressed() -> void:
	Upgrades.buy(upgrade_id)


func _on_mouse_entered() -> void:
	var upgrade := Upgrades.get_upgrade(upgrade_id)
	hovered.emit(upgrade.description if upgrade else "")


func _on_mouse_exited() -> void:
	unhovered.emit()
