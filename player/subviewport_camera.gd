extends Camera3D

@onready var camera = $"../../.."
# Called when the node enters the scene tree for the first time.
func _ready():
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	global_transform = camera.global_transform
