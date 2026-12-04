extends ColorRect
class_name Menu

signal settings_requested

@export var settings_button : Button
@export var pixel_viewport : SubViewport

var menu_manager : MenuManager

func _ready() -> void:
	if settings_button != null:
		settings_button.pressed.connect(settings_requested.emit)
	if pixel_viewport != null:
		visibility_changed.connect(_sync_viewport)
		_sync_viewport()

# Visibility doesn't propagate into a SubViewport - hidden menus would still eat input
func _sync_viewport() -> void:
	var shown := is_visible_in_tree()
	pixel_viewport.gui_disable_input = not shown
	pixel_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS if shown else SubViewport.UPDATE_DISABLED

func show_menu():
	visible = true

func hide_menu():
	visible = false
