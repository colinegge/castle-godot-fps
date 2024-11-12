extends Node3D
class_name Spawner

@export var enemies : Array[PackedScene]
@export var spawn_effect : PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func spawn() -> void:
	var new_enemy = enemies.pick_random().instantiate()
	get_parent().add_child(new_enemy)
	new_enemy.global_position = global_position
	new_enemy.scale = Vector3(0,0,0)
	var tween = get_tree().create_tween()
	tween.tween_property(new_enemy, "scale", Vector3(1,1,1), 0.5)
	
	var effect = spawn_effect.instantiate()
	get_tree().current_scene.add_child(effect)
	effect.global_position = global_position
