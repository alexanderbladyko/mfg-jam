class_name WaveParams
extends Resource

enum Kind { SCOUT, SNIPER, HEAVY }

@export var time: float = 0.0
@export var scouts: int = 0
@export var snipers: int = 0
@export var heavies: int = 0


func count(kind: Kind) -> int:
	match kind:
		Kind.SCOUT:
			return scouts
		Kind.SNIPER:
			return snipers
		Kind.HEAVY:
			return heavies
	return 0
