extends EnemyState
class_name IdleState

func tick(_delta: float) -> void:
	pass

func enter() -> void:
	enemy.character_velocity.decelerate();
	enemy.animation_player.play("Idle")

func exit() -> void:
	pass
