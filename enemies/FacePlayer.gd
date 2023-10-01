extends EnemyState
class_name FacePlayer

func tick(_delta: float) -> void:
	enemy.rotate_towards(enemy.aggro_target.global_position, _delta)
