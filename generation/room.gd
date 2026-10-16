extends Node3D
class_name Room

var boundary : Area3D
var doors : Array[Door]
var connected_doors : Array[Door]
var spawners : Array[Spawner]

var hasSpawned := false

func initialize() -> void:
	boundary = $Boundary as Area3D
	boundary.body_entered.connect(on_boundary_entered)
	for child in get_children():
		if(child is Door):
			doors.append(child as Door)
		if(child is Spawner):
			spawners.append(child as Spawner)
	

# Boundary box in world space
func get_bounds() -> AABB:
	for child in boundary.get_children():
		if child is CollisionShape3D and child.shape is BoxShape3D:
			var size : Vector3 = child.shape.size
			return child.global_transform * AABB(-size / 2.0, size)
	return AABB()

func select_random_unconnected_door(rng: RandomNumberGenerator) -> Door:
	if doors.is_empty():
		return null
	return doors[rng.randi_range(0, doors.size() - 1)]

func disable_navigation() -> void:
	for child in get_children():
		if child is NavigationRegion3D:
			child.enabled = false

func connect_door(door:Door, exit:bool) -> void:
	door.closed_door.queue_free()
	door.light.visible = true
	if(exit):
		door.door_frame.queue_free()
	doors.erase(door)
	#connected_doors.append(door)
	#door.connected_door = incoming_door

func on_boundary_entered(body:PhysicsBody3D):
	if(hasSpawned):
		return
	if body is PlayerCharacter:
		for spawner in spawners:
			spawner.spawn()
		hasSpawned = true
