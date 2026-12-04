extends Node3D
class_name Weapon

@export var capacity : int
@export var ammo : int
@export var damage : float
@export var attack_rate : float = 1.0
@export var automatic : bool
@export var casts_per_attack := 1
@export_range(0.0, 45.0, 0.1, "suffix:°") var spread := 0.0
@export var caster : Node3D
@export var recoil_force := 0.2
@export var attack_animation := &"LightFlash"
@export_flags_3d_render var view_layers := 2
@export var show_crosshair := true

var aim_position : Node3D
@onready var animation_player : AnimationPlayer = $AnimationPlayer

var attack_timer : Timer
var can_attack := true

signal fired(weapon)
signal reloaded
signal empty

# Called when the node enters the scene tree for the first time.
func _ready():
	for mesh: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
		mesh.layers = view_layers
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	attack_timer = Timer.new()
	attack_timer.wait_time = attack_rate
	attack_timer.timeout.connect(attack_finished)
	attack_timer.one_shot = true
	add_child(attack_timer)
	
func init(_aimcast:Node3D):
	aim_position = _aimcast
	caster.set_cast_origin(aim_position)
	caster.set_damage(damage)

func attack(attack_input_just_pressed: bool, attack_input_held: bool):
	
	if !can_attack:
		return
	if automatic and !attack_input_held:
		return
	elif !automatic and !attack_input_just_pressed:
		return

	caster.fire(casts_per_attack, spread)

	animation_player.stop()
	animation_player.play(attack_animation)
	
	fired.emit(self)
	can_attack = false
	attack_timer.start()

func attack_finished():
	can_attack = true
