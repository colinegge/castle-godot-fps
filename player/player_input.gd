extends Node
class_name PlayerInput

signal input_direction(direction : Vector2)
signal input_look(motion : Vector2)
signal input_try_jump
signal input_try_attack
signal input_switch_to_weapon(weapon_index : int)
signal input_cycle_weapon(direction : int)

## degrees per pixel
@export_range(0.01, 1.0, 0.005) var mouse_sensitivity : float = 0.115

var hotkeys = {
	KEY_1: 0,
	KEY_2: 1,
	KEY_3: 2,
	KEY_4: 3,
	KEY_5: 4,
	KEY_6: 5,
	KEY_7: 6,
	KEY_8: 7,
	KEY_9: 8,
	KEY_0: 9,
}

func _unhandled_input(event) -> void:
	if Game.current_state != GameManager.game_state.PLAY:
		return
		
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		input_look.emit(event.relative)

	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			input_cycle_weapon.emit(1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			input_cycle_weapon.emit(-1)
	
	if event is InputEventKey and event.pressed:
		if event.keycode in hotkeys:
			input_switch_to_weapon.emit(hotkeys[event.keycode])

		if event.is_action_pressed("jump"):
			input_try_jump.emit()

func _physics_process(_delta) -> void:
	if Game.current_state != GameManager.game_state.PLAY:
		input_direction.emit(Vector2.ZERO)
		return

	input_direction.emit(Input.get_vector("left", "right", "forward", "back"))
	input_try_attack.emit(Input.is_action_just_pressed("fire"), Input.is_action_pressed("fire"))
