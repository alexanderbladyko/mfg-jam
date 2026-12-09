extends Control

@onready var currency_label: Label = $CurrencyLabel
@onready var description_label: Label = $DescriptionLabel


func _ready() -> void:
	Progress.changed.connect(_refresh)
	for node in find_children("*", "UpgradeButton", true, false):
		var button := node as UpgradeButton
		button.hovered.connect(_on_upgrade_hovered)
		button.unhovered.connect(_on_upgrade_unhovered)
	_refresh()
	description_label.text = ""


func _refresh() -> void:
	currency_label.text = "COINS %d" % Progress.currency


func _on_upgrade_hovered(description: String) -> void:
	description_label.text = description


func _on_upgrade_unhovered() -> void:
	description_label.text = ""


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://src/worlds/world1.tscn")


func _on_button_2_pressed() -> void:
	Progress.add_money(1)


func _on_button_3_pressed() -> void:
	Progress.add_money(-1)
