class_name DriftMovement
extends Ability

@export var move_speed: float = 120.0
@export var wobble: float = 0.5
@export var wobble_speed: float = 1.5
@export var spin_speed: float = 1.0
@export var hero_distance: float = 300.0

var _time: float = 0.0


func setup(enemy: Enemy) -> void:
	super(enemy)
	_time = randf() * TAU


func tick(delta: float) -> void:
	_time += delta
	var dir := host.to_player()
	var dist := host.global_position.distance_to(host.player_pos())
	var move := dir
	if dist <= hero_distance:
		var side := Vector2(-dir.y, dir.x) * sin(_time * wobble_speed) * wobble
		var keep := -dir * clampf((hero_distance - dist) / maxf(hero_distance, 1.0), 0.0, 1.0)
		move = side + keep
		if move.length() > 0.001:
			move = move.normalized()
		else:
			move = Vector2.ZERO
	host.global_position += move * move_speed * delta
	host.sprite.rotation += delta * spin_speed
