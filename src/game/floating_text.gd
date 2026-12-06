class_name FloatingText
extends Node2D

static func spawn(parent: Node, text: String, world_pos: Vector2, color: Color) -> void:
	var node := FloatingText.new()
	parent.add_child(node)
	node.global_position = world_pos
	node._build(text, color)


func _build(text: String, color: Color) -> void:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", color)
	label.add_theme_constant_override("outline_size", 6)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	label.size = Vector2(160, 30)
	label.position = Vector2(-80, -15)
	add_child(label)

	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(self, "position:y", position.y - 48.0, 0.65).set_ease(Tween.EASE_OUT)
	t.tween_property(label, "modulate:a", 0.0, 0.65).set_delay(0.15)
	t.chain().tween_callback(queue_free)
