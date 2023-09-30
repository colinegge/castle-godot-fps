extends Area3D
class_name Hitbox

signal was_hit(damage:float)

func hit(damage):
	was_hit.emit(damage)
