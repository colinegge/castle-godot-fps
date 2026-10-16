extends EnemyStateTransition
class_name Transition_HasTarget

func evaluate() -> EnemyState:
	if(enemy.aggro_target):
		return to_state
	else:
		return null
