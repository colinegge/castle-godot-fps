extends Area3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	for area in get_overlapping_areas():
		print(area)
	
	check_for_collisions()
	
func check_for_collisions():
	var space_state := get_world_3d().direct_space_state
	var shape_query := PhysicsShapeQueryParameters3D.new()

	shape_query.shape_rid = get_rid()
	shape_query.transform = global_transform
	shape_query.collide_with_areas = true
	shape_query.collide_with_bodies = true

	var intersected_areas = space_state.intersect_shape(shape_query)
	if intersected_areas.size() > 0:
		print("intersected areas:")
		for area in intersected_areas:
			print(area)
	else:
		print("No intersections detected.")
