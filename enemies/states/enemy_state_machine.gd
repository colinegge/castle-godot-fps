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
	enter_state(state)

func _physics_process(delta):
	if state:
		state.lock_time = maxf(state.lock_time - delta, 0.0)
		if state.can_exit():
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
	transition_to_state(get_node(state_name) as EnemyState)

func transition_to_state(new_state: EnemyState) -> void:
	state.lock_time = 0.0
	state.exit()
	state = new_state
	enter_state(state)
	transitioned.emit(state.name)

func enter_state(_state: EnemyState) -> void:
	for transition in transitions_dictionary.get(_state.name, []):
		transition.on_state_enter()
	_state.enter()

func get_state_of_type(type: Variant) -> EnemyState:
	for child in get_children():
		if is_instance_of(child, type):
			return child
	return null

func evaluate_transitions(_state : EnemyState) -> void:
	for transition in transitions_dictionary.get(_state.name, []):
		var to_state : EnemyState = transition.evaluate()
		if to_state:
			transition_to_state(to_state)
			return
