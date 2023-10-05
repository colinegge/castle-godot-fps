@icon("res://icons/icon_transition.svg")
extends Node
class_name  EnemyStateTransition

@export var to_state : EnemyState
var enemy := Enemy

func evaluate() -> EnemyState:
	return null
