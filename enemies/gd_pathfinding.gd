extends Node3D
class_name GDPathfinding

@export var motor : CharacterMotor
@onready var agent: NavigationAgent3D = $NavigationAgent3D

var following := false

func _ready():
	agent.velocity_computed.connect(_on_velocity_computed)

func set_target_position(target_position: Vector3) -> void:
	agent.target_position = target_position

func follow_path() -> void:
	if agent.is_target_reached():
		stop()
		return

	following = true
	var dir := agent.get_next_path_position() - motor.global_position
	dir.y = 0
	dir = dir.normalized()
	if agent.avoidance_enabled:
		agent.velocity = dir * motor.move_speed
	else:
		motor.set_direction(dir)

func stop() -> void:
	following = false
	agent.velocity = Vector3.ZERO
	motor.set_direction(Vector3.ZERO)

func _on_velocity_computed(safe_velocity: Vector3) -> void:
	# avoidance can still report after stop(), ignore it
	if not following:
		return
	safe_velocity.y = 0
	motor.set_direction(safe_velocity / motor.move_speed)
