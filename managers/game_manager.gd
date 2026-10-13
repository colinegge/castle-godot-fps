extends Node
class_name GameManager

@export var menu_manager : MenuManager
@export var levels : Array[String]
@export var start_immediately : bool = true

var current_state : game_state
var player : PlayerCharacter

var paused : bool = false

func _ready() -> void:
	if start_immediately:
		play()
	else:
		quit_to_main()
	
func play() -> void:
	current_state = game_state.PLAY
	get_tree().paused = false
	menu_manager.hide_menus()
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func pause() -> void:
	current_state = game_state.MENU
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	menu_manager.open_menu(menu_manager.pause_menu)
	
func on_player_died():
	current_state = game_state.MENU
	Engine.time_scale = 0.1
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	menu_manager.open_menu(menu_manager.dead_menu)

func restart():
	Engine.time_scale = 1
	get_tree().paused = false
	get_tree().reload_current_scene()
	play()

func quit_to_main() -> void:
	current_state = game_state.MENU
	menu_manager.open_menu(menu_manager.main_menu)

func quit() -> void:
	get_tree().quit()

enum game_state {
	PLAY,
	MENU,
	LOADING
}

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if current_state == game_state.PLAY:
			pause()
