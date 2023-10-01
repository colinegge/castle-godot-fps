extends CharacterBody3D
class_name CharacterMotor

#settings
@export var move_speed := 10.0
@export var acceleration_ground := 7.0
@export var acceleration_air := 1.0
@export var gravity := 30.0
@export var jump_velocity := 5.0
@export var turn_speed := 0.1

#movement status
@onready var acceleration := acceleration_ground
var direction := Vector3()
var gravity_vector := Vector3()
var added_velocity := Vector3()
var jump_queued := false

func set_direction(_direction : Vector3):
	direction = _direction
	
func rotate_towards_velocity(_delta):
	rotate_towards(transform.origin + velocity, _delta)

#i don't know how this works yet
func rotate_towards(_target : Vector3,_delta):
	var global_pos = global_transform.origin
	var player_pos = _target
	var rotation_speed = turn_speed
	var wtransform = global_transform.looking_at(Vector3(player_pos.x,global_pos.y,player_pos.z),Vector3(0,1,0))
	var wrotation = Quaternion(global_transform.basis).slerp(Quaternion(wtransform.basis), rotation_speed)
	global_transform = Transform3D(Basis(wrotation), global_transform.origin)
	
	
#func rotate_towards(_target : Vector3):
#	var look_target := _target
#	look_target.y = global_position.y
#	look_at(look_target, Vector3.UP)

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
