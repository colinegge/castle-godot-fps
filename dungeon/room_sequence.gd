extends Resource
class_name RoomSequence

@export var room_count := 10
@export var rooms : Array[RoomOverride]

func get_override(room_number: int) -> RoomOverride:
	if room_number >= 1 and room_number - 1 < rooms.size():
		return rooms[room_number - 1]
	return null
