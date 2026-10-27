extends Menu
class_name PauseMenu

@export var play_button : Button
@export var restart_button : Button
@export var quit_button : Button

func _ready() -> void:
	super()
	play_button.pressed.connect(Game.play)
	restart_button.pressed.connect(Game.restart)
	quit_button.pressed.connect(Game.quit)
	
