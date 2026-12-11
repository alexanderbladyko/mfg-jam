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
var _spawn_timer: float = 0.0
var _arena: Arena = null


func bind(arena: Arena) -> void:
	_arena = arena


func stop() -> void:
	running = false


func alive(kind: WaveParams.Kind) -> int:
	var total := 0
	for child in _arena.enemies.get_children():
		var enemy := child as Enemy
		if enemy and enemy.kind == kind and not enemy.is_queued_for_deletion():
			total += 1
	return total


func _params() -> SpawnerParams:
	if _arena and _arena.world_params:
		return _arena.world_params.spawner
	return null


func _process(delta: float) -> void:
	if not running or _arena == null or _arena.is_over:
		return
	var params := _params()
	if params == null:
		return
	_time += delta
	_advance_waves(params.waves)
	_spawn_timer -= delta
	if _spawn_timer > 0.0:
		return
	var current := _current_wave(params.waves)
	if current == null:
		return
	for kind: WaveParams.Kind in SCENES:
		if alive(kind) < current.count(kind):
			_spawn(kind)
			_spawn_timer = maxf(params.spawn_interval, 0.0)
			return


func _advance_waves(waves: Array[WaveParams]) -> void:
	while wave < waves.size() and _time >= waves[wave].time:
		wave += 1
		wave_started.emit(wave)


func _current_wave(waves: Array[WaveParams]) -> WaveParams:
	return waves[wave - 1] if wave > 0 else null


func _spawn(kind: WaveParams.Kind) -> void:
	var enemy := (SCENES[kind] as PackedScene).instantiate() as Enemy
	enemy.position = _random_spot()
	_arena.enemies.add_child(enemy)


func _random_spot() -> Vector2:
	var r := _arena.bounds().grow(-60.0)
	var from_player := Vector2.from_angle(randf() * TAU) * randf_range(500.0, 500.0)
	return (_arena.player.global_position + from_player).clamp(r.position, r.end)
