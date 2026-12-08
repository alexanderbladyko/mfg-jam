class_name RadialShotAbility
extends PlayerAbility

@export var count: int = 11
@export var start_angle_deg: float = 0.0
@export var projectile_scene: PackedScene


func on_activate() -> void:
	var n := maxi(count, 1)
	for i in n:
		var angle := deg_to_rad(start_angle_deg) + TAU * float(i) / float(n)
		host.shoot_dir(projectile_scene, Vector2.from_angle(angle))
