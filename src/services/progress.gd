extends Node

signal changed

const SAVE_PATH := "user://progress.json"
const DEFAULT_UPGRADES: Array[String] = ["give_eleven_shot_1"]
const WORLD_COUNT := 3

var currency: int = 0
var unlocked_upgrades: Array[String] = []
var selected_ability: String = ""
var seen_dialogues: Array[String] = []
var has_profile: bool = false

var unlocked_worlds: int = 1
var selected_world: int = 1


func _ready() -> void:
	load_profile()
	grant_defaults()


func add_money(money: int) -> void:
	currency = maxi(currency + money, 0)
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


func has_seen_dialogue(id: String) -> bool:
	return seen_dialogues.has(id.to_lower())


func mark_dialogue_seen(id: String) -> bool:
	var key := id.to_lower()
	if key.is_empty() or seen_dialogues.has(key):
		return false
	seen_dialogues.append(key)
	save()
	changed.emit()
	return true


func is_world_unlocked(index: int) -> bool:
	return index >= 1 and index <= unlocked_worlds


func select_world(index: int) -> bool:
	if not is_world_unlocked(index) or selected_world == index:
		return false
	selected_world = index
	save()
	changed.emit()
	return true


func complete_world(index: int) -> bool:
	if index < unlocked_worlds or index >= WORLD_COUNT:
		return false
	unlocked_worlds = index + 1
	selected_world = unlocked_worlds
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
		"seen_dialogues": seen_dialogues,
		"unlocked_worlds": unlocked_worlds,
		"selected_world": selected_world,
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
	has_profile = true
	currency = int(data.get("currency", 0))
	unlocked_upgrades.clear()
	for id: Variant in data.get("unlocked_upgrades", []):
		if typeof(id) == TYPE_STRING and not unlocked_upgrades.has(id):
			unlocked_upgrades.append(id)
	seen_dialogues.clear()
	for id: Variant in data.get("seen_dialogues", []):
		if typeof(id) == TYPE_STRING and not seen_dialogues.has(id):
			seen_dialogues.append(id)
	unlocked_worlds = clampi(int(data.get("unlocked_worlds", 1)), 1, WORLD_COUNT)
	selected_world = clampi(int(data.get("selected_world", 1)), 1, unlocked_worlds)
	selected_ability = str(data.get("selected_ability", ""))
	if not selected_ability.is_empty() and not has_upgrade(selected_ability):
		selected_ability = ""


func reset() -> void:
	currency = 0
	unlocked_worlds = 1
	selected_world = 1
	unlocked_upgrades.clear()
	seen_dialogues.clear()
	selected_ability = ""
	grant_defaults()
	save()
	changed.emit()


func grant_defaults() -> void:
	for id: String in DEFAULT_UPGRADES:
		if not unlocked_upgrades.has(id):
			unlocked_upgrades.append(id)
	if selected_ability.is_empty() and not DEFAULT_UPGRADES.is_empty():
		selected_ability = DEFAULT_UPGRADES[0]
