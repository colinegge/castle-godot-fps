@tool
extends Camera3D

@onready var camera : Camera3D = $"../../.."

func _ready():
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func _process(_delta):
	if camera == null:
		return
	global_transform = camera.global_transform
