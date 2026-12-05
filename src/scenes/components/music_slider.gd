extends "res://src/scenes/components/slider.gd"

const BUS_NAME: StringName = &"Music"


func _ready() -> void:
	super()
	value_changed.connect(_set_bus_volume)
	_sync_value_from_bus()


func _sync_value_from_bus() -> void:
	var bus_index := AudioServer.get_bus_index(BUS_NAME)
	if bus_index >= 0:
		value = AudioServer.get_bus_volume_linear(bus_index) * 100.0


func _set_bus_volume(percent: float) -> void:
	var bus_index := AudioServer.get_bus_index(BUS_NAME)
	if bus_index >= 0:
		AudioServer.set_bus_volume_linear(bus_index, clampf(percent / 100.0, 0.0, 1.0))
