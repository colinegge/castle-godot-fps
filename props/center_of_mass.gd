extends Node3D
class_name CenterOfMass

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if owner is RigidBody3D:
		owner.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
		owner.center_of_mass = position
