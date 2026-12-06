class_name Enemy
extends Node2D

const PROJECTILE := preload("res://src/game/projectile.tscn")

@export var max_hp: int = 2
@export var move_speed: float = 70.0
@export var beats_per_shot: int = 2
@export var projectile_speed: float = 220.0

var hp: int = 2

var _beats: int = 0

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	hp = max_hp
	Arena.current.conductor.beat.connect(_on_beat)


func _physics_process(delta: float) -> void:
	move(delta)
	sprite.modulate = sprite.modulate.lerp(Color.WHITE, clampf(delta * 8.0, 0.0, 1.0))
	var r := Arena.current.bounds().grow(-30.0)
	global_position = global_position.clamp(r.position, r.end)


func move(_delta: float) -> void:
	pass


func shoot() -> void:
	shoot_dir(to_player())


func player_pos() -> Vector2:
	return Arena.current.player.global_position


func to_player() -> Vector2:
	var d := player_pos() - global_position
	return d.normalized() if d.length() > 1.0 else Vector2.DOWN


func shoot_dir(dir: Vector2) -> void:
	var p := PROJECTILE.instantiate() as Projectile
	p.damage = 1
	Arena.current.projectiles.add_child(p)
	p.setup(global_position + dir * 30.0, dir, projectile_speed, self)


func take_damage(amount: int, _from: Node = null) -> void:
	if hp <= 0:
		return
	hp -= amount
	sprite.modulate = Color(3, 3, 3)
	if hp <= 0:
		Arena.current.on_enemy_killed(self)
		queue_free()


func _on_beat(_index: int) -> void:
	_beats += 1
	if _beats % beats_per_shot == 0:
		shoot()
