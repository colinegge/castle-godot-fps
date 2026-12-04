extends Node3D
class_name Spawner

func spawn(enemy_scene: PackedScene, offset := Vector3.ZERO, play_sound := true) -> Enemy:
	var new_enemy : Enemy = enemy_scene.instantiate()
	get_parent().add_child(new_enemy)
	new_enemy.global_position = global_position + offset
	new_enemy.face_player()
	new_enemy.vfx.on_spawn()
	if play_sound:
		new_enemy.sfx.on_spawn()
	return new_enemy
