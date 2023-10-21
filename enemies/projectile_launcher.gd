extends Node3D
class_name ProjectileLauncher

@export var projectile_scene : PackedScene

func launch_projectile_at_target():
	var projectile = projectile_scene.instantiate() as RigidbodyProjectile
	projectile.global_position = global_position
	get_tree().current_scene.add_child(projectile)

	var t_pos = get_tree().get_first_node_in_group("player").global_position
	var pos = global_position

	projectile.set_linear_velocity(calculate_launch_velocity(t_pos,pos))


func calculate_launch_velocity(_target, _start) -> Vector3:
	var displacement = Vector3(_target.x, _target.y, _target.z) - _start
	
	var deltaY = displacement.y
	var deltaXZ = displacement.length()
	
	var gravity = 9.8
	
	var throw_force = sqrt(gravity * (deltaY + sqrt(pow(deltaY, 2) + pow(deltaXZ,2))))
	var angle = PI / 2 - (0.5 * (PI / 2 - (deltaY / deltaXZ)))
	
	var initial_velocity = cos(angle) * throw_force * displacement.normalized() + sin(angle) * throw_force * Vector3.UP

	return initial_velocity
