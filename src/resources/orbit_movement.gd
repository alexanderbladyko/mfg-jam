class_name OrbitMovement
extends Ability

@export var move_speed: float = 130.0
@export var approach_speed: float = 45.0
@export var orbit_speed: float = 0.5

var _angle: float = 0.0
var _radius: float = 0.0


func setup(enemy: Enemy) -> void:
	super(enemy)
	var offset := host.global_position - host.player_pos()
	_angle = offset.angle()
	_radius = offset.length()


func tick(delta: float) -> void:
	_angle += orbit_speed * delta
	_radius = maxf(_radius - approach_speed * delta, 0.0)
	var target := host.player_pos() + Vector2.from_angle(_angle) * _radius
	host.global_position = host.global_position.move_toward(target, move_speed * delta)
	host.sprite.rotation = host.to_player().angle()
