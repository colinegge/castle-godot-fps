extends Menu
class_name PauseMenu

@export var play_button : Button
@export var quit_button : Button

func _ready() -> void:
	play_button.pressed.connect(Global.game_manager.play)
	quit_button.pressed.connect(Global.game_manager.quit_to_main)
