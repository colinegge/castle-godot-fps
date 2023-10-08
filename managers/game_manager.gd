extends Node
class_name GameManager

@export var menu_manager : MenuManager
@export var world_manager : WorldManager
@export var player_scene : PackedScene
@export var levels : Array[String]

var current_state : game_state

func _init() -> void:
	Global.game_manager = self
	
func _ready() -> void:
	pause()
	menu_manager.open_menu(menu_manager.main_menu)

func play() -> void:
	current_state = game_state.PLAY
	get_tree().paused = false
	menu_manager.hide_menus()
#	menu_manager.visible = false;
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func pause() -> void:
	current_state = game_state.MENU
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
#	menu_manager.visible = true
	menu_manager.open_menu(menu_manager.pause_menu)

func quit_to_main() -> void:
	menu_manager.open_main_menu()

func quit() -> void:
	get_tree().quit()

enum game_state {
	PLAY,
	MENU
}

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if current_state == game_state.PLAY:
			pause()
