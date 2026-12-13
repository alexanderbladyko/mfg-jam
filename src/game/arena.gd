class_name Arena
extends Node2D

static var current: Arena = null

@export var world_params: WorldParams
@export var world_index: int = 0
@export var world_size: Vector2 = Vector2(23040, 12960)
@export var shop_scene: String = "res://src/shop.tscn"
@export var menu_scene: String = "res://src/menu.tscn"
@export var exit_delay: float = 2.5

signal score_changed(score: int)
signal player_hp_changed(hp: int, max_hp: int)
signal time_changed(time_left: float)
signal game_over(final_score: int, timeout: bool)


var score: int = 0
var is_over: bool = false
var won: bool = false
var time_left: float = 0.0
var timer_running: bool = true
var _exit_timer: float = 0.0
var _leaving: bool = false

@onready var music: AudioStreamPlayer = $AudioStreamPlayer
@onready var conductor: Conductor = $Conductor
@onready var player: Player = $Player
@onready var spawner: EnemySpawner = $EnemySpawner
@onready var projectiles: Node2D = $Projectiles
@onready var enemies: Node2D = $Enemies
@onready var background: BackgroundParallax = $Background
@onready var camera: FollowCamera = $Camera2D
@onready var hud: CanvasLayer = $HUD


func _enter_tree() -> void:
	current = self


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	if current == self:
		current = null


func _ready() -> void:
	if world_params:
		conductor.bpm = world_params.bpm
		time_left = world_params.battle_time
	player.hp_changed.connect(func(hp, max_hp): player_hp_changed.emit(hp, max_hp))
	player.died.connect(_finish)
	player.eleven_hit.connect(_eleven_hits)
	spawner.bind(self)
	hud.bind(self)
	player.position = bounds().get_center()
	camera.bind(self)
	background.bind(self)
	score_changed.emit(score)
	player_hp_changed.emit(player.hp, player.max_hp)
	time_changed.emit(time_left)


func _process(delta: float) -> void:
	if is_over:
		if _exit_timer > 0.0:
			_exit_timer -= delta
			if _exit_timer <= 0.0:
				exit_to_shop()
		return
	if not timer_running:
		return
	time_left = maxf(time_left - delta, 0.0)
	time_changed.emit(time_left)
	if time_left <= 0.0:
		_finish(true)


func stop_timer() -> void:
	timer_running = false


func exit_to_shop() -> void:
	if _leaving:
		return
	_leaving = true
	_exit_timer = 0.0
	if won:
		await Dialogue.start_dialogue("worldclear%d" % world_index)
	if world_index == 3:
		get_tree().change_scene_to_file(menu_scene)
	else:
		get_tree().change_scene_to_file(shop_scene)


func bounds() -> Rect2:
	return Rect2(Vector2.ZERO, world_size)


func popup(text: String, at: Vector2, color: Color) -> void:
	FloatingText.spawn(self, text, at + Vector2(0, -70), color)


func add_score(amount: int, at: Vector2, color: Color) -> void:
	score += amount
	score_changed.emit(score)
	popup("+%d" % amount, at, color)


func on_projectile_parried(at: Vector2) -> void:
	add_score(world_params.score_per_parry, at, Color(0.6, 0.95, 1.0))


func on_enemy_killed(enemy: Enemy) -> void:
	add_score(world_params.score_per_kill, enemy.global_position, Color(1.0, 0.85, 0.4))


func restart() -> void:
	get_tree().reload_current_scene()


func _finish(timeout: bool = false) -> void:
	if is_over:
		return
	is_over = true
	won = timeout
	conductor.running = false
	spawner.stop()
	Progress.add_money(floori(score * world_params.score_to_money))
	if timeout:
		Progress.complete_world(world_index)
	_exit_timer = exit_delay
	game_over.emit(score, timeout)

func _eleven_hits() -> void:
	if is_over:
		return
	popup("ELEVEN!!!", player.global_position, Color(0.6, 0.95, 1.0))
