extends ColorRect
class_name Menu

signal settings_requested

@export var settings_button : Button

var menu_manager : MenuManager

func _ready() -> void:
	if settings_button != null:
		settings_button.pressed.connect(settings_requested.emit)

func show_menu():
	visible = true

func hide_menu():
	visible = false
