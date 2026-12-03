extends Menu
class_name MainMenu

@export var play_button : Button
@export var quit_button : Button

func _ready() -> void:
	super()
	play_button.pressed.connect(Game.start_run)
	quit_button.pressed.connect(Game.quit)
