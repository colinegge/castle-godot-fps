extends EnemyState

@export var attack_frequency : float = 1.0
@export var aim_threshold : float = 10.0

var attack_timer : Timer

var animating : bool = false

func _ready():
	attack_timer = Timer.new()
	attack_timer.wait_time = attack_frequency
	attack_timer.one_shot = true
	add_child(attack_timer)

func tick(_delta: float) -> void:
	enemy.character_velocity.decelerate()
	
	enemy.aim_towards(enemy.aggro_target.global_position, _delta)
	
	if attack_timer.is_stopped():
		attack()

func check_if_facing(target) -> bool:
	var facing_dir = -enemy.global_transform.basis.z
	var my_pos = enemy.global_transform.origin

	if abs(my_pos.direction_to(target).x - facing_dir.x) < deg_to_rad(aim_threshold):
		return true
	else: 
		return false

func exit() -> void:
	attack_timer.stop()

func attack():
	enemy.animation_player.play("Attack1")
	attack_timer.start()
