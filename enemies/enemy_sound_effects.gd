extends AudioStreamPlayer
class_name EnemySoundEffects

@export var hit_sound : AudioStream
@export var death_sound : AudioStream
@export var yell_sound : AudioStream

func on_hit():
	stream = hit_sound
	play()
	print_debug("sound hit")
	
func on_die():
	stream = death_sound
	play()
