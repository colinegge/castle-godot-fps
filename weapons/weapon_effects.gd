class_name WeaponEffects
extends Node3D

@export var muzzle_flash : PackedScene
@export var impact : PackedScene #= preload("res://effects/BulletImpact.tscn")
@export var blood_impact : PackedScene #= preload("res://effects/BloodImpact.tscn")

@onready var muzzle = $Muzzle

func on_fired():
	var new_flash = muzzle_flash.instantiate()
	add_child(new_flash)
	new_flash.global_transform.origin = muzzle.global_transform.origin

func on_hit(isenemy, hitposition, hitnormal, collider):
	var impact_select
	
	if(isenemy):
		impact_select = blood_impact
	else:
		impact_select = impact
	
	var newimpact = impact_select.instantiate()
	collider.add_child(newimpact)
	newimpact.global_transform.origin = hitposition

	if hitnormal == Vector3.BACK:
		newimpact.look_at(hitposition + hitnormal, Vector3.RIGHT)
	else:
		newimpact.look_at(hitposition + hitnormal, Vector3.FORWARD)
	
	var random = RandomNumberGenerator.new()
	random.randomize()
	newimpact.rotate(newimpact.basis.z, random.randf_range(0.0,180.0))
