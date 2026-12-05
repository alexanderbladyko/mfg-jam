class_name CustomSlider
extends Panel

signal value_changed(new_value: float)

const MIN_VALUE := 0.0
const MAX_VALUE := 100.0
const VALUE_STEP := 1.0

@export_range(MIN_VALUE, MAX_VALUE, VALUE_STEP) var value: float = 80.0:
	set(new_value):
		var clamped_value := clampf(new_value, MIN_VALUE, MAX_VALUE)
		if is_equal_approx(value, clamped_value):
			return
		value = clamped_value
		_update_controls()
		value_changed.emit(value)

@onready var slider_control := find_child("Slider") as HSlider
@onready var value_control := find_child("Value") as Label


func _ready() -> void:
	slider_control.min_value = MIN_VALUE
	slider_control.max_value = MAX_VALUE
	slider_control.step = VALUE_STEP
	# The component exists to be dragged, so it must receive mouse events
	# regardless of what the scene file says.
	slider_control.mouse_filter = Control.MOUSE_FILTER_STOP
	slider_control.value_changed.connect(_on_slider_value_changed)
	_update_controls()


func _update_controls() -> void:
	if not is_instance_valid(slider_control):
		return
	if not is_equal_approx(slider_control.value, value):
		slider_control.value = value
	if is_instance_valid(value_control):
		value_control.text = str(int(value))


func _on_slider_value_changed(new_value: float) -> void:
	value = new_value
