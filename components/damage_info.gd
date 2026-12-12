extends RefCounted
class_name DamageInfo

enum Type { GENERIC, BULLET, MELEE, EXPLOSION }

#damage payload and attacker infos
var amount : float
var source : Node
var attacker : Node
var position : Vector3
var direction : Vector3
var type : Type

func _init(_amount: float, _source: Node = null, _position := Vector3.ZERO, _direction := Vector3.ZERO, _type := Type.GENERIC) -> void:
	amount = _amount
	source = _source
	attacker = _source
	position = _position
	direction = _direction.normalized()
	type = _type
