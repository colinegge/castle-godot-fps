class_name WeaponPickup
extends Pickup

@export var weapon : WeaponManager.WEAPONS

func apply(player: PlayerCharacter) -> void:
	player.weapon_manager.unlock_weapon(weapon)
