class_name WeaponManager
extends Node

enum WEAPONS {MELEE, PISTOL, MACHINEGUN, SHOTGUN}

var weapon_slots:Dictionary = {
	WEAPONS.MELEE: true,
	WEAPONS.PISTOL: false,
	WEAPONS.MACHINEGUN: false,
	WEAPONS.SHOTGUN: false
}

@export var weapon_container : Node3D
@export var default_weapon:WEAPONS = WEAPONS.MELEE
@export var switch_duration := 0.12
@export var lowered_offset := Vector3(0, -0.45, 0)
@export var lowered_rotation := Vector3(deg_to_rad(-20.0), 0, 0)
@export var unlock_all := false
@export var drop_offset := Vector3(0, -0.9, 0)
@export var drop_rotation := Vector3(deg_to_rad(-45.0), 0, 0)
@export var drop_duration := 0.4

@onready var weapons:Array = weapon_container.get_children()

var aim_position:Node3D

var current_slot := 0
var current_weapon : Weapon
var switching := false

var rest_positions := {}
var rest_rotations := {}
var switch_tween : Tween

signal weapon_fired(weapon)
signal weapon_unlocked(slot_index)
signal weapon_changed(weapon: Weapon)
	
func init(_position:Node3D):
	aim_position = _position

	if unlock_all:
		for slot in weapon_slots:
			weapon_slots[slot] = true

	for weapon in weapons:
		if(weapon is Weapon):
			weapon.init(aim_position)
			weapon.fired.connect(on_weapon_fired)
		rest_positions[weapon] = weapon.position
		rest_rotations[weapon] = weapon.rotation

	disable_all_weapons()
	if !is_slot_available(default_weapon):
		return
	current_slot = default_weapon
	current_weapon = weapons[default_weapon]
	current_weapon.show()
	weapon_changed.emit(current_weapon)

func is_slot_available(slot_index:int) -> bool:
	return slot_index >= 0 and slot_index < weapons.size() and weapon_slots.get(slot_index, false)

func unlock_weapon(slot_index:int):
	if !weapon_slots.has(slot_index):
		return
	if !weapon_slots[slot_index]:
		weapon_slots[slot_index] = true
		weapon_unlocked.emit(slot_index)
	switch_to_weapon(slot_index)

func switch_to_weapon(slot_index:int):
	if !is_slot_available(slot_index) or slot_index == current_slot:
		return
	current_slot = slot_index
	kill_switch_tween()
	switching = true

	if current_weapon == weapons[slot_index]:
		raise_weapon()
		return
	if current_weapon == null:
		on_lowered()
		return

	switch_tween = create_tween()
	var weapon := current_weapon
	var duration := switch_duration * (1.0 - get_lowered_amount(weapon))
	switch_tween.set_parallel()
	switch_tween.tween_property(weapon, "position", rest_positions[weapon] + lowered_offset, duration).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	switch_tween.tween_property(weapon, "rotation", rest_rotations[weapon] + lowered_rotation, duration).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	switch_tween.chain().tween_callback(on_lowered)

func cycle_weapon(direction:int):
	var slot := current_slot
	for i in weapons.size():
		slot = wrapi(slot + direction, 0, weapons.size())
		if is_slot_available(slot):
			switch_to_weapon(slot)
			return

func on_lowered():
	disable_all_weapons()
	current_weapon = weapons[current_slot]
	current_weapon.position = rest_positions[current_weapon] + lowered_offset
	current_weapon.rotation = rest_rotations[current_weapon] + lowered_rotation
	current_weapon.show()
	weapon_changed.emit(current_weapon)
#	if cur_weapon.has_method("set_active"):
#		cur_weapon.set_active()
#	else:
#		cur_weapon.show()
#	emit_ammo_changed_signal()
	raise_weapon()

func raise_weapon():
	switch_tween = create_tween()
	var weapon := current_weapon
	var duration := switch_duration * get_lowered_amount(weapon)
	switch_tween.set_parallel()
	switch_tween.tween_property(weapon, "position", rest_positions[weapon], duration).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	switch_tween.tween_property(weapon, "rotation", rest_rotations[weapon], duration).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	switch_tween.chain().tween_callback(func(): switching = false)

func unequip():
	kill_switch_tween()
	switching = true
	if current_weapon == null:
		return
	var weapon := current_weapon
	current_weapon = null
	weapon_changed.emit(null)
	switch_tween = create_tween()
	switch_tween.set_parallel()
	switch_tween.tween_property(weapon, "position", rest_positions[weapon] + drop_offset, drop_duration).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	switch_tween.tween_property(weapon, "rotation", rest_rotations[weapon] + drop_rotation, drop_duration).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	switch_tween.chain().tween_callback(weapon.hide)

func get_lowered_amount(weapon:Node3D) -> float:
	if lowered_offset.is_zero_approx():
		return 1.0
	return clampf(weapon.position.distance_to(rest_positions[weapon]) / lowered_offset.length(), 0.0, 1.0)

func kill_switch_tween():
	if switch_tween and switch_tween.is_valid():
		switch_tween.kill()

func disable_all_weapons():
	for weapon in weapons:
		weapon.hide()
	
func try_attack(attack_input_just_pressed: bool, attack_input_held: bool):
	if switching or current_weapon == null:
		return
	current_weapon.attack(attack_input_just_pressed, attack_input_held)
	
func on_weapon_fired(weapon):
	weapon_fired.emit(weapon)
