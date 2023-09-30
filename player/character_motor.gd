extends CharacterBody3D
class_name CharacterMotor

#settings
@export var move_speed := 10.0
@export var acceleration_ground := 7.0
@export var acceleration_air := 1.0
@export var gravity := 30.0
@export var jump_velocity := 5.0

#movement status
@onready var acceleration := acceleration_ground
var direction := Vector3()
var gravity_vector := Vector3()
var added_velocity := Vector3()
var jump_queued := false

func set_direction(_direction : Vector3):
	direction = _direction
	
func rotate_towards_velocity():
	look_at(transform.origin + velocity,Vector3.UP)
	
func rotate_towards(_target : Vector3):
	var look_target := _target
	look_target.y = global_position.y
	look_at(look_target)

func try_jump():
	jump_queued = true
	
func add_velocity(_vector : Vector3):
	added_velocity += _vector


func _physics_process(delta):
	
	if is_on_floor():
		acceleration = acceleration_ground
		gravity_vector = Vector3.ZERO

		if jump_queued:
			added_velocity = Vector3.UP * jump_velocity

	else:
		acceleration = acceleration_air
		gravity_vector = Vector3.DOWN * gravity * delta
	
	velocity = velocity.lerp(direction * move_speed, acceleration * delta)
	velocity += added_velocity
	velocity += gravity_vector
	
	move_and_slide()

	added_velocity = Vector3.ZERO
	jump_queued = false
