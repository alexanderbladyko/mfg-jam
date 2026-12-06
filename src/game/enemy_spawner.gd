class_name EnemySpawner
extends Node

signal wave_started(wave: int)

const DRIFTER := preload("res://src/game/enemy_drifter.tscn")
const SNIPER := preload("res://src/game/enemy_sniper.tscn")

const WAVES := [
	[DRIFTER, DRIFTER],
	[DRIFTER, SNIPER, DRIFTER],
	[SNIPER, DRIFTER, SNIPER, DRIFTER],
]

@export var delay_between_waves: float = 2.5

var wave: int = 0
var running: bool = true

var _timer: float = 1.5

var _arena: Arena = null


func bind(arena: Arena) -> void:
	_arena = arena


func stop() -> void:
	running = false


func _process(delta: float) -> void:
	if not running or _arena == null:
		return
	if _arena.enemies.get_child_count() > 0:
		return
	if wave >= WAVES.size():
		return
	_timer -= delta
	if _timer <= 0.0:
		_spawn_wave()


func _spawn_wave() -> void:
	for scene in WAVES[wave]:
		var e := scene.instantiate() as Enemy
		_arena.enemies.add_child(e)
		e.global_position = _random_spot()
	wave += 1
	_timer = delay_between_waves
	wave_started.emit(wave)


func _random_spot() -> Vector2:
	var r := _arena.bounds().grow(-60.0)
	var from_player := Vector2.from_angle(randf() * TAU) * randf_range(280.0, 440.0)
	return (_arena.player.global_position + from_player).clamp(r.position, r.end)
