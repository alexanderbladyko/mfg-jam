extends Control

const ABILITY_BUTTON := preload("res://src/scenes/components/ability_button.tscn")

@onready var currency_label: Label = $CurrencyLabel
@onready var description_label: Label = $DescriptionLabel
@onready var ability_list: HBoxContainer = $AbilityList


func _ready() -> void:
	Progress.changed.connect(_refresh)
	for node in find_children("*", "UpgradeButton", true, false):
		var button := node as UpgradeButton
		button.hovered.connect(_on_upgrade_hovered)
		button.unhovered.connect(_on_upgrade_unhovered)
	_build_ability_list()
	_refresh()
	description_label.text = ""
	Dialogue.start_dialogue_once.call_deferred("skill_tree")


func _build_ability_list() -> void:
	for id: String in Upgrades.ability_upgrades():
		var button := ABILITY_BUTTON.instantiate() as AbilityButton
		button.upgrade_id = id
		button.hovered.connect(_on_upgrade_hovered)
		button.unhovered.connect(_on_upgrade_unhovered)
		ability_list.add_child(button)


func _refresh() -> void:
	currency_label.text = "COINS %d" % Progress.currency


func _on_upgrade_hovered(description: String) -> void:
	description_label.text = description


func _on_upgrade_unhovered() -> void:
	description_label.text = ""


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://src/worlds/world%d.tscn" % Progress.selected_world)


func _on_button_2_pressed() -> void:
	Progress.add_money(10)


func _on_button_3_pressed() -> void:
	Progress.add_money(-10)
