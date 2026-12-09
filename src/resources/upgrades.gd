class_name Upgrades
extends RefCounted

const ALL := {
	"give_health_1": preload("res://src/resources/upgrades/give_health_1.tres"),
	"give_health_2": preload("res://src/resources/upgrades/give_health_2.tres"),
	"give_speed_1": preload("res://src/resources/upgrades/give_speed_1.tres"),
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
	return Progress.spend(upgrade.price) and Progress.unlock_upgrade(id)


static func apply_all(player: Player) -> void:
	for id: String in Progress.unlocked_upgrades:
		var upgrade := get_upgrade(id)
		if upgrade:
			upgrade.apply(player)
