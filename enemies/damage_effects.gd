extends Node
class_name EnemyVisualEffects

@export var body : MeshInstance3D
@export var dead_particles : PackedScene

var hit_material : Material
var hit_tween : Tween

func on_hit():
	if hit_material == null:
		hit_material = body.get_active_material(0).duplicate()
		body.set_material_override(hit_material)
	if hit_tween:
		hit_tween.kill()
	hit_tween = create_tween().set_parallel()
	hit_tween.tween_property(hit_material, "emission", Color(0,0,0,1), 0.1).from(Color(2,0,0,1))
	hit_tween.tween_property(hit_material, "emission_energy_multiplier", 0.1, 0.1).from(1.5)

func on_dead():
	var new_particles = dead_particles.instantiate()
	add_child(new_particles)
	new_particles.global_position = owner.global_position + Vector3(0,1.5,0)
