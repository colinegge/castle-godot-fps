extends Node
class_name AudioManager

@export var encounter_sound : AudioStream
@export var exits_opened_sound : AudioStream

@export var menu_music : AudioStream
@export var gameplay_music : AudioStream
@export var boss_room_music : AudioStream
@export var boss_fight_music : AudioStream
@export var victory_music : AudioStream
@export var death_music : AudioStream
@export var fade_out_time := 0.3
@export var fade_in_time := 0.6

@onready var event_sounds : AudioStreamPlayer = $EventSounds
@onready var music : AudioStreamPlayer = $Music
@onready var jingle : AudioStreamPlayer = $Jingle

var music_volume := 1.0
var music_tween : Tween

func _ready() -> void:
	music_volume = music.volume_linear
	Game.encounter_started.connect(on_encounter_started)
	Game.exits_opened.connect(on_exits_opened)
	Game.run_started.connect(on_exits_opened)
	Game.run_started.connect(play_music.bind(gameplay_music))
	Game.run_started.connect(jingle.stop)
	Game.boss_room_entered.connect(play_music.bind(boss_room_music))
	Game.boss_fight_started.connect(play_music.bind(boss_fight_music))
	Game.state_changed.connect(on_state_changed)
	on_state_changed(Game.current_state)

func play_impact(sound: AudioStream) -> void:
	if sound == null:
		return
	event_sounds.stream = sound
	event_sounds.play()

func play_music(stream: AudioStream) -> void:
	if stream == music.stream and music.playing:
		return
	if music_tween:
		music_tween.kill()
	music_tween = create_tween().set_ignore_time_scale()
	if music.playing:
		music_tween.tween_property(music, "volume_linear", 0.0, fade_out_time)
	music_tween.tween_callback(start_music.bind(stream))
	music_tween.tween_property(music, "volume_linear", music_volume, fade_in_time)

func start_music(stream: AudioStream) -> void:
	music.volume_linear = 0.0
	music.stream = stream
	if stream:
		music.play()
	else:
		music.stop()

func on_state_changed(state: GameManager.game_state) -> void:
	match state:
		GameManager.game_state.MAIN_MENU:
			play_music(menu_music)
		GameManager.game_state.PLAY:
			if music.stream == null:
				play_music(gameplay_music)
		GameManager.game_state.DEAD:
			play_music_onshot(death_music)
		GameManager.game_state.VICTORY:
			play_music_onshot(victory_music)

func play_music_onshot(stream: AudioStream) -> void:
	play_music(menu_music)
	jingle.stream = stream
	jingle.play()

func on_encounter_started() -> void:
	play_impact(encounter_sound)

func on_exits_opened() -> void:
	play_impact(exits_opened_sound)
