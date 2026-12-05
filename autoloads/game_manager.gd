extends Node
class_name GameManager

signal state_changed(state: game_state)
signal player_spawned(player: PlayerCharacter)
signal player_died
signal dungeon_cleared
signal encounter_started
signal exits_opened
signal run_started
signal boss_room_entered
signal boss_fight_started

@export var levels : Array[String]
@export var start_immediately : bool = true

var current_state : game_state
var dungeon_seed := 0
var requested_seed := 0

func _ready() -> void:
	player_died.connect(_on_player_died)
	dungeon_cleared.connect(_on_dungeon_cleared)
	if start_immediately:
		start_run()
	else:
		quit_to_main()

func set_state(state: game_state) -> void:
	current_state = state
	state_changed.emit(state)

func play() -> void:
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	set_state(game_state.PLAY)

func start_run() -> void:
	play()
	run_started.emit()

func pause() -> void:
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	set_state(game_state.PAUSED)

func _on_player_died() -> void:
	if current_state != game_state.PLAY:
		return
	Engine.time_scale = 0.1
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	set_state(game_state.DEAD)

func _on_dungeon_cleared() -> void:
	if current_state != game_state.PLAY:
		return
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	set_state(game_state.VICTORY)

func restart(next_seed := 0) -> void:
	requested_seed = next_seed
	Engine.time_scale = 1
	get_tree().paused = false
	get_tree().reload_current_scene()
	start_run()

func replay() -> void:
	restart(dungeon_seed)

func new_dungeon() -> void:
	restart()

func quit_to_main() -> void:
	set_state(game_state.MAIN_MENU)

func quit() -> void:
	get_tree().quit()

enum game_state {
	PLAY,
	MAIN_MENU,
	PAUSED,
	DEAD,
	LOADING,
	VICTORY
}

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if current_state == game_state.PLAY:
			pause()
