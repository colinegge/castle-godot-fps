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
	

func select_random_unconnected_door() -> Door:
	if doors.is_empty():
		return null
	return doors.pick_random()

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
