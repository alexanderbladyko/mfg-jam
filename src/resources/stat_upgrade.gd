class_name StatUpgrade
extends Upgrade

enum Stat { MAX_HP, MOVE_SPEED }

@export var stat: Stat = Stat.MAX_HP
@export var amount: float = 1.0


func apply(player: Player) -> void:
	super(player)
	match stat:
		Stat.MAX_HP:
			player.max_hp += int(amount)
		Stat.MOVE_SPEED:
			player.move_speed += amount
