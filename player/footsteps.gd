extends AudioStreamPlayer
class_name Footsteps

@export var body : CharacterMotor
@export var step_frequency := 4.0
@export var min_speed := 1.0
@export var step_on_landing := true

var phase := 0.0
var was_on_floor := true

func _physics_process(delta: float) -> void:
	if body == null or stream == null:
		return

	var on_floor := body.is_on_floor()
	if on_floor and not was_on_floor and step_on_landing:
		play()
		phase = 0.0
	was_on_floor = on_floor
	if not on_floor:
		return

	var speed := Vector2(body.velocity.x, body.velocity.z).length()
	if speed < min_speed:
		phase = 0.5
		return

	phase += step_frequency * speed / body.move_speed * delta
	if phase >= 1.0:
		phase -= 1.0
		play()
