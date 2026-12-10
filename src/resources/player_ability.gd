class_name PlayerAbility
extends Resource

@export_multiline var description: String = ""

var host: Player = null


func setup(player: Player) -> void:
	host = player


func tick(_delta: float) -> void:
	pass


func on_activate() -> void:
	pass
