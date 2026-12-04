extends Node3D
class_name Sconce

@export var particles : GPUParticles3D
@export var light : Light3D
@export var lit := true : set = set_lit
@export var flicker_amount := 0.12
@export var flicker_speed := 1.0

var base_energy : float
var time : float

func _ready() -> void:
	base_energy = light.light_energy
	time = randf() * 100.0
	_apply()

func set_lit(value: bool) -> void:
	lit = value
	if is_node_ready():
		_apply()

func _process(delta: float) -> void:
	time += delta * flicker_speed
	var wave := sin(time * 7.0) * 0.6 + sin(time * 17.3) * 0.4
	light.light_energy = base_energy * (1.0 + wave * flicker_amount)

func _apply() -> void:
	particles.emitting = lit
	light.visible = lit
	set_process(lit)
