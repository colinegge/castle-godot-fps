extends Area3D
class_name Hitbox

signal was_hit(info: DamageInfo)
signal friendly_hit(info: DamageInfo)

## emit friendly-hit for attackers in this group
@export var friendly_group : StringName

func hit(info: DamageInfo):
	if friendly_group and is_instance_valid(info.attacker) and info.attacker.is_in_group(friendly_group):
		friendly_hit.emit(info)
		return
	was_hit.emit(info)
