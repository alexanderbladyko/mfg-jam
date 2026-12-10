extends CanvasLayer

@onready var score_label: Label = $Root/ScoreLabel
@onready var hp_label: Label = $Root/HpLabel
@onready var time_label: Label = $Root/TimeLabel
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
	arena.time_changed.connect(_on_time_changed)
	arena.player.ability_ready_changed.connect(_on_ability_changed)
	arena.game_over.connect(_on_game_over)
	_on_score_changed(arena.score)
	_on_hp_changed(arena.player.hp, arena.player.max_hp)
	_on_time_changed(arena.time_left)
	_on_ability_changed(arena.player.ability_ready)


func _unhandled_input(event: InputEvent) -> void:
	if game_over_panel.visible and event.is_action_pressed("ui_accept"):
		_arena.exit_to_shop()


func _on_score_changed(score: int) -> void:
	score_label.text = "SCORE %d" % score


func _on_hp_changed(hp: int, max_hp: int) -> void:
	_hp = hp
	_max_hp = max_hp
	_refresh_hp()


func _on_time_changed(time_left: float) -> void:
	time_label.text = "%d:%02d" % [int(time_left) / 60, int(time_left) % 60]


func _on_ability_changed(is_ready: bool) -> void:
	_ability_ready = is_ready
	_refresh_hp()


func _refresh_hp() -> void:
	hp_label.text = "HP %d / %d" % [_hp, _max_hp]
	if _ability_ready:
		hp_label.text += "   ELEVEN READY (RMB)"


func _on_game_over(final_score: int, timeout: bool) -> void:
	game_over_panel.visible = true
	var title := "CONGRATS" if timeout else "GAME OVER"
	game_over_label.text = "%s\n\nSCORE %d" % [title, final_score]
