extends EnemyState

@export var attack_frequency : float = 1.0

var cooldown := 0.0

func tick(_delta: float) -> void:
	enemy.set_direction(Vector3.ZERO)
	enemy.rotate_towards(enemy.aggro_target.global_position, _delta, enemy.turn_speed)
	if lock_time > 0.0:
		return
	cooldown -= _delta
	if cooldown <= 0.0:
		attack()

func enter() -> void:
	attack()

func attack():
	play_locked("Attack")
	cooldown = attack_frequency
