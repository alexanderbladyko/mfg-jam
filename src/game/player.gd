class_name Player
extends Node2D

signal hp_changed(hp: int, max_hp: int)
signal died
signal eleven_hit
signal ability_ready_changed(is_ready: bool)
signal parry_count_changed(count: int)

const MOUSE_DEADZONE := 8.0
const SHOT_SPAWN_OFFSET := 34.0
const PARRY_GOAL := 11

@export var params: PlayerParams
@export var abilities: Array[PlayerAbility] = []

var hp: int = 0
var max_hp: int = 0
var move_speed: float = 0.0
var is_dead: bool = false
var ability_ready: bool = false
var parry_count: int = 0

var _parry_timer: float = 0.0
var _is_invulnerable: bool = false
var _movement_enabled: bool = true

var _invuln_timer: float = 0.0
var _last_parry_beat: int = -1
var _parry_beat: int = -1

var _abilities: Array[PlayerAbility] = []

@onready var sprite: Sprite2D = $Sprite2D
@onready var parry_zone: Area2D = $ParryZone
@onready var ring: Sprite2D = $ParryZone/Ring
@onready var beat_sphere: BeatSphere = $BeatSphere


func _ready() -> void:
	max_hp = params.initial_hp
	move_speed = params.move_speed
	for ability in abilities:
		add_ability(ability)
	Upgrades.apply_all(self)

	hp = max_hp
	hp_changed.emit(hp, max_hp)
	ability_ready_changed.emit(ability_ready)
	parry_count_changed.emit(parry_count)


func get_abilities() -> Array[PlayerAbility]:
	return _abilities


func set_movement_enabled(value: bool) -> void:
	_movement_enabled = value


func set_ability_ready(value: bool) -> void:
	ability_ready = value
	ability_ready_changed.emit(ability_ready)


func _set_parry_count(value: int) -> void:
	parry_count = value
	parry_count_changed.emit(parry_count)


func set_invulnerability(value: bool) -> void:
	_is_invulnerable = value


func _is_protected() -> bool:
	return _is_invulnerable or _invuln_timer > 0.0


func add_ability(ability: PlayerAbility) -> void:
	if ability == null:
		return
	var instance := ability.duplicate() as PlayerAbility
	instance.setup(self)
	_abilities.append(instance)


func in_parry_window() -> bool:
	return Arena.current.conductor.time_since_beat <= params.parry_window
	


func _physics_process(delta: float) -> void:
	_parry_timer = maxf(_parry_timer - delta, 0.0)
	_invuln_timer = maxf(_invuln_timer - delta, 0.0)
	for ability in _abilities:
		ability.tick(delta)
	if is_dead:
		return

	position += _move_direction() * move_speed * delta
	var r := Arena.current.bounds().grow(-28.0)
	position = position.clamp(r.position, r.end)

	if Input.is_action_just_pressed("parry"):
		_try_parry()
	if Input.is_action_just_pressed("ultimate"):
		_use_ability()
	if _parry_timer > 0.0:
		_sweep()

	ring.modulate = Color(0.6, 1, 1, 0.9) if _parry_timer > 0.0 else Color(1, 1, 1, 0.15)
	sprite.modulate.a = 0.4 if _is_protected() else 1.0


func _move_direction() -> Vector2:
	if not _movement_enabled:
		return Vector2.ZERO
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
	_parry_beat = beat
	_parry_timer = params.parry_active_time
	_sweep()


func parry_now() -> void:
	_parry_timer = params.parry_active_time
	_sweep()


## Counts the beat only once, and only while the ultimate is not waiting to be used.
func _credit_parry() -> void:
	if ability_ready or _parry_beat < 0 or _parry_beat == _last_parry_beat:
		return
	_last_parry_beat = _parry_beat
	_set_parry_count(parry_count + 1)
	if parry_count == PARRY_GOAL:
		_set_parry_count(0)
		set_ability_ready(true)
		eleven_hit.emit()


func _use_ability() -> void:
	if is_dead or not ability_ready:
		return
	set_ability_ready(false)
	for ability in _abilities:
		ability.on_activate()


func shoot_dir(scene: PackedScene, dir: Vector2) -> void:
	Projectile.spawn(scene, global_position + dir * SHOT_SPAWN_OFFSET, dir)


func _sweep() -> void:
	var hits := 0
	for area in parry_zone.get_overlapping_areas():
		if area is Projectile and (area as Projectile).team == Projectile.Team.ENEMY:
			(area as Projectile).parry()
			Arena.current.on_projectile_parried(area.global_position)
			hits += 1
	if hits > 0:
		_credit_parry()


func take_damage(amount: int, _from: Node = null) -> void:
	if is_dead or _is_protected():
		return
	hp = maxi(hp - amount, 0)
	_invuln_timer = params.invulnerable_time
	hp_changed.emit(hp, max_hp)
	Arena.current.popup("-%d" % amount, global_position, Color(1, 0.35, 0.35))
	if hp == 0:
		is_dead = true
		visible = false
		died.emit()
