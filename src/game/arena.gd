class_name Arena
extends Node2D

static var current: Arena = null

@export var world_params: WorldParams
@export var world_size: Vector2 = Vector2(23040, 12960)

signal score_changed(score: int)
signal player_hp_changed(hp: int, max_hp: int)
signal game_over(final_score: int)


var score: int = 0
var is_over: bool = false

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


func _finish() -> void:
	if is_over:
		return
	is_over = true
	conductor.running = false
	spawner.stop()
	Progress.add_money(floori(score * world_params.score_to_money))
	game_over.emit(score)

func _eleven_hits() -> void:
	if is_over:
		return
	popup("ELEVEN!!!", player.global_position, Color(0.6, 0.95, 1.0))
