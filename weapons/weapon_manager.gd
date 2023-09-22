class_name WeaponManager
extends Node

enum WEAPONS {PISTOL, MACHINEGUN, SHOTGUN}

var weapon_slots:Dictionary = {
	WEAPONS.PISTOL: true,
	WEAPONS.MACHINEGUN: true,
	WEAPONS.SHOTGUN: true
}

@export var default_weapon:WEAPONS = WEAPONS.PISTOL

@onready var weapons:Array = $Weapons.get_children()

var aim_position:Node3D
var collision_mask:Array

var current_slot := 0
var current_weapon = null
	
func init(_position:Node3D, _mask:Array):
	aim_position = _position
	collision_mask = _mask

	for weapon in weapons:
		if weapon.has_method("init"):
			weapon.init(aim_position,collision_mask)

			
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

	
func attack(attack_input_just_pressed: bool, attack_input_held: bool):
	current_weapon.attack(attack_input_just_pressed, attack_input_held)
