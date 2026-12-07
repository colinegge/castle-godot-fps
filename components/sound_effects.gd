extends AudioStreamPlayer3D
class_name SoundEffects

@export var hit_sound : AudioStream
@export var hit_volume_db := 0.0
@export var death_sound : AudioStream
@export var attack_sound : AudioStream
@export var yell_sound : AudioStream
@export_range(0.0, 1.0) var yell_chance := 0.3
@export var bark_sound : AudioStream
@export var bark_interval_min := 4.0
@export var bark_interval_max := 12.0
@export var spawn_sound : AudioStream
@export var hit_cooldown := 0.05

var playback : AudioStreamPlaybackPolyphonic
var bark_timer : Timer
var bark_id := -1
var last_hit_time := -INF

func _ready() -> void:
	stream = AudioStreamPolyphonic.new()
	if bark_sound:
		bark_timer = Timer.new()
		bark_timer.one_shot = true
		bark_timer.timeout.connect(on_bark)
		add_child(bark_timer)
		on_bark.call_deferred()

func play_sound(sound: AudioStream, sound_volume_db := 0.0) -> int:
	if sound == null:
		return -1
	if not playing or playback == null:
		play()
		playback = get_stream_playback()
	return playback.play_stream(sound, 0.0, sound_volume_db)

func on_hit() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - last_hit_time < hit_cooldown:
		return
	last_hit_time = now
	play_sound(hit_sound, hit_volume_db)
	if randf() < yell_chance:
		play_sound(yell_sound)

func on_die() -> void:
	if bark_timer:
		bark_timer.stop()
	if playback and bark_id != -1:
		playback.stop_stream(bark_id)
	play_sound(death_sound)

func on_spawn() -> void:
	play_sound(spawn_sound)

func on_attack() -> void:
	play_sound(attack_sound)

func on_bark() -> void:
	bark_id = play_sound(bark_sound)
	bark_timer.start(bark_sound.get_length() + randf_range(bark_interval_min, bark_interval_max))
