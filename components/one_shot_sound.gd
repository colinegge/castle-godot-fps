extends AudioStreamPlayer3D
class_name OneShotSound

static func play_at(sound: AudioStream, position: Vector3, parent: Node, bus_name := &"SFX") -> OneShotSound:
	var player := OneShotSound.new()
	player.stream = sound
	player.bus = bus_name
	parent.add_child(player)
	player.global_position = position
	player.finished.connect(player.queue_free)
	player.play()
	return player
