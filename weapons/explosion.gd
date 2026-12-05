extends Area3D

@export var effect : PackedScene
@export var radius : float = 5
@export var damage : float = 10
@export var force : float = 30
@export var sound : AudioStream

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$CollisionShape3D.shape.radius = radius

func _explode() -> void:
	var attacker : Node = owner.attacker if owner is Projectile else self
	for area in get_overlapping_areas():
		if area is Hitbox:
			var direction := global_position.direction_to(area.global_position)
			var info := DamageInfo.new(damage, self, area.global_position, direction, DamageInfo.Type.EXPLOSION)
			info.attacker = attacker
			area.hit(info)
			
	var force_dir : Vector3
	var random_vector : Vector3
	
	for body in get_overlapping_bodies():
		if body is RigidBody3D:
			var body_center = body.to_global(body.center_of_mass)
			force_dir = global_position.direction_to(body_center)
			body.apply_central_impulse(force_dir * force)
			
	var spawn = effect.instantiate()
	get_tree().current_scene.add_child(spawn)
	spawn.global_position = global_position
	if sound:
		OneShotSound.play_at(sound, global_position, get_tree().current_scene)
	
	owner.queue_free()
