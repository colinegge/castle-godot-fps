extends Node3D
class_name DungeonGenerator

signal generation_complete

@export_group("References")
@export var start_room_scene : PackedScene
@export var room_scenes : Array[PackedScene]
@export var treasure_rooms : Array[PackedScene]

@export_group("Settings")
@export var main_room_count := 10
@export var attempts_limit := 10

var start_room : Room
var rooms: Array[Room]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	generate()

func generate() -> void:
	start_room = add_room(start_room_scene)
	rooms.append(start_room)
	start_room.global_position = Vector3.ZERO
	await(add_main_rooms())
	print("Generation complete!")
	generation_complete.emit()

func add_main_rooms() -> void:
	var i := 0
	var attempts := 0
	while i < main_room_count && attempts < attempts_limit:
		
		var current_room := rooms[i]
		var new_room := add_room(room_scenes[randi_range(0, room_scenes.size()-1)])
		
		var out_door := current_room.select_random_unconnected_door()
		var in_door := new_room.select_random_unconnected_door()
		
		var out_quat := Quaternion(out_door.global_basis)
		var in_quat := Quaternion(in_door.global_basis)
		var rotation_difference := in_quat.inverse() * out_quat
		var rotation_180 := Quaternion(Vector3(0, 1, 0), PI)  # 180 degree rotation quaternion
		var final_rotation := rotation_difference * rotation_180
		var rotation_basis := Basis(final_rotation)
		new_room.global_transform.basis *= rotation_basis
		
		var align_position := out_door.global_position
		var relative_position := new_room.global_position - in_door.global_position
		new_room.global_position = align_position + relative_position
		
		await(get_tree().physics_frame)
		
		if new_room.boundary.get_overlapping_areas().size() > 0:
			print("Overlapping rooms!" + str(attempts))
			new_room.queue_free()
			attempts += 1
			continue
			
		attempts = 0
		i += 1
		rooms.append(new_room)
		current_room.connect_door(out_door, false)
		new_room.connect_door(in_door, true)
		

func add_room(room_scene:PackedScene) -> Room:
	var new_room := room_scene.instantiate() as Room
	new_room.initialize()
	add_child(new_room)
	return new_room
