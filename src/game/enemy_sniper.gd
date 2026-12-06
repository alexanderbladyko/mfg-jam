class_name EnemySniper
extends Enemy

@export var orbit_radius: float = 330.0
@export var orbit_speed: float = 0.5
@export var spread_deg: float = 22.0

var _angle: float = 0.0


func _ready() -> void:
	max_hp = 4
	move_speed = 130.0
	beats_per_shot = 4
	projectile_speed = 300.0
	super()
	_angle = (global_position - player_pos()).angle()


func move(delta: float) -> void:
	_angle += orbit_speed * delta
	var target := player_pos() + Vector2.from_angle(_angle) * orbit_radius
	global_position = global_position.move_toward(target, move_speed * delta)
	sprite.rotation = to_player().angle()


func shoot() -> void:
	var base := to_player().angle()
	for i in 3:
		shoot_dir(Vector2.from_angle(base + deg_to_rad(spread_deg) * (i - 1)))
