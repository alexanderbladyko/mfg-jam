extends Node

signal changed

const SAVE_PATH := "user://progress.json"

var currency: int = 0
var unlocked_upgrades: Array[String] = []
var selected_ability: String = ""


func _ready() -> void:
	load_profile()


func add_money(money: int) -> void:
	currency += money
	save()
	changed.emit()


func spend(amount: int) -> bool:
	if amount < 0 or currency < amount:
		return false
	currency -= amount
	save()
	changed.emit()
	return true


func unlock_upgrade(id: String) -> bool:
	if id.is_empty() or unlocked_upgrades.has(id):
		return false
	unlocked_upgrades.append(id)
	save()
	changed.emit()
	return true


func has_upgrade(id: String) -> bool:
	return unlocked_upgrades.has(id)


func select_ability(id: String) -> bool:
	if not id.is_empty() and not has_upgrade(id):
		return false
	if selected_ability == id:
		return false
	selected_ability = id
	save()
	changed.emit()
	return true


func save() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify({
		"currency": currency,
		"unlocked_upgrades": unlocked_upgrades,
		"selected_ability": selected_ability,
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
	unlocked_upgrades.clear()
	for id: Variant in data.get("unlocked_upgrades", []):
		if typeof(id) == TYPE_STRING and not unlocked_upgrades.has(id):
			unlocked_upgrades.append(id)
	selected_ability = str(data.get("selected_ability", ""))
	if not selected_ability.is_empty() and not has_upgrade(selected_ability):
		selected_ability = ""


func reset() -> void:
	currency = 0
	unlocked_upgrades.clear()
	selected_ability = ""
	save()
	changed.emit()
