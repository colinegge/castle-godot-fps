extends GPUParticles3D

@export var flash : Node3D

@onready var frame = 0

# Called when the node enters the scene tree for the first time.
func _ready():
	visible = false
	set_emitting(true)
	for child in find_children("*", "GPUParticles3D"):
		child.emitting = true
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if frame > 0:
		visible = true
	else:
		frame+=1

func set_flash_scale(value: float):
	if flash:
		flash.scale = Vector3.ONE * value

func _on_timer_timeout():
	queue_free()
