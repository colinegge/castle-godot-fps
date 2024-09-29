extends Node
class_name DungeonGenerator

@export_group("References")
@export var start_room : PackedScene
@export var room_scenes : Array[PackedScene]

@export_group("Settings")
@export var main_room_count := 10
@export var tile_size := 8

var rooms: Array[Room]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	generate()

func generate() -> void:
	add_room(start_room, Vector3.ZERO)
	add_main_rooms()

func add_main_rooms() -> void:
	for i in main_room_count:
		var current_room := rooms[i]
		var out_door := current_room.select_random_unconnected_door()
		var direction := out_door.position.normalized()
		var position := current_room.global_position + direction * tile_size
		current_room.connect_door(out_door)
		
		var new_room := add_room(room_scenes.pick_random(), position)
		var in_door = new_room.get_door_at_position(out_door.global_position)
		new_room.connect_door(in_door)

func add_room(room_scene:PackedScene, position:Vector3) -> Room:
	var new_room := room_scene.instantiate() as Room
	new_room.find_doors()
	new_room.global_position = position
	rooms.append(new_room)
	add_child(new_room)
	return new_room
