extends Menu
class_name EndMenu

@export var replay_button : Button
@export var play_button : Button
@export var quit_button : Button
@export var seed_label : Label

func _ready() -> void:
	super()
	replay_button.pressed.connect(Game.replay)
	play_button.pressed.connect(Game.new_dungeon)
	quit_button.pressed.connect(Game.quit)

func show_menu() -> void:
	seed_label.text = "SEED %d" % Game.dungeon_seed
	super()
