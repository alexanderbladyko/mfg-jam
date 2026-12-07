class_name Player
extends Node2D

signal hp_changed(hp: int, max_hp: int)
signal died
signal eleven_hit

const MOUSE_DEADZONE := 8.0

@export var params: PlayerParams

var hp: int = 0
var max_hp: int = 0
var is_dead: bool = false

var _parry_timer: float = 0.0
var _invuln_timer: float = 0.0
var _last_parry_beat: int = -1

var _successful_beats_count: int = 0

@onready var sprite: Sprite2D = $Sprite2D
@onready var parry_zone: Area2D = $ParryZone
@onready var ring: Sprite2D = $ParryZone/Ring


func _ready() -> void:
	max_hp = params.initial_hp
	hp = max_hp
	hp_changed.emit(hp, max_hp)


func in_parry_window() -> bool:
	return Arena.current.conductor.time_since_beat <= params.parry_window
	


func _physics_process(delta: float) -> void:
	_parry_timer = maxf(_parry_timer - delta, 0.0)
	_invuln_timer = maxf(_invuln_timer - delta, 0.0)
	if is_dead:
		return

	position += _move_direction() * params.move_speed * delta
	var r := Arena.current.bounds().grow(-28.0)
	position = position.clamp(r.position, r.end)

	if Input.is_action_just_pressed("parry"):
		_try_parry()
	if _parry_timer > 0.0:
		_sweep()

	ring.modulate = Color(0.6, 1, 1, 0.9) if _parry_timer > 0.0 else Color(1, 1, 1, 0.15)
	sprite.modulate.a = 0.4 if _invuln_timer > 0.0 else 1.0


func _move_direction() -> Vector2:
	if params.mouse_input:
		var to_mouse := get_global_mouse_position() - global_position
		if to_mouse.length() > MOUSE_DEADZONE:
			return to_mouse.normalized()
		return Vector2.ZERO

	return Input.get_vector("move_left", "move_right", "move_up", "move_down")
	


func _try_parry() -> void:
	var beat := Arena.current.conductor.beat_index
	if not in_parry_window() or beat == _last_parry_beat:
		return
	_successful_beats_count += 1
	
	if _successful_beats_count == 11:
		eleven_hit.emit()
		_successful_beats_count = 0

	_last_parry_beat = beat
	_parry_timer = params.parry_active_time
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
	_invuln_timer = params.invulnerable_time
	hp_changed.emit(hp, max_hp)
	Arena.current.popup("-%d" % amount, global_position, Color(1, 0.35, 0.35))
	if hp == 0:
		is_dead = true
		visible = false
		died.emit()
