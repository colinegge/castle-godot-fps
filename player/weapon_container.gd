extends Node3D

@export var speed = 12

@onready var handposition = $"../Head/Camera/HandPosition"

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta):
	global_position = global_position.lerp(handposition.global_position,speed*delta)
	global_rotation = handposition.global_rotation
