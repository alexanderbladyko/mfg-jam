class_name AbilityStatUpgrade
extends Upgrade

@export var property: StringName = &""
@export var amount: float = 0.0


func apply(player: Player) -> void:
	super(player)
	if Progress.selected_ability != Upgrades.root_ability_id(id):
		return
	for ability in player.get_abilities():
		if not property in ability:
			continue
		var current: Variant = ability.get(property)
		if typeof(current) == TYPE_INT:
			ability.set(property, int(current) + int(amount))
		else:
			ability.set(property, float(current) + amount)
