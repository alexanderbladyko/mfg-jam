class_name OrbitMovement
extends Ability

@export var move_speed: float = 130.0
@export var orbit_radius: float = 330.0
@export var orbit_speed: float = 0.5


var _angle: float = 0.0


func setup(enemy: Enemy) -> void:
	super(enemy)
	_angle = (host.global_position - host.player_pos()).angle()


func tick(delta: float) -> void:
	_angle += orbit_speed * delta
	var target := host.player_pos() + Vector2.from_angle(_angle) * orbit_radius
	host.global_position = host.global_position.move_toward(target, move_speed * delta)
	host.sprite.rotation = host.to_player().angle()
