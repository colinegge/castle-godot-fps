class_name WeaponSoundHandler
extends AudioStreamPlayer

@export var firing_sounds : AudioStream
@export var reloading_sounds : AudioStream

func _on_weapon_fired():
	stream = firing_sounds
	play()
