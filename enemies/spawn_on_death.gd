extends Node3D
class_name SpawnOnDeath

@export var enemy : Enemy
@export var spawnee : PackedScene
@export var count := 3
@export var spread := 1.5
@export var split_sound : AudioStream
@export var split_volume_db := 6.0

func _ready() -> void:
	enemy.health.health_depleted.connect(spawn_all)

# spawn a bunch of mini slimes on death (or anything really)
func spawn_all() -> void:
	var container := enemy.get_parent()
	var origin := enemy.global_position
	
	if split_sound:
		OneShotSound.play_at(split_sound, origin, container, split_volume_db)
		
	for i in count:
		var angle := TAU * float(i) / float(count)
		var point := snap_to_navmesh(origin + Vector3(cos(angle), 0, sin(angle)) * spread, origin.y)
		var child : Enemy = spawnee.instantiate()
		add_spawnee.call_deferred(container, child, point)
		enemy.spawned.emit(child)
		
	enemy.vfx.visual_root.queue_free()

func snap_to_navmesh(point: Vector3, height: float) -> Vector3:
	var map := get_world_3d().navigation_map
	
	if NavigationServer3D.map_get_regions(map).is_empty():
		return point
	
	var closest := NavigationServer3D.map_get_closest_point(map, point)
	return Vector3(closest.x, height, closest.z)

func add_spawnee(container: Node, child: Enemy, point: Vector3) -> void:
	container.add_child(child)
	child.global_position = point
	child.face_player()
	child.vfx.on_spawn()
