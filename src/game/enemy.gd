class_name Enemy
extends Node2D

const PROJECTILE := preload("res://src/game/projectile.tscn")

@export var max_hp: int = 2
@export var abilities: Array[Ability] = []

var hp: int = 2

var _abilities: Array[Ability] = []

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	hp = max_hp
	for ability in abilities:
		var instance := ability.duplicate() as Ability
		instance.setup(self)
		_abilities.append(instance)
	Arena.current.conductor.beat.connect(_on_beat)


func _physics_process(delta: float) -> void:
	for ability in _abilities:
		ability.tick(delta)
	sprite.modulate = sprite.modulate.lerp(Color.WHITE, clampf(delta * 8.0, 0.0, 1.0))
	var r := Arena.current.bounds().grow(-30.0)
	global_position = global_position.clamp(r.position, r.end)


func player_pos() -> Vector2:
	return Arena.current.player.global_position


func to_player() -> Vector2:
	var d := player_pos() - global_position
	return d.normalized() if d.length() > 1.0 else Vector2.DOWN


func shoot_dir(dir: Vector2, speed: float) -> void:
	var p := PROJECTILE.instantiate() as Projectile
	p.damage = 1
	Arena.current.projectiles.add_child(p)
	p.setup(global_position + dir * 30.0, dir, speed, self)


func take_damage(amount: int, _from: Node = null) -> void:
	if hp <= 0:
		return
	hp -= amount
	sprite.modulate = Color(3, 3, 3)
	if hp <= 0:
		Arena.current.on_enemy_killed(self)
		queue_free()


func _on_beat(index: int) -> void:
	for ability in _abilities:
		ability.on_beat(index)
