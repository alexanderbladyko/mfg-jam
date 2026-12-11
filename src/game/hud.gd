extends CanvasLayer

const PARRY_ICONS: Array[Texture2D] = [
	preload("res://assets/sprites/parry_1.webp"),
	preload("res://assets/sprites/parry_2.webp"),
	preload("res://assets/sprites/parry_3.webp"),
	preload("res://assets/sprites/parry_4.webp"),
	preload("res://assets/sprites/parry_5.webp"),
	preload("res://assets/sprites/parry_6.webp"),
	preload("res://assets/sprites/parry_7.webp"),
	preload("res://assets/sprites/parry_8.webp"),
	preload("res://assets/sprites/parry_9.webp"),
	preload("res://assets/sprites/parry_10.webp"),
	preload("res://assets/sprites/parry_11.webp"),
]

@onready var score_label: Label = $Root/ScoreLabel
@onready var hp_bar: TextureProgressBar = $Root/HpBar
@onready var hp_label: Label = $Root/HpLabel
@onready var time_label: Label = $Root/TimeLabel
@onready var parry_icon: TextureRect = $Root/ParryIcon
@onready var ultimate_icon: TextureRect = $Root/UltimateIcon
@onready var game_over_panel: Control = $Root/GameOver
@onready var game_over_label: Label = $Root/GameOver/Label

var _arena: Arena = null
var _hp: int = 0
var _max_hp: int = 0
var _ability_ready: bool = false
var _parry_count: int = 0


func _ready() -> void:
	game_over_panel.visible = false
	parry_icon.hide()
	ultimate_icon.hide()


func bind(arena: Arena) -> void:
	_arena = arena
	arena.score_changed.connect(_on_score_changed)
	arena.player_hp_changed.connect(_on_hp_changed)
	arena.time_changed.connect(_on_time_changed)
	arena.player.ability_ready_changed.connect(_on_ability_changed)
	arena.player.parry_count_changed.connect(_on_parry_count_changed)
	arena.game_over.connect(_on_game_over)
	_on_score_changed(arena.score)
	_on_hp_changed(arena.player.hp, arena.player.max_hp)
	_on_time_changed(arena.time_left)
	_on_parry_count_changed(arena.player.parry_count)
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
	_refresh_parry_icon()


func _on_parry_count_changed(count: int) -> void:
	_parry_count = count
	_refresh_parry_icon()


func _refresh_hp() -> void:
	hp_bar.max_value = maxi(_max_hp, 1)
	hp_bar.value = _hp
	hp_label.text = "HP %d / %d" % [_hp, _max_hp]


func _refresh_parry_icon() -> void:
	ultimate_icon.visible = _ability_ready
	if _ability_ready or _parry_count < 1 or _parry_count > PARRY_ICONS.size():
		parry_icon.hide()
		return
	parry_icon.texture = PARRY_ICONS[_parry_count - 1]
	parry_icon.show()


func _on_game_over(final_score: int, timeout: bool) -> void:
	game_over_panel.visible = true
	var title := "CONGRATS" if timeout else "GAME OVER"
	game_over_label.text = "%s\n\nSCORE %d" % [title, final_score]
