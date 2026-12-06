class_name Projectile
extends Area2D

enum Team { ENEMY, PLAYER }

const LAYER_ENEMY_SHOT := 4
const LAYER_PLAYER_SHOT := 8
const MASK_PLAYER := 1
const MASK_ENEMY := 2

@export var damage: int = 1
@export var lifetime: float = 8.0

var direction: Vector2 = Vector2.RIGHT
var speed: float = 220.0
var team: Team = Team.ENEMY
var source: Node2D = null

var _age: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D


func setup(start: Vector2, dir: Vector2, shot_speed: float, shooter: Node2D) -> void:
	global_position = start
	direction = dir.normalized()
	speed = shot_speed
	source = shooter


func _ready() -> void:
	area_entered.connect(_on_area_entered)


func _physics_process(delta: float) -> void:
	_age += delta
	global_position += direction * speed * delta
	rotation = direction.angle()
	if _age >= lifetime or not Arena.current.bounds().grow(64.0).has_point(global_position):
		queue_free()


func parry() -> void:
	team = Team.PLAYER
	speed *= 2.0
	if is_instance_valid(source):
		direction = (source.global_position - global_position).normalized()
	else:
		direction = -direction
	collision_layer = LAYER_PLAYER_SHOT
	collision_mask = MASK_ENEMY
	sprite.modulate = Color(0.55, 0.95, 1.0)
	scale = Vector2.ONE * 1.2


func _on_area_entered(area: Area2D) -> void:
	var target := area.get_parent()
	if team == Team.ENEMY and target == source:
		return
	if target.has_method("take_damage"):
		target.take_damage(damage, self)
		queue_free()
