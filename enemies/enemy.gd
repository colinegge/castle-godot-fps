extends CharacterMotor
class_name Enemy

signal took_damage
signal died

@export_category("Settings")
@export var aim_speed := 0.05

@export_category("References")
@export var ai : EnemyStateMachine
@export var pathfinding : GDPathfinding
@export var health : Health
@export var damage_zone : Area3D
@export var vfx : EnemyVisualEffects
@export var sfx : SoundEffects
@export var animation_player : AnimationPlayer

@onready var alive := true
var aggro_target : PlayerCharacter:
	get:
		# lazy lookup since enemies can spawn before player
		if not is_instance_valid(aggro_target):
			aggro_target = get_tree().get_first_node_in_group("Player") as PlayerCharacter
		return aggro_target

# Called when the node enters the scene tree for the first time.
func _ready():
	add_to_group("enemies")
	# move after the ai picks a direction this tick
	process_physics_priority = 1

	ai.initialize(self)
	health.health_changed.connect(hit)
	health.health_depleted.connect(die)
	
func hit():
	vfx.on_hit()
	if(alive):
		sfx.on_hit()
	if ai.state is IdleState:
		var chase := ai.get_state_of_type(ChaseState)
		if chase:
			ai.transition_to_state(chase)
		
func attack():
	animation_player.play("Attack1")
	
func _on_animation_attackmethod(_name = null):
	for area in damage_zone.get_overlapping_areas():
		if area is Hitbox and not area.owner.is_in_group("enemies"):
			area.hit(5.0)

func die():
	$Hitbox.queue_free()
	collision_layer = 0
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
