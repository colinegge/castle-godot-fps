extends CharacterMotor
class_name Enemy

signal took_damage
signal died
signal spawned(child: Enemy)

@export_category("Settings")
## degrees per second
@export var aim_speed := 100.0
@export var attack_damage := 5.0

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
	health.damaged.connect(hit)
	health.health_depleted.connect(die)
	var hitbox := $Hitbox as Hitbox
	hitbox.friendly_group = &"enemies"
	hitbox.friendly_hit.connect(react_to_hit)

func face_player() -> void:
	if aggro_target == null:
		return
	var target := aggro_target.global_position
	target.y = global_position.y
	if global_position.distance_squared_to(target) > 0.0001:
		look_at(target, Vector3.UP)
	reset_physics_interpolation()

func hit(info: DamageInfo):
	vfx.on_hit()
	if(alive):
		sfx.on_hit()
	if not alive or health.hp <= 0:
		return
	react_to_hit(info)

func react_to_hit(info: DamageInfo):
	if not alive:
		return
	var stagger := ai.get_state_of_type(StaggerState) as StaggerState
	if stagger and stagger.can_stagger(info):
		stagger.stagger(info)
		ai.transition_to_state(stagger)
	elif ai.state is IdleState:
		var chase := ai.get_state_of_type(ChaseState)
		if chase:
			ai.transition_to_state(chase)
		
func attack():
	animation_player.play("Attack1")
	
func _on_animation_attackmethod(_name = null):
	sfx.on_attack()
	for area in damage_zone.get_overlapping_areas():
		if area is Hitbox and not area.owner.is_in_group("enemies"):
			var direction := global_position.direction_to(area.global_position)
			area.hit(DamageInfo.new(attack_damage, self, area.global_position, direction, DamageInfo.Type.MELEE))

func die():
	$Hitbox.queue_free()
	collision_layer = 0
	alive = false
	ai.transition_to("Dead")
	health.health_depleted.disconnect(die)
	died.emit()
	
func aim_towards(point: Vector3, delta:float):
	var l_point = to_local(point)
	l_point.y = 0.0
	var turn_dir = sign(l_point.x)
	var turn_amount = deg_to_rad(aim_speed * delta)
	var angle = Vector3.FORWARD.angle_to(l_point)
	
	if angle < turn_amount:
		turn_amount = angle
	
	rotate_object_local(Vector3.UP, - turn_amount*turn_dir)
