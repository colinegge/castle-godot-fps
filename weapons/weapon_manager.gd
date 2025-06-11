class_name WeaponManager
extends Node

enum WEAPONS {PISTOL, MACHINEGUN, SHOTGUN}

var weapon_slots:Dictionary = {
	WEAPONS.PISTOL: true,
	WEAPONS.MACHINEGUN: true,
	WEAPONS.SHOTGUN: true
}

@export var weapon_container : Node3D
@export var default_weapon:WEAPONS = WEAPONS.PISTOL

@onready var weapons:Array = weapon_container.get_children()

var aim_position:Node3D

var current_slot := 0
var current_weapon : Weapon

signal weapon_fired(weapon)
	
func init(_position:Node3D):
	aim_position = _position

	for weapon in weapons:
		if(weapon is Weapon):
			weapon.init(aim_position)
			weapon.fired.connect(on_weapon_fired)

	switch_to_weapon(default_weapon)
	
func switch_to_weapon(slot_index:int):
	if slot_index < 0 or slot_index >= weapon_slots.size():
		return
	if !weapon_slots[current_slot]:
		return
	disable_all_weapons()
	current_weapon = weapons[slot_index]
	current_weapon.show()
#	if cur_weapon.has_method("set_active"):
#		cur_weapon.set_active()
#	else:
#		cur_weapon.show()
#	emit_ammo_changed_signal()

func disable_all_weapons():
	for weapon in weapons:
		weapon.hide()
	
func try_attack(attack_input_just_pressed: bool, attack_input_held: bool):
	await get_tree().physics_frame
	current_weapon.attack(attack_input_just_pressed, attack_input_held)
	
func on_weapon_fired(weapon):
	weapon_fired.emit(weapon)
