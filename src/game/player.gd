class_name Player
extends Node2D

signal hp_changed(hp: int, max_hp: int)
signal died

@export var max_hp: int = 5
@export var move_speed: float = 280.0
@export var parry_active_time: float = 0.16
@export var miss_lockout_time: float = 0.45
@export var invulnerable_time: float = 0.9

var hp: int = 5
var is_dead: bool = false

var _parry_timer: float = 0.0
var _lockout_timer: float = 0.0
var _invuln_timer: float = 0.0
var _last_parry_beat: int = -1

@onready var sprite: Sprite2D = $Sprite2D
@onready var parry_zone: Area2D = $ParryZone
@onready var ring: Sprite2D = $ParryZone/Ring


func _ready() -> void:
	hp = max_hp
	hp_changed.emit(hp, max_hp)


func is_locked_out() -> bool:
	return _lockout_timer > 0.0


func _physics_process(delta: float) -> void:
	_parry_timer = maxf(_parry_timer - delta, 0.0)
	_lockout_timer = maxf(_lockout_timer - delta, 0.0)
	_invuln_timer = maxf(_invuln_timer - delta, 0.0)
	if is_dead:
		return

	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	position += dir * move_speed * delta
	var r := Arena.current.bounds().grow(-28.0)
	position = position.clamp(r.position, r.end)

	if Input.is_action_just_pressed("parry"):
		_try_parry()
	if _parry_timer > 0.0:
		_sweep()

	ring.modulate = Color(0.6, 1, 1, 0.9) if _parry_timer > 0.0 else Color(1, 1, 1, 0.15)
	sprite.modulate.a = 0.4 if _invuln_timer > 0.0 else 1.0


func _try_parry() -> void:
	var arena := Arena.current
	var c := arena.conductor
	if arena.is_over or is_locked_out():
		return
	if not c.in_window() or c.beat_index == _last_parry_beat:
		_lockout_timer = miss_lockout_time
		arena.popup("MISS", global_position, Color(1, 0.4, 0.4))
		return
	_last_parry_beat = c.beat_index
	_parry_timer = parry_active_time
	_sweep()


func _sweep() -> void:
	for area in parry_zone.get_overlapping_areas():
		if area is Projectile and (area as Projectile).team == Projectile.Team.ENEMY:
			(area as Projectile).parry()
			Arena.current.on_projectile_parried(area.global_position)


func take_damage(amount: int, _from: Node = null) -> void:
	if is_dead or _invuln_timer > 0.0:
		return
	hp = maxi(hp - amount, 0)
	_invuln_timer = invulnerable_time
	hp_changed.emit(hp, max_hp)
	Arena.current.popup("-%d" % amount, global_position, Color(1, 0.35, 0.35))
	if hp == 0:
		is_dead = true
		visible = false
		died.emit()
