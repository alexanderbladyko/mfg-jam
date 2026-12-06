class_name ShootAbility
extends Ability

@export var projectile_speed: float = 220.0
@export var count: int = 1
@export var spread_deg: float = 20.0


func use() -> void:
	var base := host.to_player().angle()
	for i in count:
		var offset := deg_to_rad(spread_deg) * (i - (count - 1) * 0.5)
		host.shoot_dir(Vector2.from_angle(base + offset), projectile_speed)
