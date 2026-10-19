extends Node3D
class_name Spawner

@export var enemies : Array[PackedScene]

func spawn() -> Enemy:
	var new_enemy : Enemy = enemies.pick_random().instantiate()
	get_parent().add_child(new_enemy)
	new_enemy.global_position = global_position
	new_enemy.vfx.on_spawn()
	return new_enemy
