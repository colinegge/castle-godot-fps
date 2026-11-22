extends EnemyState
class_name StrafeState

@export var preferred_distance := 8.0
## correction strength
@export var distance_correction := 0.5
@export var left_animation := "WalkLeft"
@export var right_animation := "WalkRight"
@export var forward_animation := "Walk"
@export var back_animation := "WalkBack"

var side := 1.0

func enter() -> void:
	side = 1.0 if randf() < 0.5 else -1.0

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
		direction = (toward.cross(Vector3.UP) * side + radial).normalized()

	enemy.set_direction(direction)
	enemy.aim_towards(enemy.aggro_target.global_position, delta)
	play_move_animation(direction)

func exit() -> void:
	enemy.set_direction(Vector3.ZERO)

# flip if the next step leaves the navmesh (wall, ledge, door)
func is_walkable(direction: Vector3) -> bool:
	var map := enemy.get_world_3d().navigation_map
	var probe := enemy.global_position + direction
	var closest := NavigationServer3D.map_get_closest_point(map, probe)
	return Vector2(closest.x - probe.x, closest.z - probe.z).length() < 0.3

func play_move_animation(direction: Vector3) -> void:
	var local := enemy.global_basis.inverse() * direction
	var animation_name := right_animation if local.x > 0.0 else left_animation
	if absf(local.z) > absf(local.x):
		var straight := back_animation if local.z > 0.0 else forward_animation
		if enemy.animation_player.has_animation(straight):
			animation_name = straight
	if enemy.animation_player.current_animation != animation_name:
		enemy.animation_player.play(animation_name)
