class_name HitscanWeapon
extends Weapon

@onready var handposition = $"../../Head/Camera/HandPosition"
@onready var aimcast := $"../../Head/Camera/AimCast"
@onready var animator := $AnimationPlayer as AnimationPlayer

signal hit(isenemy,hitposition,hitnormal,collider)

# Called when th e node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
	
func fire():
	
	super()
	
	if aimcast.is_colliding:
		var hitposition = aimcast.get_collision_point()
		var hitnormal = aimcast.get_collision_normal()
		var collider = aimcast.get_collider()
		
		if collider == null:
			return
	
		if collider.has_method("hit"):
			collider.hit(damage)
			hit.emit(true, hitposition, hitnormal, collider)
		else:
			
			hit.emit(false, hitposition, hitnormal, collider)

