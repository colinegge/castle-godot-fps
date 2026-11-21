extends Node3D
class_name Sconce

@export var particles : GPUParticles3D
@export var light : Light3D
@export var flicker : AnimationPlayer
@export var lit := true : set = set_lit

func _ready() -> void:
	_scale_flicker()
	_apply()

func set_lit(value: bool) -> void:
	lit = value
	if is_node_ready():
		_apply()

func _scale_flicker() -> void:
	var library := flicker.get_animation_library(&"").duplicate(true) as AnimationLibrary
	var animation := library.get_animation(&"flicker")
	var track := animation.find_track(NodePath("OmniLight3D:light_energy"), Animation.TYPE_VALUE)
	var factor := light.light_energy / float(animation.track_get_key_value(track, 0))
	for i in animation.track_get_key_count(track):
		animation.track_set_key_value(track, i, float(animation.track_get_key_value(track, i)) * factor)
	flicker.stop()
	flicker.remove_animation_library(&"")
	flicker.add_animation_library(&"", library)

func _apply() -> void:
	particles.emitting = lit
	light.visible = lit
	if lit:
		flicker.play(&"flicker")
	else:
		flicker.pause()
