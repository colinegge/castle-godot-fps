extends Menu
class_name DeadMenu

@export var play_button : Button
@export var quit_button : Button

func _ready() -> void:
	play_button.pressed.connect(Game.restart)
	quit_button.pressed.connect(Game.quit)
