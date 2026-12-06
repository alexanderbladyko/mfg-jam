class_name DriftMovement
extends Ability

@export var move_speed: float = 80.0
@export var keep_distance: float = 230.0
@export var wobble_speed: float = 1.5
@export var spin_speed: float = 1.0

var _time: float = 0.0


func setup(enemy: Enemy) -> void:
	super(enemy)
	_time = randf() * TAU


func tick(delta: float) -> void:
	_time += delta
	var dir := host.to_player()
	var distance := host.global_position.distance_to(host.player_pos())
	var radial := dir * signf(distance - keep_distance)
	var side := Vector2(-dir.y, dir.x) * sin(_time * wobble_speed)
	host.global_position += (radial + side).normalized() * move_speed * delta
	host.sprite.rotation += delta * spin_speed
