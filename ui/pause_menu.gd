extends ColorRect

@export var animator: AnimationPlayer
@export var play_button: Button
@export var quit_button: Button

func _ready() -> void:
	play_button.pressed.connect(unpause)
	quit_button.pressed.connect(get_tree().quit)

func pause():
	animator.play("ShowMenu")
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func unpause():
	animator.play("HideMenu")
	get_tree().paused = false;
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
