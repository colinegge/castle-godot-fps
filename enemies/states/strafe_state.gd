extends EnemyState
class_name StrafeState

@export var preferred_distance := 8.0
## correction strength
@export var distance_correction := 0.5
@export var left_animation := "WalkLeft"
@export var right_animation := "WalkRight"

var side := 1.0

func enter() -> void:
	side = 1.0 if randf() < 0.5 else -1.0
	play_side_animation()

func tick(delta: float) -> void:
	var to_target := enemy.aggro_target.global_position - enemy.global_position
	to_target.y = 0
	var distance := to_target.length()
	if distance < 0.01:
		enemy.set_direction(Vector3.ZERO)
		return
	var toward := to_target / distance

	var radial := toward * clampf((distance - preferred_distance) * distance_correction, -1.0, 1.0)
	var direction := (toward.cross(Vector3.UP) * side + radial).normalized()

	if not is_walkable(direction):
		side = -side
		play_side_animation()
		direction = (toward.cross(Vector3.UP) * side + radial).normalized()

	enemy.set_direction(direction)
	enemy.aim_towards(enemy.aggro_target.global_position, delta)

func exit() -> void:
	enemy.set_direction(Vector3.ZERO)

# flip if the next step leaves the navmesh (wall, ledge, door)
func is_walkable(direction: Vector3) -> bool:
	var map := enemy.get_world_3d().navigation_map
	var probe := enemy.global_position + direction
	var closest := NavigationServer3D.map_get_closest_point(map, probe)
	return Vector2(closest.x - probe.x, closest.z - probe.z).length() < 0.3

func play_side_animation() -> void:
	enemy.animation_player.play(right_animation if side > 0.0 else left_animation)
