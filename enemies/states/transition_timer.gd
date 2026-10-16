extends EnemyStateTransition
class_name TransitionTimeout

@export var time : float = 5.0
var time_elapsed := 0.0

func on_state_enter() -> void:
	time_elapsed = 0.0

func evaluate() -> EnemyState:
	time_elapsed += get_physics_process_delta_time()
	if(time_elapsed > time):
		time_elapsed = 0
		return to_state
	
	return null
