class_name Hitscan
extends Node3D

@export var muzzle_flash : PackedScene
@export var flash_scale := 1.0
@export var impact : PackedScene
@export var blood_impact : PackedScene
@export_flags_3d_physics var physics_layer
@export var max_blood_per_target := 4

@onready var cast_origin = self
@onready var muzzle = $Muzzle

var damage : float

signal fired()
signal hit(isenemy,hitposition,hitnormal,collider)
	
func set_cast_origin(_origin: Node3D):
	cast_origin = _origin as Node3D
	
func set_damage(_damage):
	damage = _damage
	
func fire(_casts: int, _spread: float):
	
	fired.emit()
	spawn_muzzle_flash()
	
	var t : Transform3D = cast_origin.get_global_transform().orthonormalized()
	var space_state = get_world_3d().direct_space_state
	var blood_counts := {}
	
	for i in _casts:
		var angle := deg_to_rad(_spread) * sqrt(randf())
		var around := randf() * TAU
		var side := t.basis.x * cos(around) + t.basis.y * sin(around)
		var direction := -t.basis.z * cos(angle) + side * sin(angle)
		
		var params := PhysicsRayQueryParameters3D.new()
		
		params.collide_with_areas = true
		params.collision_mask = physics_layer
		params.hit_from_inside = false
		params.hit_back_faces = false
		
		params.from = t.origin
		params.to = t.origin + direction * 1000

		var result := space_state.intersect_ray(params)

		if result:	
			if result.collider is Hitbox:
				result.collider.hit(DamageInfo.new(damage, self, result.position, params.to - params.from, DamageInfo.Type.BULLET))
				hit.emit(true, result.position, result.normal, result.collider)
				var blood_count : int = blood_counts.get(result.collider, 0)
				if blood_count < max_blood_per_target:
					blood_counts[result.collider] = blood_count + 1
					spawn_impact_effect(true, result.position, result.normal, result.collider)
			else:
				hit.emit(false, result.position, result.normal, result.collider)
				spawn_impact_effect(false, result.position, result.normal, result.collider)
			
			if result.collider is RigidBody3D:
				var rb = result.collider as RigidBody3D
				rb.apply_impulse((params.to - params.from).normalized() * 10, result.position - rb.global_position)

func spawn_muzzle_flash():
	var new_flash = muzzle_flash.instantiate()
	muzzle.add_child(new_flash)
	if new_flash.has_method("set_flash_scale"):
		new_flash.set_flash_scale(flash_scale)

func spawn_impact_effect(isenemy,hitposition, hitnormal, collider):
	var impact_select
	
	if(isenemy):
		impact_select = blood_impact
	else:
		impact_select = impact
	
	var newimpact = impact_select.instantiate()
	collider.get_parent().add_child(newimpact)
	newimpact.global_transform.origin = hitposition

	if hitnormal == Vector3.BACK:
		newimpact.look_at(hitposition + hitnormal, Vector3.RIGHT)
	else:
		newimpact.look_at(hitposition + hitnormal, Vector3.FORWARD)
	
	newimpact.rotate(newimpact.basis.z, randf_range(0.0, TAU))
