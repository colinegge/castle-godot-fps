extends CharacterBody3D
class_name Enemy

signal took_damage
signal died

#@export_category("Settings")
@export var melee_attack_distance : float = 8.0
@export var ranged_attack_distance : float = 2.0
@export var turn_speed := 0.1
@export var aim_speed := 0.05

@export_category("References")
@export var ai : EnemyStateMachine
@export var pathfinding : GDPathfinding
@export var character_velocity : GDCharacterVelocity
@export var health : Health
@export var attack_zone : Area3D
@export var vfx : EnemyVisualEffects
@export var sfx : EnemySoundEffects
@export var animation_player : AnimationPlayer

@onready var alive := true
@onready var aggro_target : PlayerCharacter


# Called when the node enters the scene tree for the first time.
func _ready():
	add_to_group("enemies")
	aggro_target = get_tree().get_first_node_in_group("player")
	
	ai.initialize(self)
	health.health_changed.connect(hit)
	health.health_depleted.connect(die)
	
func hit():
	vfx.on_hit()
	if(alive):
		sfx.on_hit()
		
func attack():
	animation_player.play("Attack1")
	
func _on_animation_attackmethod(_name):
	for area in attack_zone.get_overlapping_areas():
		if area is Hitbox:
			area.hit(5.0)


func die():
	alive = false
	ai.transition_to("Dead")
	health.health_depleted.disconnect(die)
	
func aim_towards(point: Vector3, delta:float):
	var l_point = to_local(point)
	l_point.y = 0.0
	var turn_dir = sign(l_point.x)
	var turn_amount = deg_to_rad(aim_speed * delta)
	var angle = Vector3.FORWARD.angle_to(l_point)
	
	if angle < turn_amount:
		turn_amount = angle
	
	rotate_object_local(Vector3.UP, - turn_amount*turn_dir)
	
func rotate_towards_velocity(_delta):
	rotate_towards(transform.origin + velocity, _delta, turn_speed)

#i don't know how this works yet
func rotate_towards(_target : Vector3, _delta, _speed):
	var global_pos = global_transform.origin
	var wtransform = global_transform.looking_at(Vector3(_target.x,global_pos.y,_target.z),Vector3(0,1,0))
	var wrotation = Quaternion(global_transform.basis).slerp(Quaternion(wtransform.basis), _speed)
	global_transform = Transform3D(Basis(wrotation), global_transform.origin)
