extends CharacterMotor
class_name Enemy

signal took_damage
signal died

@export var melee_attack_distance : float = 8.0
@export var ranged_attack_distance : float = 2.0

@export var ai : EnemyStateMachine
@export var nav_agent : NavigationAgent3D
@export var health : Health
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

func die():
	alive = false
	ai.transition_to("Dead")
	health.health_depleted.disconnect(die)
