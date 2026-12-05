extends ColorRect
class_name DamageVignette

@export var health : Health
@export_range(0.0, 1.0) var peak := 0.7
@export var fade_time := 0.45

var tween : Tween

func _ready() -> void:
	var shader_material := ShaderMaterial.new()
	shader_material.shader = preload("res://shaders/vignette.gdshader")
	material = shader_material
	set_intensity(0.0)
	health.damaged.connect(flash)

func flash(_info: DamageInfo) -> void:
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_method(set_intensity, peak, 0.0, fade_time).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)

func set_intensity(value: float) -> void:
	(material as ShaderMaterial).set_shader_parameter("intensity", value)
