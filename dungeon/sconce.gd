extends Node3D
class_name Sconce

@export var particles : GPUParticles3D
@export var light : Light3D
@export var flicker : AnimationPlayer
@export var lit := true : set = set_lit

func _ready() -> void:
	_apply()

func set_lit(value: bool) -> void:
	lit = value
	if is_node_ready():
		_apply()

func _apply() -> void:
	particles.emitting = lit
	light.visible = lit
	if lit:
		flicker.play()
	else:
		flicker.pause()
