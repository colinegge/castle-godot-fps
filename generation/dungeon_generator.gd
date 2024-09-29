extends Node
class_name DungeonGenerator

@export_group("References")
@export var start_room_scene : PackedScene
@export var room_scenes : Array[PackedScene]

@export_group("Settings")
@export var main_room_count := 10
@export var tile_size := 8

var start_room : Room
var rooms: Array[Room]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	generate()

func generate() -> void:
	start_room = add_room(start_room_scene)
	start_room.global_position = Vector3.ZERO
	start_room.global_rotation_degrees.y = -180
	add_main_rooms()

func add_main_rooms() -> void:
	for i in main_room_count:
		var current_room := rooms[i]
		var out_door := current_room.select_random_unconnected_door()
		
		var new_room := add_room(room_scenes.pick_random())
		var in_door := new_room.select_random_unconnected_door()
		
		var out_quat = Quaternion(out_door.global_basis)
		var in_quat = Quaternion(in_door.global_basis)
		
		var rotation_difference = in_quat.inverse() * out_quat
		var rotation_180 = Quaternion(Vector3(0, 1, 0), PI)  # 180 degree rotation quaternion
		var final_rotation = rotation_difference * rotation_180
		var rotation_basis = Basis(final_rotation)
		new_room.global_transform.basis *= rotation_basis
		
		var align_position = out_door.global_position
		var relative_position = new_room.global_position - in_door.global_position
		new_room.global_position = align_position + relative_position
		
		current_room.connect_door(out_door)
		new_room.connect_door(in_door)

func add_room(room_scene:PackedScene) -> Room:
	var new_room := room_scene.instantiate() as Room
	new_room.find_doors()
	rooms.append(new_room)
	add_child(new_room)
	return new_room
