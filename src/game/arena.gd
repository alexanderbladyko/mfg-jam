class_name Arena
extends Node2D

static var current: Arena = null

@export var world_params: WorldParams

signal score_changed(score: int)
signal player_hp_changed(hp: int, max_hp: int)
signal game_over(final_score: int)


var score: int = 0
var is_over: bool = false

@onready var conductor: Conductor = $Conductor
@onready var player: Player = $Player
@onready var spawner: EnemySpawner = $EnemySpawner
@onready var projectiles: Node2D = $Projectiles
@onready var enemies: Node2D = $Enemies
@onready var background: ColorRect = $Background
@onready var hud: CanvasLayer = $HUD


func _enter_tree() -> void:
	current = self


func _exit_tree() -> void:
	if current == self:
		current = null


func _ready() -> void:
	if world_params:
		conductor.bpm = world_params.bpm
	player.hp_changed.connect(func(hp, max_hp): player_hp_changed.emit(hp, max_hp))
	player.died.connect(_finish)
	spawner.bind(self)
	hud.bind(self)
	get_viewport().size_changed.connect(_fit_to_window)
	_fit_to_window()
	player.position = bounds().get_center()
	score_changed.emit(score)
	player_hp_changed.emit(player.hp, player.max_hp)


func bounds() -> Rect2:
	return Rect2(Vector2.ZERO, get_viewport_rect().size)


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


func _finish() -> void:
	if is_over:
		return
	is_over = true
	conductor.running = false
	spawner.stop()
	Progress.end_run(score)
	game_over.emit(score)


func _fit_to_window() -> void:
	background.size = bounds().size
	var r := bounds().grow(-28.0)
	player.position = player.position.clamp(r.position, r.end)
