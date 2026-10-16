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
	enemy.set_direction(Vector3.ZERO)
	
	enemy.aim_towards(enemy.aggro_target.global_position, _delta)
	
	if attack_timer.is_stopped() and check_if_facing(enemy.aggro_target.global_position):
		attack()

func check_if_facing(target: Vector3) -> bool:
	var to_target := target - enemy.global_position
	to_target.y = 0
	var facing := -enemy.global_basis.z
	facing.y = 0
	return facing.angle_to(to_target) <= deg_to_rad(aim_threshold)

func exit() -> void:
	attack_timer.stop()

func attack():
	enemy.animation_player.play("Attack1")
	attack_timer.start()
