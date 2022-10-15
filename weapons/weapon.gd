class_name Weapon
extends Node3D

@export var capacity : int
@export var ammo : int
@export var damage : float

signal fired
signal reloaded

# Called when the node enters the scene tree for the first time.
func _ready():
	pass
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
	
func fire():
	fired.emit()
	get_node("AnimationPlayer").stop()
	get_node("AnimationPlayer").play("fire")

