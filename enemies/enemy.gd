extends CharacterBody3D

@export var nav_target := Node3D
@onready var nav_agent := $NavigationAgent3d
@onready var body := $Body
@onready var scene := $".."
@onready var particles := preload("res://effects/Particles_EnemyDed.tscn")

@onready var health := 10
@onready var alive := true

# Called when the node enters the scene tree for the first time.
func _ready():
	add_to_group("enemies")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
	
func _physics_process(delta):
	if not alive:
		return
		
	if nav_target:
		nav_agent.set_target_location(nav_target.global_position)
		if nav_agent.is_target_reachable() and not nav_agent.is_target_reached():
			var next_location = nav_agent.get_next_location()
			var direction = global_position.direction_to(next_location)
			global_position += direction * delta

func hit(damage):
	var material = body.get_active_material(0).duplicate()
	body.set_material_override(material)
	var tween = create_tween()
	tween.tween_property(material,"emission", Color(0,0,0,1),0.2).from(Color(1,0,0,1))
	
	$HitSound.play()
	
	health -= damage
	if health <= 0 && alive:
		die()
		
func die():
	alive = false
	var new_particles = particles.instantiate() as GPUParticles3D
	new_particles.set_position(position + Vector3(0,1.5,0))
	scene.add_child(new_particles)
	
	var gibsfx := $GibSound
	remove_child(gibsfx)
	scene.add_child(gibsfx)
	gibsfx.play()
	queue_free()

