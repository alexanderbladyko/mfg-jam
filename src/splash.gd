extends Control


func _on_animated_sprite_2d_animation_finished() -> void:
	await get_tree().create_timer(4.0).timeout
	get_tree().change_scene_to_file("res://src/main.tscn")
