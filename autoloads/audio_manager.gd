extends Node
class_name AudioManager

@export var encounter_sound : AudioStream
@export var exits_opened_sound : AudioStream

@onready var event_sounds : AudioStreamPlayer = $EventSounds
@onready var music : AudioStreamPlayer = $Music

func _ready() -> void:
	Game.encounter_started.connect(on_encounter_started)
	Game.exits_opened.connect(on_exits_opened)
	Game.run_started.connect(on_exits_opened)

func play_stinger(sound: AudioStream) -> void:
	if sound == null:
		return
	event_sounds.stream = sound
	event_sounds.play()

func on_encounter_started() -> void:
	play_stinger(encounter_sound)

func on_exits_opened() -> void:
	play_stinger(exits_opened_sound)
