extends Node3D

@export var player_input : PlayerInput
@export var target_position: Node3D
@export var speed = 12

@export var drag_amount := 1.0
@export var drag_smooth := 8.0
@export var rotation_amount := 2.0
@export var rotation_smooth := 3.0
@export var recoil_sharpness := 50.0
@export var recoil_return_sharpness := 5.0
@export var max_recoil_distance := 5.0
@export var recoil_force := 5.0

var accumulated_recoil := Vector3.ZERO
var recoil_position := Vector3.ZERO
var sway_position := Vector3.ZERO
var start_rotation := Quaternion.IDENTITY
var look_motion := Vector2.ZERO

# Called when the node enters the scene tree for the first time.
func _ready():
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	sway_position = target_position.position
	start_rotation = target_position.transform.basis.get_rotation_quaternion()
	player_input.input_look.connect(func(motion: Vector2): look_motion += motion)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	update_sway(delta)
	update_recoil(delta)
	position = sway_position + recoil_position

func on_weapon_fired(weapon):
	accumulated_recoil += Vector3.BACK * weapon.recoil_force
	accumulated_recoil = accumulated_recoil.limit_length(max_recoil_distance)

func update_sway(delta):
	# normalise to 60 fps
	var motion: Vector2 = look_motion / (maxf(delta, 0.001) * 60.0)
	look_motion = Vector2.ZERO
	var drag := Vector3(motion.x * -drag_amount/100, motion.y * drag_amount/200, 0)
	sway_position = sway_position.lerp(target_position.position + drag, 1.0 - exp(-drag_smooth * delta))
	
func update_recoil(delta):
	if(recoil_position.z <= accumulated_recoil.z * 0.99):
		recoil_position = recoil_position.lerp(accumulated_recoil, 1.0 - exp(-recoil_sharpness * delta))
	else:
		recoil_position = recoil_position.lerp(Vector3.ZERO, 1.0 - exp(-recoil_return_sharpness * delta))
		accumulated_recoil = recoil_position
