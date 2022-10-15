class_name WeaponEffectsHandler
extends Node

@export var impact : PackedScene #= preload("res://effects/BulletImpact.tscn")
@export var bloodimpact : PackedScene #= preload("res://effects/BloodImpact.tscn")

func _on_weapon_hit(isenemy, hitposition, hitnormal, collider):
	
	var impact_select
	
	if(isenemy):
		impact_select = bloodimpact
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
