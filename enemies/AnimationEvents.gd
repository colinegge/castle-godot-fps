extends Node

signal animation_event_attack

func on_attack_method():
	animation_event_attack.emit()
