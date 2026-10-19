extends Node
class_name EnemyVisualEffects

@export var body : MeshInstance3D
@export var visual_root : Node3D
@export var dead_particles : PackedScene
@export var spawn_particles : PackedScene
@export var spawn_time := 0.5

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

func on_spawn() -> Tween:
	var target_scale := visual_root.scale
	visual_root.scale = Vector3.ZERO
	var tween := create_tween()
	tween.tween_property(visual_root, "scale", target_scale, spawn_time)
	if spawn_particles:
		var effect = spawn_particles.instantiate()
		get_tree().current_scene.add_child(effect)
		effect.global_position = owner.global_position
	return tween

func on_dead():
	var new_particles = dead_particles.instantiate()
	add_child(new_particles)
	new_particles.global_position = owner.global_position + Vector3(0,1.5,0)
