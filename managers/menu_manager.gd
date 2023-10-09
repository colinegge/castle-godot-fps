extends Control
class_name MenuManager

@export var main_menu : Menu
@export var pause_menu : Menu
@export var dead_menu : Menu

@onready var menus := [main_menu, pause_menu, dead_menu]

var active_menu : Menu

func open_menu(menu : Menu) -> void:
	if active_menu != null:
		active_menu.hide_menu()
	active_menu = menu
	active_menu.show_menu()
	
func hide_menus() : 
	for menu in menus:
		menu.hide_menu()
		
	active_menu = null
	
