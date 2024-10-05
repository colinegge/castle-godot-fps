extends Node3D
class_name Room

var boundary : Area3D

var doors : Array[Door]
var connected_doors : Array[Door]
	
func find_doors() -> void:
	boundary = $Boundary as Area3D
	for child in get_children():
		if(child is Door):
			doors.append(child as Door)

func select_random_unconnected_door() -> Door:
	return doors.pick_random() as Door

func connect_door(door:Door) -> void:
	door.closed_door.visible = false
	doors.erase(door)
	#connected_doors.append(door)
	#door.connected_door = incoming_door
	
