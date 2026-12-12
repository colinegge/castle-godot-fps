extends Node3D
class_name DungeonGenerator

signal generation_complete

@export_group("References")
@export var start_room_scene : PackedScene
@export var room_scenes : Array[PackedScene]
@export var navigation_region : NavigationRegion3D
@export var enemy_pool : Array[PackedScene]
@export var sequence : RoomSequence

@export_group("Settings")
## 0 = random seed
@export var generation_seed := 0
@export var attempts_limit := 10
@export var backtrack_limit := 30
@export_range(0.0, 1.0) var spawn_chance_min := 0.3
@export_range(0.0, 1.0) var spawn_chance_max := 1.0

var start_room : Room
var rooms: Array[Room]
var rng := RandomNumberGenerator.new()
var used_seed : int

func _ready() -> void:
	if sequence == null:
		sequence = RoomSequence.new()
	generate()

func generate() -> void:
	if Game.requested_seed != 0:
		used_seed = Game.requested_seed
	elif generation_seed != 0:
		used_seed = generation_seed
	else:
		used_seed = randi()
	Game.dungeon_seed = used_seed
	rng.seed = used_seed
	print_verbose("Dungeon seed: %d" % used_seed)

	start_room = add_room(start_room_scene)
	rooms.append(start_room)
	start_room.global_position = Vector3.ZERO
	add_main_rooms()
	assign_encounters()
	print_verbose("Dungeon generation complete: %d rooms" % rooms.size())
	# wait a frame so freed rooms and blockers are gone before baking
	await get_tree().process_frame
	bake_navigation()
	for room in rooms:
		room.apply_initial_doors()
		for light in room.find_children("*", "Light3D", true, false):
			light.layers |= 2
	for i in range(1, rooms.size()):
		rooms[i].entry_closed.connect(rooms[i - 1].cleanup_enemies)
	hold_start_room()
	if rooms.size() > 1:
		rooms.back().cleared.connect(Game.dungeon_cleared.emit)
	generation_complete.emit()
	
# Room override functions:
#
# assign specific encounters for rooms so we can tutorialize a bit and do boss fights
func assign_encounters() -> void:
	for i in range(1, rooms.size()):
		var room := rooms[i]
		var room_override := get_room_override(i)
		if room_override:
			room.reward = room_override.reward
		if room.spawners.is_empty():
			continue
		shuffle(room.spawners)
		if room_override and not room_override.enemies.is_empty():
			room.encounter = room_override.enemies.duplicate()
		else:
			room.encounter = roll_random_encounter(i, room.spawners.size())
		print_verbose("Room %d (%s): %d enemies" % [i, room.name, room.encounter.size()])

func get_room_override(room_number: int) -> RoomOverride:
	return sequence.get_override(room_number)

func roll_random_encounter(room_number: int, capacity: int) -> Array[PackedScene]:
	var result : Array[PackedScene] = []
	if enemy_pool.is_empty():
		return result
	var progress := clampf(float(room_number - 1) / maxf(sequence.room_count - 1, 1), 0.0, 1.0)
	var chance := lerpf(spawn_chance_min, spawn_chance_max, progress)
	for i in capacity:
		if rng.randf() < chance:
			result.append(pick(enemy_pool))
	if result.is_empty():
		result.append(pick(enemy_pool))
	return result

func shuffle(array: Array) -> void:
	for i in range(array.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var temp = array[i]
		array[i] = array[j]
		array[j] = temp

func hold_start_room() -> void:
	for door in start_room.exit_doors:
		door.close(true)
	if Game.current_state == GameManager.game_state.PLAY:
		start_room.clear()
	else:
		Game.state_changed.connect(_on_game_state_changed)

func _on_game_state_changed(state: GameManager.game_state) -> void:
	if state == GameManager.game_state.PLAY:
		Game.state_changed.disconnect(_on_game_state_changed)
		start_room.clear()

## EZ Dungeon Generation:
#
# add first room
# pick a random free door on the newest room
# add a random room, pick a random free door in that room
# rotate and move the new room so the two doors meet
# check for overlaps --- on overlap delete it and retry
# if no collision, connect the rooms by the shared door
# after too many retries, remove previous room and try from there
#
# this works like 95% of the time
#

func add_main_rooms() -> void:
	var attempts := 0
	var backtracks := 0
	while rooms.size() - 1 < sequence.room_count:
		var current_room := rooms.back() as Room
		if attempts >= attempts_limit or current_room.doors.is_empty():
			if rooms.size() == 1 or backtracks >= backtrack_limit:
				break
			remove_last_room()
			backtracks += 1
			attempts = 0
			continue

		var new_room := add_room(pick_room_scene(rooms.size()))
		var out_door := current_room.select_random_unconnected_door(rng)
		var in_door := new_room.select_random_unconnected_door(rng)
		if in_door == null:
			new_room.queue_free()
			attempts += 1
			continue

		var out_quat := Quaternion(out_door.global_basis)
		var in_quat := Quaternion(in_door.global_basis)
		var rotation_difference := in_quat.inverse() * out_quat
		var rotation_180 := Quaternion(Vector3(0, 1, 0), PI)
		var final_rotation := rotation_difference * rotation_180
		new_room.global_transform.basis *= Basis(final_rotation)

		var align_position := out_door.global_position
		var relative_position := new_room.global_position - in_door.global_position
		new_room.global_position = align_position + relative_position

		if overlaps_rooms(new_room):
			print_verbose("Overlapping rooms, attempt %d" % attempts)
			new_room.queue_free()
			attempts += 1
			continue

		attempts = 0
		rooms.append(new_room)
		current_room.connect_exit(out_door)
		new_room.connect_entry(in_door, out_door)

	if rooms.size() - 1 < sequence.room_count:
		push_warning("Dungeon generated %d of %d rooms" % [rooms.size() - 1, sequence.room_count])

func remove_last_room() -> void:
	var room := rooms.pop_back() as Room
	print_verbose("Backtracking from room %d" % rooms.size())
	(rooms.back() as Room).disconnect_exit(room.entry_door)
	room.queue_free()

# unified navmesh for whole dungeon replaces individual room navmeshes which only worked by accident
func bake_navigation() -> void:
	var exit_doors : Array[Door] = []
	for room in rooms:
		for door in room.exit_doors:
			door.remove_child(door.closed_door)
			exit_doors.append(door)

	var navigation_mesh := navigation_region.navigation_mesh
	var source_geometry := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(navigation_mesh, source_geometry, self)
	NavigationServer3D.bake_from_source_geometry_data(navigation_mesh, source_geometry)
	navigation_region.navigation_mesh = navigation_mesh

	for door in exit_doors:
		door.add_child(door.closed_door)

func pick_room_scene(room_number: int) -> PackedScene:
	var room_override := get_room_override(room_number)
	if room_override and room_override.room_scene:
		return room_override.room_scene
	return pick(room_scenes)

func pick(array: Array) -> Variant:
	return array[rng.randi_range(0, array.size() - 1)]

func overlaps_rooms(new_room: Room) -> bool:
	# shrink so rooms touching at the door don't count as overlapping
	var bounds := new_room.get_bounds().grow(-0.05)
	for room in rooms:
		if bounds.intersects(room.get_bounds()):
			return true
	return false

func add_room(room_scene:PackedScene) -> Room:
	var new_room := room_scene.instantiate() as Room
	new_room.initialize()
	add_child(new_room)
	return new_room
