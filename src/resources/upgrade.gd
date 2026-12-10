class_name Upgrade
extends Resource

@export var id: String = ""
@export var price: int = 0
@export_multiline var description: String = ""
@export var icon: Texture2D
@export var requires: String = ""
@export var ability: PlayerAbility


func apply(player: Player) -> void:
	if ability and Progress.selected_ability == id:
		player.add_ability(ability)
