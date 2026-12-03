@icon("res://icons/icon_state.svg")
class_name EnemyState 
extends Node

signal transition(state_name)

var enemy : Enemy
var lock_time := 0.0

func play_locked(animation: StringName) -> void:
	var player := enemy.animation_player
	player.play(animation)
	lock_time = player.current_animation_length / maxf(absf(player.get_playing_speed()), 0.001)

func can_exit() -> bool:
	return lock_time <= 0.0

func tick(_delta: float) -> void:
	pass

func enter() -> void:
	pass

func exit() -> void:
	pass
