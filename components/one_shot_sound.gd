extends AudioStreamPlayer3D
class_name OneShotSound

static func play_at(sound: AudioStream, position: Vector3, parent: Node, sound_volume_db := 0.0, bus_name := &"SFX") -> OneShotSound:
	var player := OneShotSound.new()
	player.stream = sound
	player.bus = bus_name
	player.volume_db = sound_volume_db
	player.max_db = maxf(player.max_db, sound_volume_db)
	parent.add_child(player)
	player.global_position = position
	player.finished.connect(player.queue_free)
	player.play()
	return player
