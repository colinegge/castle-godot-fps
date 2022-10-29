class_name WeaponSounds
extends AudioStreamPlayer

@export var firing_sounds : AudioStream
@export var reloading_sounds : AudioStream
@export var empty_sounds : AudioStream

func on_fired(weapon):
	stream = firing_sounds
	play()

func on_reloaded(weapon):
	stream = reloading_sounds
	play()
	
func on_empty():
	stream = empty_sounds
	play()
