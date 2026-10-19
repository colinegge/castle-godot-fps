extends Node3D
class_name Spawner

@export var enemies : Array[PackedScene]
@export var spawn_effect : PackedScene

func spawn() -> Enemy:
	var new_enemy : Enemy = enemies.pick_random().instantiate()
	get_parent().add_child(new_enemy)
	new_enemy.global_position = global_position
	var tween = new_enemy.create_tween().set_parallel()
	for child in new_enemy.get_children():
		if child is VisualInstance3D or (child is Node3D and child.find_children("*", "VisualInstance3D", true, false).size() > 0):
			if child is CollisionObject3D:
				continue
			var target_scale : Vector3 = child.scale
			child.scale = Vector3.ZERO
			tween.tween_property(child, "scale", target_scale, 0.5)

	var effect = spawn_effect.instantiate()
	get_tree().current_scene.add_child(effect)
	effect.global_position = global_position
	return new_enemy
