class_name EnemySpawner
extends Node

signal wave_started(wave: int)

const SCENES := {
	WaveParams.Kind.SCOUT: preload("res://src/game/enemy_drifter.tscn"),
	WaveParams.Kind.SNIPER: preload("res://src/game/enemy_sniper.tscn"),
	WaveParams.Kind.HEAVY: preload("res://src/game/enemy_heavy.tscn"),
}

var wave: int = 0
var running: bool = true

var _time: float = 0.0

var _arena: Arena = null


func bind(arena: Arena) -> void:
	_arena = arena


func stop() -> void:
	running = false


func _waves() -> Array[WaveParams]:
	if _arena and _arena.world_params and _arena.world_params.spawner:
		return _arena.world_params.spawner.waves
	return []


func _process(delta: float) -> void:
	if not running or _arena == null:
		return
	var waves := _waves()
	if wave >= waves.size():
		return
	_time += delta
	while wave < waves.size() and _time >= waves[wave].time:
		_spawn_wave(waves[wave])
		wave += 1
		wave_started.emit(wave)


func _spawn_wave(params: WaveParams) -> void:
	for kind in params.enemies:
		var e := (SCENES[kind] as PackedScene).instantiate() as Enemy
		e.position = _random_spot()
		_arena.enemies.add_child(e)


func _random_spot() -> Vector2:
	var r := _arena.bounds().grow(-60.0)
	var from_player := Vector2.from_angle(randf() * TAU) * randf_range(500.0, 500.0)
	return (_arena.player.global_position + from_player).clamp(r.position, r.end)
