class_name HealthPickup
extends Pickup

func apply(player: PlayerCharacter) -> void:
	player.health.refill()
