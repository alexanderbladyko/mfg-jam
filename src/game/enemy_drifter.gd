class_name EnemyDrifter
extends Enemy

@export var keep_distance: float = 230.0

var _time: float = 0.0


func _ready() -> void:
	max_hp = 2
	move_speed = 80.0
	beats_per_shot = 2
	projectile_speed = 215.0
	super()
	_time = randf() * TAU


func move(delta: float) -> void:
	_time += delta
	var dir := to_player()
	var radial := dir * signf(global_position.distance_to(player_pos()) - keep_distance)
	var side := Vector2(-dir.y, dir.x) * sin(_time * 1.5)
	global_position += (radial + side).normalized() * move_speed * delta
	sprite.rotation += delta
