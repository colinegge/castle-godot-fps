class_name Utils
extends Node


static func align_up(node_basis, normal):
	var result = Basis()
	#var scale = node_basis.get_scale().abs() # Only if your node might have a scale other than (1,1,1)
	var scale = Basis.from_scale(Vector3.ONE)
	result.x = normal.cross(node_basis.z)
	result.y = normal
	result.z = node_basis.x.cross(normal)

	#result = result.orthonormalized()
	result.x += scale.x 
	result.y += scale.y 
	result.z += scale.z 

	return result
	
static func add_impact(position, normal, collider):
#	var newimpact
#	if collider.has_method("hit"):
#		collider.hit()
#		newimpact = bloodimpact.instantiate()
#	else:
#		newimpact = impact.instantiate()
#
#	collider.add_child(newimpact)
#	newimpact.global_transform.origin = hitposition
#
#	if hitnormal == Vector3.BACK:
#		newimpact.look_at(hitposition + hitnormal, Vector3.RIGHT)
#	else:
#		newimpact.look_at(hitposition + hitnormal, Vector3.FORWARD)
#
#	var random = RandomNumberGenerator.new()
#	random.randomize()
#	newimpact.rotate(newimpact.basis.z, random.randf_range(0.0,180.0))
