extends Control
class_name MenuManager

@export var main_menu : Menu
@export var pause_menu : Menu
@export var dead_menu : Menu

var menus : Array[Menu]
var active_menu : Menu
var game_manager : GameManager

func _ready() -> void:
	game_manager = owner as GameManager
	menus = [main_menu,pause_menu,dead_menu]
		
	hide_all_menus()

func open_main_menu() -> void:
	open_menu(main_menu)

func open_pause_menu() -> void:
	open_menu(pause_menu)
	
func open_dead_menu() -> void:
	open_menu(dead_menu)

func open_menu(menu : Menu) -> void:
	if active_menu != null:
		active_menu.hide_menu()
	active_menu = menu
	active_menu.show_menu()
	
func hide_menus() : 
	active_menu.hide_menu()
	
func hide_all_menus():
	for menu in menus:
		menu.hide_menu()
