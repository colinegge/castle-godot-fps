extends Node
class_name EnemyVisualEffects

@export var body : MeshInstance3D
@export var visual_root : Node3D
@export var dead_particles : PackedScene
@export var spawn_particles : PackedScene
@export var spawn_time := 0.5

@export var hit_color := Color(2, 0.2, 0.2, 1)
@export var hit_duration := 0.15

var hit_material : Material
var emission_property : StringName
var hit_tween : Tween
var base_emission : Color

func on_hit():
	if hit_material == null:
		_create_hit_material()
	if hit_tween:
		hit_tween.kill()
	hit_tween = create_tween()
	hit_tween.tween_property(hit_material, NodePath(emission_property), base_emission, hit_duration).from(hit_color)

func _create_hit_material() -> void:
	var source := body.get_active_material(0)
	hit_material = source.duplicate()
	emission_property = &"shader_parameter/emission_color" if hit_material is ShaderMaterial else &"emission"
	base_emission = hit_material.get(emission_property)
	for mesh in visual_root.find_children("*", "MeshInstance3D", true, false):
		if (mesh as MeshInstance3D).get_active_material(0) == source:
			mesh.material_override = hit_material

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
