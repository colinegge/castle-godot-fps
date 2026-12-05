@icon("res://icons/icon_heart.svg")
extends Node
class_name Health

signal health_depleted
signal health_changed
signal damaged(info: DamageInfo)

@export var start_hp : float = 100

var hp : float
var hitboxes : Array
var invulnerable := false

# Called when the node enters the scene tree for the first time.
func _ready():
	hp = start_hp

	
func take_damage(info: DamageInfo):
	if hp <= 0 or invulnerable:
		return

	hp = maxf(hp - info.amount, 0)
	health_changed.emit()
	damaged.emit(info)
	if hp <= 0:
		health_depleted.emit()

func refill() -> void:
	if hp <= 0:
		return
	hp = start_hp
	health_changed.emit()
