class_name Weapon
extends Node3D

@export var capacity : int
@export var ammo : int
@export var damage : float
@export var attack_rate : float = 1.0
@export var automatic : bool
@export var casts_per_attack := 1
@export var spread := 0.0
@export var caster : Node3D

var aim_position : Node3D
var collision_mask : Array

var attack_timer : Timer
var can_attack := true

signal fired(weapon)
signal reloaded
signal empty

# Called when the node enters the scene tree for the first time.
func _ready():
	attack_timer = Timer.new()
	attack_timer.wait_time = attack_rate
	attack_timer.timeout.connect(attack_finished)
	attack_timer.one_shot = true
	add_child(attack_timer)
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func init(_aimcast:Node3D, _mask: Array):
	aim_position = _aimcast
	collision_mask = _mask;
	caster.set_cast_origin(aim_position)
	caster.set_damage(damage)
	print("init")

func attack(attack_input_just_pressed: bool, attack_input_held: bool):
	
	if !can_attack:
		return
	if automatic and !attack_input_held:
		return
	elif !automatic and !attack_input_just_pressed:
		return
		
	print("fire")

	caster.fire(casts_per_attack, spread)

	get_node("AnimationPlayer").stop()
	get_node("AnimationPlayer").play("fire")
	
	fired.emit(self)
	can_attack = false
	attack_timer.start()

func attack_finished():
	can_attack = true
