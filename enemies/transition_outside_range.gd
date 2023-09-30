extends EnemyStateTransition
class_name Transition_OutsideRange

@export var range: float = 2.0

func evaluate() -> EnemyState:
	var distance = enemy.global_position.distance_to(enemy.aggro_target.global_position)
	if distance > range:
		return to_state 
	
	return null
			
enum comp {
	inside,
	outside
}
