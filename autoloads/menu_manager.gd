extends Control
class_name MenuManager

@export var main_menu : Menu
@export var pause_menu : Menu
@export var dead_menu : Menu
@export var victory_menu : Menu
@export var settings_menu : SettingsMenu

@onready var menus := [main_menu, pause_menu, dead_menu, victory_menu, settings_menu]

var active_menu : Menu
var settings_return_menu : Menu

func _ready() -> void:
	Game.state_changed.connect(_on_game_state_changed)
	main_menu.settings_requested.connect(open_settings)
	pause_menu.settings_requested.connect(open_settings)
	settings_menu.closed.connect(_on_settings_closed)
	_on_game_state_changed(Game.current_state)

func _on_game_state_changed(state: GameManager.game_state) -> void:
	match state:
		GameManager.game_state.MAIN_MENU:
			open_menu(main_menu)
		GameManager.game_state.PAUSED:
			open_menu(pause_menu)
		GameManager.game_state.DEAD:
			open_menu(dead_menu)
		GameManager.game_state.VICTORY:
			open_menu(victory_menu)
		_:
			hide_menus()

func open_menu(menu : Menu) -> void:
	if active_menu != null:
		active_menu.hide_menu()
	active_menu = menu
	active_menu.show_menu()

func open_settings() -> void:
	settings_return_menu = active_menu
	open_menu(settings_menu)

func _on_settings_closed() -> void:
	if active_menu == settings_menu:
		open_menu(settings_return_menu)

func hide_menus() :
	for menu in menus:
		menu.hide_menu()

	active_menu = null
