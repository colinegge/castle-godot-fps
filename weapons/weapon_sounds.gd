class_name WeaponSounds
extends AudioStreamPlayer

@export var firing_sounds : AudioStream

func on_fired(weapon):
	stream = firing_sounds
	play()
