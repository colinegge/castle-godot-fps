extends Node
class_name GDCharacterVelocity

# Settings
@export var max_speed: float = 10.0
@export var acceleration: float = 10.0
@export var gravity: float = 30.0

# Status
var velocity: Vector3

func _ready():
	velocity = Vector3.ZERO

func accelerate_to_velocity(_velocity: Vector3) -> void:
	velocity = velocity.lerp(_velocity, acceleration * get_physics_process_delta_time())
	
func decelerate() -> void:
	accelerate_to_velocity(Vector3.ZERO)

func accelerate_in_direction(_direction: Vector3) -> void:
	accelerate_to_velocity(_direction * max_speed)

func move_body(_body: CharacterBody3D) -> void:
	print_debug(velocity);
	_body.velocity = velocity
	_body.move_and_slide()
