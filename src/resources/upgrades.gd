class_name Upgrades
extends RefCounted

const ALL := {
	"give_health_1": preload("res://src/resources/upgrades/give_health_1.tres"),
	"give_health_2": preload("res://src/resources/upgrades/give_health_2.tres"),
	"give_speed_1": preload("res://src/resources/upgrades/give_speed_1.tres"),
	"give_eleven_shot_1": preload("res://src/resources/upgrades/give_eleven_shot_1.tres"),
	"give_eleven_shot_2": preload("res://src/resources/upgrades/give_eleven_shot_2.tres"),
	"give_slowdown_1": preload("res://src/resources/upgrades/give_slowdown_1.tres"),
	"give_slowdown_2": preload("res://src/resources/upgrades/give_slowdown_2.tres"),
	"give_invulnerability_1": preload("res://src/resources/upgrades/give_invulnerability_1.tres"),
	"give_invulnerability_2": preload("res://src/resources/upgrades/give_invulnerability_2.tres"),
}


static func get_upgrade(id: String) -> Upgrade:
	return ALL.get(id, null)


static func is_unlocked(id: String) -> bool:
	return Progress.has_upgrade(id)


static func is_available(id: String) -> bool:
	var upgrade := get_upgrade(id)
	if upgrade == null or Progress.has_upgrade(id):
		return false
	return upgrade.requires.is_empty() or Progress.has_upgrade(upgrade.requires)


static func can_buy(id: String) -> bool:
	var upgrade := get_upgrade(id)
	return is_available(id) and Progress.currency >= upgrade.price


static func buy(id: String) -> bool:
	if not can_buy(id):
		return false
	var upgrade := get_upgrade(id)
	if not (Progress.spend(upgrade.price) and Progress.unlock_upgrade(id)):
		return false
	var ability_id := root_ability_id(id)
	if not ability_id.is_empty():
		Progress.select_ability(ability_id)
	return true


static func ability_upgrades() -> Array[String]:
	var ids: Array[String] = []
	for id: String in ALL:
		if get_upgrade(id).ability:
			ids.append(id)
	return ids


static func root_ability_id(id: String) -> String:
	var upgrade := get_upgrade(id)
	while upgrade and upgrade.ability == null:
		upgrade = get_upgrade(upgrade.requires)
	return upgrade.id if upgrade else ""


static func apply_all(player: Player) -> void:
	for id: String in Progress.unlocked_upgrades:
		var upgrade := get_upgrade(id)
		if upgrade and not upgrade is AbilityStatUpgrade:
			upgrade.apply(player)
	for id: String in Progress.unlocked_upgrades:
		var upgrade := get_upgrade(id)
		if upgrade is AbilityStatUpgrade:
			upgrade.apply(player)
