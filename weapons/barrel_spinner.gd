class_name BarrelSpinner
extends Node

@export var weapon : Weapon
@export var barrels : Node3D
@export var barrel_count := 6

var angle := 0.0
var target_angle := 0.0

func _ready() -> void:
	weapon.fired.connect(_on_weapon_fired)

func _on_weapon_fired(_weapon: Weapon) -> void:
	target_angle += TAU / barrel_count

func _process(delta: float) -> void:
	var speed := TAU / barrel_count / weapon.attack_rate
	angle = move_toward(angle, target_angle, speed * delta)
	if angle == target_angle:
		angle = fmod(angle, TAU)
		target_angle = angle
	barrels.rotation.z = angle
