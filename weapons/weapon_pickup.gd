class_name WeaponPickup
extends Area3D

@export var weapon : WeaponManager.WEAPONS
@export var color := Color.WHITE
@export var model : Node3D
@export var mesh : MeshInstance3D
@export var light : OmniLight3D
@export var spin_speed := 90.0
@export var bob_height := 0.15
@export var bob_speed := 2.0

signal picked_up

var time := 0.0
var model_rest : Vector3

func _ready() -> void:
	model_rest = model.position
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	mesh.material_override = material
	light.light_color = color
	body_entered.connect(on_body_entered)

func _process(delta: float) -> void:
	time += delta
	model.rotate_y(deg_to_rad(spin_speed) * delta)
	model.position = model_rest + Vector3.UP * sin(time * bob_speed) * bob_height

func on_body_entered(body: Node3D) -> void:
	if body is PlayerCharacter and body.health.hp > 0:
		body.weapon_manager.unlock_weapon(weapon)
		picked_up.emit()
		queue_free()
