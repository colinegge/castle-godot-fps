extends CharacterBody3D
class_name CharacterMotor

#settings
@export var move_speed := 10.0
@export var acceleration_ground := 7.0
@export var acceleration_air := 1.0
@export var gravity := 30.0
@export var jump_velocity := 5.0
@export var coyote_time := 0.1
@export var jump_buffer_time := 0.1 #pre grounded coyote time
@export var turn_speed := 0.1

#movement status
@onready var acceleration := acceleration_ground
var direction := Vector3()
var added_velocity := Vector3()
var jump_buffer_timer := 0.0
var time_since_grounded := 0.0
var can_jump := false

func set_direction(_direction : Vector3):
	direction = _direction
	
func rotate_towards_velocity(_delta):
	var flat_velocity := Vector3(velocity.x, 0.0, velocity.z)
	if flat_velocity.length_squared() < 0.25:
		return
	rotate_towards(global_position + flat_velocity, _delta)

func rotate_towards(_target : Vector3, _delta, _speed := turn_speed):
	var flat_target := Vector3(_target.x, global_position.y, _target.z)
	if global_position.distance_squared_to(flat_target) < 0.0001:
		return
	var wtransform := global_transform.looking_at(flat_target, Vector3.UP)
	var wrotation := Quaternion(global_transform.basis).slerp(Quaternion(wtransform.basis), _speed)
	global_transform = Transform3D(Basis(wrotation), global_transform.origin)

func try_jump():
	jump_buffer_timer = jump_buffer_time

func clear_jump_buffer():
	jump_buffer_timer = 0.0
	
func add_velocity(_vector : Vector3):
	added_velocity += _vector

func _physics_process(delta):
	if is_on_floor():
		acceleration = acceleration_ground
		time_since_grounded = 0.0
		can_jump = true
	else:
		acceleration = acceleration_air
		time_since_grounded += delta
		velocity.y -= gravity * delta

	if jump_buffer_timer > 0.0 and can_jump and time_since_grounded <= coyote_time:
		velocity.y = jump_velocity
		can_jump = false
		jump_buffer_timer = 0.0
	else:
		jump_buffer_timer = maxf(jump_buffer_timer - delta, 0.0)

	var weight := 1.0 - exp(-acceleration * delta)
	var horizontal := Vector3(velocity.x, 0, velocity.z).lerp(Vector3(direction.x, 0, direction.z) * move_speed, weight)
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	velocity += added_velocity

	move_and_slide()

	added_velocity = Vector3.ZERO
