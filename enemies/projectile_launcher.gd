extends Node3D
class_name ProjectileLauncher

@export var projectile_scene : PackedScene
@export var enemy : Enemy

func launch_projectile_at_target():
	var projectile = projectile_scene.instantiate() as Projectile
	projectile.attacker = enemy
	get_tree().current_scene.add_child(projectile)
	
	projectile.start(global_position, enemy.aggro_target.global_position)

#for rigidbodies eventually
func calculate_launch_velocity(_target, _start) -> Vector3:
	var displacement = Vector3(_target.x, _target.y, _target.z) - _start
	
	var deltaY = displacement.y
	var deltaXZ = displacement.length()
	
	var gravity = 9.8
	
	var throw_force = sqrt(gravity * (deltaY + sqrt(pow(deltaY, 2) + pow(deltaXZ,2))))
	var angle = PI / 2 - (0.5 * (PI / 2 - (deltaY / deltaXZ)))
	
	var initial_velocity = cos(angle) * throw_force * displacement.normalized() + sin(angle) * throw_force * Vector3.UP

	return initial_velocity
