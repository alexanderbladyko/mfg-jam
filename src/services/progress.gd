extends Node

signal changed

const SAVE_PATH := "user://progress.json"

var currency: int = 0


func _ready() -> void:
	load_profile()


func end_run(money: int) -> void:
	currency += money
	save()
	changed.emit()


func save() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify({
		"currency": currency,
	}, "\t"))


func load_profile() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var data: Variant = JSON.parse_string(file.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		return
	currency = int(data.get("currency", 0))


func reset() -> void:
	currency = 0
	save()
	changed.emit()
