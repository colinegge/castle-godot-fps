@icon("res://icons/icon_statemachine.svg")
class_name EnemyStateMachine
extends Node

signal transitioned(state_name)

@export var initial_state : EnemyState
@export var any_state : EnemyState

@onready var transitions_dictionary : Dictionary = {}

var enemy : Enemy
var state : EnemyState

func initialize(_enemy : Enemy) -> void:
	enemy = _enemy
	initialize_states()
	state = initial_state
	state.enter()

func _physics_process(delta):
	if state:
		evaluate_transitions(state)
		state.tick(delta)
	#	any_state.tick(delta)

func initialize_states():
	for child in get_children():
		if child is EnemyState:
			child.enemy = enemy
			add_transitions(child)

func add_transitions(_state:EnemyState) -> void:
	if _state.get_child_count() > 0:
		var transitions : Array[EnemyStateTransition]
		for child in _state.get_children():
			if child is EnemyStateTransition:
				child.enemy = enemy
				transitions.append(child)
		
		transitions_dictionary[_state.name] = transitions
	


func transition_to(state_name: String, msg: Dictionary = {}) -> void:
	if not has_node(state_name):
		return
		
	print_debug("transitioned to: " + state.name )
	state.exit()
	state = get_node(state_name) as EnemyState
	state.enter()
	emit_signal("transitioned", state.name)

	
func evaluate_transitions(_state : EnemyState) -> void:
	if transitions_dictionary.has(_state.name):
		for transition in transitions_dictionary[state.name]:
			var to_state = transition.evaluate()
			if to_state:
				transition_to(to_state.name)
	
#	for child in _state.get_children():
#			if child is EnemyStateTransition:
#				var to_state = child.evaluate()
#				if to_state != null:
#					transition_to(to_state.name)
				
