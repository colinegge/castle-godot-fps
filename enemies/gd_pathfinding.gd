extends Node3D
class_name GDPathfinding

@export var character_velocity : GDCharacterVelocity
@onready var agent: NavigationAgent3D = $NavigationAgent3D

func _ready():
	agent.velocity_computed.connect(_on_velocity_computed)

func set_target_position(target_position: Vector3) -> void:
	agent.target_position = target_position

func follow_path() -> void:
	if agent.is_target_reached():
		character_velocity.decelerate()
		return

	var next_location = agent.get_next_path_position()
	var dir = global_transform.origin.direction_to(next_location)
	character_velocity.accelerate_in_direction(dir)
	agent.velocity = character_velocity.velocity

func _on_velocity_computed(velocity: Vector3) -> void:
	pass
	character_velocity.velocity = velocity

