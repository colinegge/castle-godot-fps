extends Node
class_name AudioManager

@export var encounter_sound : AudioStream
@export var room_cleared_sound : AudioStream

@onready var event_sounds : AudioStreamPlayer = $EventSounds
@onready var music : AudioStreamPlayer = $Music

func _ready() -> void:
	Game.encounter_started.connect(on_encounter_started)
	Game.room_cleared.connect(on_room_cleared)

func play_stinger(sound: AudioStream) -> void:
	if sound == null:
		return
	event_sounds.stream = sound
	event_sounds.play()

func on_encounter_started() -> void:
	play_stinger(encounter_sound)

func on_room_cleared() -> void:
	play_stinger(room_cleared_sound)
