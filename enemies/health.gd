@icon("res://icons/icon_heart.svg")
extends Node
class_name Health

signal health_depleted
signal health_changed

@export var start_hp : float = 100

var hp : float
var hitboxes : Array

# Called when the node enters the scene tree for the first time.
func _ready():
	hp = start_hp

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
	
func take_damage(damage):
	if hp <= 0:
		return

	hp = maxf(hp - damage, 0)
	health_changed.emit()
	if hp <= 0:
		health_depleted.emit()

