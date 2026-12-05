extends RefCounted
class_name DamageInfo

enum Type { GENERIC, BULLET, MELEE, EXPLOSION }

var amount : float
## what dealt the damage (caster, enemy, explosion)
var source : Node
## who gets the blame: the source, or whoever fired it
var attacker : Node
var position : Vector3
## direction of the hit, normalized. zero if unknown
var direction : Vector3
var type : Type

func _init(_amount: float, _source: Node = null, _position := Vector3.ZERO, _direction := Vector3.ZERO, _type := Type.GENERIC) -> void:
	amount = _amount
	source = _source
	attacker = _source
	position = _position
	direction = _direction.normalized()
	type = _type
