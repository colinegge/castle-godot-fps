class_name FirstPersonCharacter
extends CharacterBody3D

#settings
@export var move_speed : float = 10.0;
@export var acceleration_ground = 7.0
@export var acceleration_air = 1.0
@export var gravity = 30.0
@export var jump_velocity = 5.0
@export var mouse_sensitivity = 50

#references
@onready var head := $Head
@onready var camera := $Head/Camera
@onready var aimcast := $"Head/Camera/AimCast"

@onready var sound := $PlayerSound

@onready var active_weapon := $"Weapons/Gun" as HitscanWeapon

#movement status
@onready var accel = acceleration_ground
var direction = Vector3()
var gravity_vector = Vector3()

#MOVEMENT
func _unhandled_input(event):
	if event is InputEventMouseButton:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	elif event.is_action_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion:
			head.rotate_y(-event.relative.x * mouse_sensitivity * .0001)
			camera.rotate_x(-event.relative.y * mouse_sensitivity * .0001)
			camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-90), deg_to_rad(90))

func _physics_process(delta):
	# Get the input direction and handle the movement/deceleration.
	var input_dir = Input.get_vector("left", "right", "forward", "back")
	direction = (head.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	#jumping and gravity
	if is_on_floor():
		accel = acceleration_ground
		gravity_vector = Vector3.ZERO
	else:
		accel = acceleration_air
		gravity_vector += Vector3.DOWN * gravity * delta
		
	if Input.is_action_just_pressed("jump") and is_on_floor():
		gravity_vector = Vector3.UP * jump_velocity
	
	#move
	velocity = velocity.lerp(direction * move_speed, accel * delta)
	velocity.y = gravity_vector.y
	
	move_and_slide()
	
func _process(delta):
	
	if Input.is_action_just_pressed("fire"):
		active_weapon.fire(aimcast)
		sound.set_stream(active_weapon.sfx)
		sound.play()
