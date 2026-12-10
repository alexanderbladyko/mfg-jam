extends Control

@onready var continue_button: Button = $ContinueButton


func _ready() -> void:
	continue_button.disabled = not Progress.has_profile


func _on_button_pressed() -> void:
	Progress.reset()
	get_tree().change_scene_to_file("res://src/worlds/ftue.tscn")


func _on_continue_button_pressed() -> void:
	get_tree().change_scene_to_file("res://src/shop.tscn")
