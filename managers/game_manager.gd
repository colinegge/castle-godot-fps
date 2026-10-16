extends Node
class_name GameManager

signal state_changed(state: game_state)
signal player_spawned(player: PlayerCharacter)
signal player_died

@export var levels : Array[String]
@export var start_immediately : bool = true

var current_state : game_state

func _ready() -> void:
	player_died.connect(_on_player_died)
	if start_immediately:
		play()
	else:
		quit_to_main()

func set_state(state: game_state) -> void:
	current_state = state
	state_changed.emit(state)

func play() -> void:
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	set_state(game_state.PLAY)

func pause() -> void:
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	set_state(game_state.PAUSED)

func _on_player_died() -> void:
	Engine.time_scale = 0.1
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	set_state(game_state.DEAD)

func restart():
	Engine.time_scale = 1
	get_tree().paused = false
	get_tree().reload_current_scene()
	play()

func quit_to_main() -> void:
	set_state(game_state.MAIN_MENU)

func quit() -> void:
	get_tree().quit()

enum game_state {
	PLAY,
	MAIN_MENU,
	PAUSED,
	DEAD,
	LOADING
}

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if current_state == game_state.PLAY:
			pause()
