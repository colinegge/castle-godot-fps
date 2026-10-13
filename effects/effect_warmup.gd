extends Node3D
## spawns every particle in view to avoid shader compile stutter

const EFFECTS : Array[PackedScene] = [
	preload("res://effects/muzzle_flash.tscn"),
	preload("res://effects/BloodImpact.tscn"),
	preload("res://effects/BulletImpact.tscn"),
	preload("res://effects/Particles_Blood.tscn"),
	preload("res://effects/Particles_Poof.tscn"),
	preload("res://effects/Particles_EnemyDed.tscn"),
	preload("res://effects/explosion_effect.tscn"),
	preload("res://effects/spawn_effect.tscn"),
]

func _ready() -> void:
	var camera : Camera3D = null
	for i in 120:
		camera = get_viewport().get_camera_3d()
		if camera:
			break
		await get_tree().process_frame

	var where := Vector3(0, -500, 0)
	if camera:
		where = camera.global_position - camera.global_basis.z * 2.0

	for effect in EFFECTS:
		var instance := effect.instantiate()
		add_child(instance)
		if instance is Node3D:
			instance.global_position = where
			instance.scale = Vector3.ONE * 0.001

	for i in 3:
		await get_tree().process_frame
	queue_free()
