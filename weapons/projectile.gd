extends CharacterBody3D
class_name Projectile

signal collided

@export var speed : float

var alive := true
var attacker : Node

func start(_position,_target):
	look_at_from_position(_position,_target)
	velocity = -global_transform.basis.z * speed

func _physics_process(delta: float) -> void:
	if not alive:
		return
	
	var collision = move_and_collide(velocity * delta)
	if collision:
		velocity = Vector3.ZERO
		alive = false
		collided.emit()
