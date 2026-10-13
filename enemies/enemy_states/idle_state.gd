extends EnemyState
class_name IdleState

func tick(_delta: float) -> void:
	pass

func enter() -> void:
	enemy.set_direction(Vector3.ZERO)
	enemy.animation_player.play("Idle")

func exit() -> void:
	pass
