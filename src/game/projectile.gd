class_name Projectile
extends Area2D

enum Team { ENEMY, PLAYER }

const LAYER_ENEMY_SHOT := 4
const LAYER_PLAYER_SHOT := 8
const MASK_PLAYER := 1
const MASK_ENEMY := 2

@export var team: Team = Team.ENEMY
@export var speed: float = 230.0
@export var damage: int = 1
@export var lifetime: float = 8.0
@export var parried_scene: PackedScene

var _age: float = 0.0


static func spawn(scene: PackedScene, at: Vector2, dir: Vector2) -> Projectile:
	if scene == null:
		return null
	var p := scene.instantiate() as Projectile
	if p == null:
		push_error("Сцена снаряда без скрипта Projectile: %s" % scene.resource_path)
		return null
	Arena.current.projectiles.add_child(p)
	p.global_position = at
	p.global_rotation = dir.angle()
	return p


func _ready() -> void:
	if team == Team.PLAYER:
		collision_layer = LAYER_PLAYER_SHOT
		collision_mask = MASK_ENEMY
	else:
		collision_layer = LAYER_ENEMY_SHOT
		collision_mask = MASK_PLAYER
	area_entered.connect(_on_area_entered)


func _physics_process(delta: float) -> void:
	_age += delta
	global_position += Vector2.from_angle(global_rotation) * speed * delta
	if _age >= lifetime or not Arena.current.bounds().grow(64.0).has_point(global_position):
		queue_free()


func parry() -> void:
	spawn(parried_scene, global_position, Vector2.from_angle(global_rotation + PI))
	queue_free()


func _on_area_entered(area: Area2D) -> void:
	var target := area.get_parent()
	if target.has_method("take_damage"):
		target.take_damage(damage, self)
		queue_free()
