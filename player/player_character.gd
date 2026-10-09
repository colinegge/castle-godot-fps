extends CharacterMotor
class_name PlayerCharacter

signal player_died

@onready var health: Health = $Health
@onready var player_input : PlayerInput = $PlayerInput
@onready var weapon_manager : WeaponManager = $WeaponManager
@onready var sound : EnemySoundEffects = $SoundEffects

#transforms
@onready var head := $Head
@onready var camera := $Head/Camera
@onready var aim_position := $Head/Camera/FirePoint

func _ready() -> void:
	weapon_manager.init(aim_position)
	health.health_changed.connect(took_damage)
	health.health_depleted.connect(die)
	
	Game.player = self

	player_input.input_direction.connect(update_direction)
	player_input.input_look.connect(update_camera)
	player_input.input_try_jump.connect(try_jump)
	player_input.input_try_attack.connect(weapon_manager.try_attack)
	player_input.input_switch_to_weapon.connect(weapon_manager.switch_to_weapon)
	
func update_direction(input_dir : Vector2) -> void:	
	var new_direction = (head.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	set_direction(new_direction)
	
func update_camera(motion : Vector2) -> void:
	print("update camera")
	head.rotate_y(-motion.x * player_input.mouse_sensitivity * .0001)
	camera.rotate_x(-motion.y * player_input.mouse_sensitivity * .0001)
	camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-90), deg_to_rad(90))

func took_damage() -> void:
	sound.on_hit()
	
func die() -> void:
	Game.on_player_died()
	sound.on_die()
	player_died.emit()
	
	player_input.input_direction.disconnect(update_direction)
	player_input.input_look.disconnect(update_camera)
	player_input.input_try_jump.disconnect(try_jump)
	player_input.input_try_attack.disconnect(weapon_manager.try_attack)
	player_input.input_switch_to_weapon.disconnect(weapon_manager.switch_to_weapon)
