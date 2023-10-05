extends CharacterMotor
class_name PlayerCharacter

@export var health : Health
@export var mouse_sensitivity := 50

#references
@onready var head := $Head
@onready var camera := $Head/Camera
@onready var aim_position := $Head/Camera/FirePoint

@onready var weapon_manager := $WeaponManager as WeaponManager
@onready var sound := $PlayerSound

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

func _ready():
	weapon_manager.init(aim_position)
	health.health_changed.connect(took_damage)
	health.health_depleted.connect(die)

func took_damage():
	$SoundEffects.on_hit()
	print_debug("you got hit!")
	
func die():
	$SoundEffects.on_die()
	print_debug("you died :(")

func _unhandled_input(event):
	if event is InputEventMouseButton:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	elif event.is_action_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		
	if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion:
			head.rotate_y(-event.relative.x * mouse_sensitivity * .0001)
			camera.rotate_x(-event.relative.y * mouse_sensitivity * .0001)
			camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-90), deg_to_rad(90))
	
	# Get the input direction and handle the movement/deceleration.
	var input_dir = Input.get_vector("left", "right", "forward", "back")
	var new_direction = (head.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	set_direction(new_direction)
	
	if event is InputEventKey and event.pressed:
		if event.keycode in hotkeys:
			weapon_manager.switch_to_weapon(hotkeys[event.keycode])

		if event.is_action_pressed("jump"):
			try_jump()
			
func _process(delta):
	weapon_manager.attack(Input.is_action_just_pressed("fire"), Input.is_action_pressed("fire"))
