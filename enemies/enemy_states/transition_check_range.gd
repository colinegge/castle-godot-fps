extends EnemyStateTransition
class_name TransitionCheckRange

@export var comparison : comp = comp.inside
@export var range : float = 2.0

func evaluate() -> EnemyState:
	var distance = enemy.global_position.distance_to(enemy.aggro_target.global_position)
	
	if comparison == comp.inside && distance < range:
		return to_state 
	elif comparison == comp.outside && distance > range:
		return to_state
	
	return null
			
enum comp {
	inside,
	outside
}
