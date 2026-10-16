extends Area3D
class_name Hitbox

signal was_hit(info: DamageInfo)

func hit(info: DamageInfo):
	was_hit.emit(info)
