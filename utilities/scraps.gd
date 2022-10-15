extends Node3D


# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func _raycast():
	var space_state = get_world_3d().get_direct_space_state()
	var params = PhysicsRayQueryParameters3D.new()
	#params.from = camera.get_global_transform().origin
	#params.to = camera.get_global_transform().origin + camera.get_global_transform().basis.z * -100
	params.exclude = [$CollisionShape]
	var result = space_state.intersect_ray(params)

	if result:
		var collider = result.collider
		print(result.normal)
