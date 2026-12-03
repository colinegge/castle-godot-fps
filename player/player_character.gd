extends CharacterMotor
class_name PlayerCharacter

signal player_died

@onready var health: Health = $Health
@onready var player_input : PlayerInput = $PlayerInput
@onready var weapon_manager : WeaponManager = $WeaponManager
@onready var sound : SoundEffects = $SoundEffects

#transforms
@onready var head := $Head
@onready var camera := $Head/Camera
@onready var aim_position := $Head/Camera/FirePoint
@onready var weapon_viewport : SubViewport = $Head/Camera/SubViewportContainer/WeaponViewport
@onready var palette_overlay : ColorRect = $Head/Camera/CanvasLayer/ColorRect

var yaw := 0.0
var pitch := 0.0
var move_input := Vector2.ZERO
var camera_offset : Vector3

func _ready() -> void:
	camera_offset = head.position + camera.position
	yaw = head.rotation.y
	pitch = camera.rotation.x
	head.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	camera.top_level = true
	update_camera_transform()

	weapon_manager.init(aim_position)
	health.health_changed.connect(took_damage)
	health.health_depleted.connect(die)
	
	Settings.changed.connect(apply_settings)
	apply_settings()

	Game.player_spawned.emit(self)

	player_input.input_direction.connect(update_direction)
	player_input.input_look.connect(update_camera)
	player_input.input_try_jump.connect(try_jump)
	player_input.input_try_attack.connect(weapon_manager.try_attack)
	player_input.input_switch_to_weapon.connect(weapon_manager.switch_to_weapon)
	player_input.input_cycle_weapon.connect(weapon_manager.cycle_weapon)
	
func update_direction(input_dir : Vector2) -> void:
	move_input = input_dir

func update_camera(motion : Vector2) -> void:
	var radians_per_pixel := deg_to_rad(Settings.mouse_sensitivity)
	yaw -= motion.x * radians_per_pixel
	pitch = clamp(pitch - motion.y * radians_per_pixel, deg_to_rad(-89), deg_to_rad(89))
	head.rotation.y = yaw

func apply_settings() -> void:
	palette_overlay.visible = Settings.quantize
	Settings.apply_resolution(weapon_viewport)

func update_camera_transform() -> void:
	var origin := get_global_transform_interpolated() * camera_offset
	camera.global_transform = Transform3D(Basis.from_euler(Vector3(pitch, yaw, 0)), origin)

func _process(_delta: float) -> void:
	update_camera_transform()

func _physics_process(delta: float) -> void:
	set_direction((Basis(Vector3.UP, yaw) * Vector3(move_input.x, 0, move_input.y)).normalized())
	super(delta)

func took_damage() -> void:
	sound.on_hit()
	
func die() -> void:
	Game.player_died.emit()
	sound.on_die()
	player_died.emit()
	move_input = Vector2.ZERO
	clear_jump_buffer()

	player_input.input_direction.disconnect(update_direction)
	player_input.input_look.disconnect(update_camera)
	player_input.input_try_jump.disconnect(try_jump)
	player_input.input_try_attack.disconnect(weapon_manager.try_attack)
	player_input.input_switch_to_weapon.disconnect(weapon_manager.switch_to_weapon)
	player_input.input_cycle_weapon.disconnect(weapon_manager.cycle_weapon)
	weapon_manager.unequip()
