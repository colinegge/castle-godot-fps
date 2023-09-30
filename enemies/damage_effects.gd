extends Node
class_name EnemyVisualEffects

@export var body : MeshInstance3D
@export var blood_impact : PackedScene
@export var dead_particles : PackedScene

func on_hit():
	var material = body.get_active_material(0).duplicate()
	body.set_material_override(material)
	var tween = create_tween()
	tween.tween_property(material,"emission", Color(0,0,0,1),0.3).from(Color(2,2,2,1))

func on_dead():
	var new_particles = dead_particles.instantiate()
	new_particles.global_position = owner.position + Vector3(0,1.5,0)
	add_child(new_particles)
