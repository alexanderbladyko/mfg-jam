extends CanvasLayer

@onready var score_label: Label = $Root/ScoreLabel
@onready var hp_label: Label = $Root/HpLabel
@onready var beat_dot: ColorRect = $Root/BeatIndicator/Dot
@onready var game_over_panel: Control = $Root/GameOver
@onready var game_over_label: Label = $Root/GameOver/Label

var _arena: Arena = null
var _hp: int = 0
var _max_hp: int = 0
var _ability_ready: bool = false


func _ready() -> void:
	game_over_panel.visible = false


func bind(arena: Arena) -> void:
	_arena = arena
	arena.score_changed.connect(_on_score_changed)
	arena.player_hp_changed.connect(_on_hp_changed)
	arena.player.ability_ready_changed.connect(_on_ability_changed)
	arena.game_over.connect(_on_game_over)
	_on_score_changed(arena.score)
	_on_hp_changed(arena.player.hp, arena.player.max_hp)
	_on_ability_changed(arena.player.ability_ready)


func _process(_delta: float) -> void:
	if _arena == null:
		return
	var c := _arena.conductor
	beat_dot.scale = Vector2.ONE * (0.75 + 1.1 * pow(1.0 - c.time_since_beat / c.duration(), 4.0))
	if _arena.player.in_parry_window():
		beat_dot.modulate = Color(0.5, 1.0, 1.0)
	else:
		beat_dot.modulate = Color(1, 1, 1, 0.35)


func _unhandled_input(event: InputEvent) -> void:
	if game_over_panel.visible and event.is_action_pressed("ui_accept"):
		_arena.restart()


func _on_score_changed(score: int) -> void:
	score_label.text = "SCORE %d" % score


func _on_hp_changed(hp: int, max_hp: int) -> void:
	_hp = hp
	_max_hp = max_hp
	_refresh_hp()


func _on_ability_changed(is_ready: bool) -> void:
	_ability_ready = is_ready
	_refresh_hp()


func _refresh_hp() -> void:
	hp_label.text = "HP %d / %d" % [_hp, _max_hp]
	if _ability_ready:
		hp_label.text += "   ELEVEN READY (RMB)"


func _on_game_over(final_score: int) -> void:
	game_over_panel.visible = true
	game_over_label.text = "GAME OVER\n\nSCORE %d" % final_score
