class_name HitscanWeapon
extends Weapon

@export var impact = preload("res://effects/BulletImpact.tscn")
@export var bloodimpact = preload("res://effects/BloodImpact.tscn")
@onready var handposition = $"../../Head/Camera/HandPosition"

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
	
func fire(aimcast):
	
	super(aimcast)
	
	if aimcast.is_colliding:
		var hitposition = aimcast.get_collision_point()
		var hitnormal = aimcast.get_collision_normal()
		var collider = aimcast.get_collider()
		
		var impact_select
		
		if collider.has_method("hit"):
			collider.hit(damage)
			impact_select = bloodimpact
		else:
			impact_select = impact
			
		
		var newimpact = impact_select.instantiate()
		collider.add_child(newimpact)
		newimpact.global_transform.origin = hitposition

		if hitnormal == Vector3.BACK:
			newimpact.look_at(hitposition + hitnormal, Vector3.RIGHT)
		else:
			newimpact.look_at(hitposition + hitnormal, Vector3.FORWARD)
		
		var random = RandomNumberGenerator.new()
		random.randomize()
		newimpact.rotate(newimpact.basis.z, random.randf_range(0.0,180.0))
		



func _on_first_person_character_ready():
	print("start event")
