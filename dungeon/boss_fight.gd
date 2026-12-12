extends Node3D
class_name BossFight

@export var boss_scene : PackedScene
@export var mage_scene : PackedScene
@export var skeleton_scene : PackedScene
@export var boss_spawner : Spawner
@export var mage_spawners : Array[Spawner]
@export var skeleton_spawners : Array[Spawner]

var room : Room
var splits : Array[Enemy]
var burst_splits := 0

func start(fight_room: Room) -> void:
	room = fight_room
	var boss := boss_spawner.spawn(boss_scene)
	room.track(boss)
	boss.spawned.connect(on_big_split)

func on_big_split(child: Enemy) -> void:
	if splits.is_empty():
		spawn_wave.call_deferred(mage_scene, mage_spawners)
	splits.append(child)
	child.health.health_depleted.connect(on_mid_split, CONNECT_ONE_SHOT)

# spawn skellies once all the medium slimes burst
func on_mid_split() -> void:
	burst_splits += 1
	if burst_splits == splits.size():
		spawn_wave.call_deferred(skeleton_scene, skeleton_spawners)

func spawn_wave(enemy_scene: PackedScene, spawners: Array[Spawner]) -> void:
	for i in spawners.size():
		room.track(spawners[i].spawn(enemy_scene, Vector3.ZERO, i == 0))
