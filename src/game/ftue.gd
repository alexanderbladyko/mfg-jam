class_name Ftue
extends Node

enum Step { BUSY, TO_ZONE, WAIT_SHOT, WAIT_PARRY, WAIT_ABILITY, LEAVING }

@export var zone: Node2D
@export var hint_label: Label

@export var zone_offset: Vector2 = Vector2(600.0, 0.0)
@export var zone_radius: float = 140.0
@export var enemy_scene: PackedScene = preload("res://src/game/enemy_drifter.tscn")
@export var ability: PlayerAbility = preload("res://src/resources/abilities/eleven_shot.tres")
@export var enemy_offset: Vector2 = Vector2(520.0, 0.0)
@export var finish_delay: float = 2.0
@export var next_scene: String = "res://src/shop.tscn"

@export_group("Dialogues")
@export var intro_dialogue: String = "Tutorial1"
@export var parry_dialogue: String = "Tutorial2"
@export var parried_dialogue: String = "Tutorial3"
@export var outro_dialogue: String = "Tutorial4"

var step: Step = Step.BUSY

var _arena: Arena = null
var _enemy: Enemy = null
var _finish_timer: float = 0.0
var _dialogue_was_active: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_arena = Arena.current
	_start.call_deferred()


func _start() -> void:
	_arena.spawner.stop()
	_arena.stop_timer()
	_arena.player.beat_sphere.hide()
	if zone == null:
		push_error("Ftue: zone is not assigned")
		set_process(false)
		return
	zone.global_position = _arena.player.global_position + zone_offset
	_hint("")

	await _say(intro_dialogue)

	step = Step.TO_ZONE
	_hint("GO TO THE ZONE")


func _process(delta: float) -> void:
	if Dialogue.is_active:
		_dialogue_was_active = true
		return
	if _dialogue_was_active:
		_dialogue_was_active = false
		return

	match step:
		Step.TO_ZONE:
			if _arena.player.global_position.distance_to(zone.global_position) <= zone_radius:
				_enter_zone()
		Step.WAIT_PARRY:
			if Input.is_action_just_pressed("parry"):
				_parry()
		Step.WAIT_ABILITY:
			if Input.is_action_just_pressed("ultimate"):
				_finish()
		Step.LEAVING:
			_finish_timer -= delta
			if _finish_timer <= 0.0:
				set_process(false)
				get_tree().change_scene_to_file(next_scene)


func _enter_zone() -> void:
	step = Step.BUSY
	zone.hide()
	_hint("")

	await _say(parry_dialogue)

	step = Step.WAIT_SHOT
	_arena.player.set_movement_enabled(false)
	_arena.player.parry_zone.area_entered.connect(_on_parry_zone_area_entered)
	_spawn_enemy()


func _on_parry_zone_area_entered(area: Area2D) -> void:
	if step != Step.WAIT_SHOT or not area is Projectile:
		return
	step = Step.WAIT_PARRY
	_hint("LMB TO PARRY")
	_set_frozen(true)


func _parry() -> void:
	step = Step.BUSY
	_arena.player.parry_now()
	_set_frozen(false)
	_kill_enemy()
	_give_ability()
	_hint("")

	await _say(parried_dialogue)

	step = Step.WAIT_ABILITY
	_hint("RMB TO USE ABILITY")


func _finish() -> void:
	step = Step.BUSY
	_hint("")

	await _say(outro_dialogue)

	step = Step.LEAVING
	_finish_timer = finish_delay


func _spawn_enemy() -> void:
	_enemy = enemy_scene.instantiate() as Enemy
	_enemy.global_position = _arena.player.global_position + enemy_offset
	_arena.enemies.add_child(_enemy)


func _kill_enemy() -> void:
	if is_instance_valid(_enemy):
		_enemy.take_damage(_enemy.hp)
	_enemy = null


func _give_ability() -> void:
	_arena.player.add_ability(ability)
	_arena.player.set_ability_ready(true)


func _say(id: String) -> void:
	if id.is_empty():
		return
	await Dialogue.start_dialogue(id)


func _set_frozen(value: bool) -> void:
	get_tree().paused = value


func _exit_tree() -> void:
	var tree := get_tree()
	if tree:
		tree.paused = false


func _hint(text: String) -> void:
	if hint_label:
		hint_label.text = text
