extends CanvasLayer

@onready var score_label: Label = $Root/ScoreLabel
@onready var hp_label: Label = $Root/HpLabel
@onready var beat_dot: ColorRect = $Root/BeatIndicator/Dot
@onready var game_over_panel: Control = $Root/GameOver
@onready var game_over_label: Label = $Root/GameOver/Label

var _arena: Arena = null


func _ready() -> void:
	game_over_panel.visible = false


func bind(arena: Arena) -> void:
	_arena = arena
	arena.score_changed.connect(_on_score_changed)
	arena.player_hp_changed.connect(_on_hp_changed)
	arena.game_over.connect(_on_game_over)
	_on_score_changed(arena.score)
	_on_hp_changed(arena.player.hp, arena.player.max_hp)


func _process(_delta: float) -> void:
	if _arena == null:
		return
	var c := _arena.conductor
	beat_dot.scale = Vector2.ONE * (0.75 + 1.1 * pow(1.0 - c.time_since_beat / c.duration(), 4.0))
	if c.in_window() and not _arena.player.is_locked_out():
		beat_dot.modulate = Color(0.5, 1.0, 1.0)
	else:
		beat_dot.modulate = Color(1, 1, 1, 0.35)


func _unhandled_input(event: InputEvent) -> void:
	if game_over_panel.visible and event.is_action_pressed("ui_accept"):
		_arena.restart()


func _on_score_changed(score: int) -> void:
	score_label.text = "SCORE %d" % score


func _on_hp_changed(hp: int, max_hp: int) -> void:
	hp_label.text = "HP %d / %d" % [hp, max_hp]


func _on_game_over(final_score: int) -> void:
	game_over_panel.visible = true
	game_over_label.text = "GAME OVER\n\nSCORE %d" % final_score
