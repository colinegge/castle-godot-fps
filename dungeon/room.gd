extends Node3D
class_name Room

signal cleared
signal entry_closed

@export var encounter_trigger : Area3D
## run the boss fight in place of dungeon's spawns
@export var boss_fight : BossFight

var boundary : Area3D
var doors : Array[Door]
var connected_doors : Array[Door]
var spawners : Array[Spawner]
var entry_door : Door
var exit_doors : Array[Door]
var encounter : Array[PackedScene]
var reward : PackedScene
var alive_enemies := 0
var enemies : Array[Enemy]

var hasSpawned := false
var boss_room_entered := false

func initialize() -> void:
	boundary = $Boundary as Area3D
	if encounter_trigger == null:
		encounter_trigger = boundary
	encounter_trigger.body_entered.connect(on_boundary_entered)
	if boss_fight:
		boundary.body_entered.connect(on_boss_room_entered)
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

func connect_exit(door: Door) -> void:
	doors.erase(door)
	exit_doors.append(door)
	door.open(true)

func disconnect_exit(door: Door) -> void:
	exit_doors.erase(door)
	doors.append(door)
	door.close(true)

func connect_entry(own_door: Door, shared_door: Door) -> void:
	doors.erase(own_door)
	own_door.remove_blocker()
	entry_door = shared_door

func apply_initial_doors() -> void:
	if encounter.is_empty() and reward == null:
		for door in exit_doors:
			door.set_light(true)
	else:
		for door in exit_doors:
			door.close(true)

func on_boundary_entered(body:PhysicsBody3D):
	if(hasSpawned):
		return
	if body is PlayerCharacter:
		hasSpawned = true
		if encounter.is_empty() and not boss_fight:
			clear()
			return
		lock()
		if entry_door == null:
			start_encounter()

func start_encounter() -> void:
	if boss_fight:
		boss_fight.start(self)
		Game.encounter_started.emit()
		Game.boss_fight_started.emit()
		return
	for i in encounter.size():
		var ring := floori(float(i) / spawners.size())
		var angle := TAU * float(i) / float(maxi(encounter.size() - spawners.size(), 1))
		var offset := Vector3(cos(angle), 0, sin(angle)) * 1.5 * ring
		track(spawners[i % spawners.size()].spawn(encounter[i], offset, i == 0))
	Game.encounter_started.emit()

# i don't like all the boss-room checks in the room script but there's only one boss fight so its ok
func on_boss_room_entered(body: PhysicsBody3D) -> void:
	if boss_room_entered or not body is PlayerCharacter:
		return
	boss_room_entered = true
	Game.boss_room_entered.emit()

# place reward at room center
func spawn_reward() -> Node3D:
	if reward == null:
		return null
	var center := get_bounds().get_center()
	var point := Vector3(center.x, global_position.y, center.z)
	var map := get_world_3d().navigation_map
	if not NavigationServer3D.map_get_regions(map).is_empty():
		point = NavigationServer3D.map_get_closest_point(map, point)
	var instance : Node3D = reward.instantiate()
	instance.position = to_local(point)
	add_child.call_deferred(instance)
	return instance

func track(enemy: Enemy) -> void:
	alive_enemies += 1
	enemies.append(enemy)
	enemy.died.connect(on_enemy_died)
	enemy.spawned.connect(track)

func cleanup_enemies() -> void:
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.queue_free()
	enemies.clear()

func lock() -> void:
	close_entry()
	for door in exit_doors:
		door.close()

func close_entry() -> void:
	if entry_door == null:
		return
	entry_door.close_condition = is_player_inside
	entry_door.closed.connect(on_entry_closed, CONNECT_ONE_SHOT)
	entry_door.close()

func is_player_inside() -> bool:
	var player := get_tree().get_first_node_in_group("Player") as PhysicsBody3D
	return player == null or boundary.overlaps_body(player)

func on_entry_closed() -> void:
	entry_closed.emit()
	start_encounter()

func on_enemy_died() -> void:
	alive_enemies -= 1
	if alive_enemies <= 0:
		clear()

func clear() -> void:
	cleared.emit()
	var pickup := spawn_reward()
	if pickup and pickup.has_signal("picked_up"):
		pickup.connect("picked_up", open_exits)
	else:
		open_exits()

func open_exits() -> void:
	if not encounter.is_empty() or boss_fight:
		Game.exits_opened.emit()
	if exit_doors.is_empty():
		if entry_door:
			entry_door.open()
			entry_door.set_light(true)
		return
	for door in exit_doors:
		door.open()
		door.set_light(true)
