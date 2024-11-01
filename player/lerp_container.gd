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

# Called when the node enters the scene tree for the first time.
func _ready():
	sway_position = target_position.position
	start_rotation = target_position.transform.basis.get_rotation_quaternion()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta):
	update_sway(delta)
	update_recoil(delta)
	position = sway_position + recoil_position

func on_weapon_fired(weapon):
	accumulated_recoil += Vector3.BACK * weapon.recoil_force
	accumulated_recoil = accumulated_recoil.limit_length(max_recoil_distance)

func update_sway(delta):
	var drag := Vector3(player_input.look.x * -drag_amount/100, player_input.look.y * drag_amount/200, 0);
	sway_position = position.lerp(target_position.position + drag,delta*drag_smooth)
	
func update_recoil(delta):
	if(recoil_position.z <= accumulated_recoil.z * 0.99):
		recoil_position = recoil_position.lerp(accumulated_recoil, recoil_sharpness * delta)
	else:
		recoil_position = recoil_position.lerp(Vector3.ZERO, recoil_return_sharpness * delta)
		accumulated_recoil = recoil_position
