extends Node3D
class_name Room

var doors : Array[Door]
var connected_doors : Array[Door]

func find_doors() -> void:
	for child in get_children():
		if(child is Door):
			child.room = self
			doors.append(child as Door)

func select_random_unconnected_door() -> Door:
	return doors.pick_random() as Door

func get_door_at_position(position:Vector3) -> Door:
	for door in doors:
		if(round(door.global_position) == round(position)):
			return door
			
	return null

func connect_door(door:Door) -> void:
	doors.erase(door)
	#connected_doors.append(door)
