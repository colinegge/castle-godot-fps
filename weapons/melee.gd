class_name Melee
extends Node3D

@export var damage_zone : Area3D
@export var blood_impact : PackedScene
@export var push_force := 5.0

@onready var cast_origin : Node3D = self

var damage : float

signal fired()
signal hit(isenemy,hitposition,hitnormal,collider)

func _ready() -> void:
	damage_zone.top_level = true

func _physics_process(_delta: float) -> void:
	damage_zone.global_transform = cast_origin.global_transform.orthonormalized()

func set_cast_origin(_origin: Node3D):
	cast_origin = _origin

func set_damage(_damage):
	damage = _damage

func fire(_casts: int, _spread: float):
	fired.emit()

func strike():
	if not is_visible_in_tree():
		return
	
	var t : Transform3D = cast_origin.global_transform.orthonormalized()
	var forward := -t.basis.z
	
	for area in damage_zone.get_overlapping_areas():
		if area is Hitbox and not area.owner.is_in_group("Player"):
			var hit_position := t.origin + forward * t.origin.distance_to(area.global_position)
			area.hit(DamageInfo.new(damage, self, hit_position, forward, DamageInfo.Type.MELEE))
			hit.emit(true, hit_position, -forward, area)
			spawn_impact_effect(hit_position, area)
			
	for body in damage_zone.get_overlapping_bodies():
		if body is RigidBody3D:
			body.apply_central_impulse(forward * push_force)

func spawn_impact_effect(hitposition: Vector3, collider: Node3D):
	if blood_impact == null:
		return
	var newimpact = blood_impact.instantiate()
	collider.get_parent().add_child(newimpact)
	newimpact.global_position = hitposition
