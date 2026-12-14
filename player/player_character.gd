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
@onready var crosshair : Control = $Head/Camera/Crosshair

@export var ascend_acceleration := 4.0
@export var fall_respawn_height := 1.0

var yaw := 0.0
var pitch := 0.0
var move_input := Vector2.ZERO
var camera_offset : Vector3
var ascending := false
var ascend_stop_height := INF
var armed := false
var last_grounded_position : Vector3

func _ready() -> void:
	camera_offset = head.position + camera.position
	last_grounded_position = global_position
	yaw = head.rotation.y
	pitch = camera.rotation.x
	head.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	camera.top_level = true
	update_camera_transform()

	weapon_manager.weapon_changed.connect(_on_weapon_changed)
	weapon_manager.init(aim_position)
	health.damaged.connect(took_damage)
	health.health_depleted.connect(die)
	
	Settings.changed.connect(apply_settings)
	apply_settings()

	Game.player_spawned.emit(self)
	Game.state_changed.connect(_on_game_state_changed)
	if Game.current_state == GameManager.game_state.PLAY:
		arm()

	player_input.input_direction.connect(update_direction)
	player_input.input_look.connect(update_camera)
	player_input.input_try_jump.connect(try_jump)
	player_input.input_try_attack.connect(weapon_manager.try_attack)
	player_input.input_switch_to_weapon.connect(weapon_manager.switch_to_weapon)
	player_input.input_cycle_weapon.connect(weapon_manager.cycle_weapon)
	
func _on_weapon_changed(weapon: Weapon) -> void:
	crosshair.visible = weapon != null and weapon.show_crosshair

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
	if ascending:
		ascend_step(delta)
		return
	set_direction((Basis(Vector3.UP, yaw) * Vector3(move_input.x, 0, move_input.y)).normalized())
	var was_on_floor := is_on_floor()
	var previous_position := global_position
	super(delta)
	if was_on_floor and not is_on_floor():
		last_grounded_position = previous_position

func took_damage(_info: DamageInfo) -> void:
	sound.on_hit()
	
# damage and teleport back to last grounded position
func handle_fall(damage: float) -> void:
	health.take_damage(DamageInfo.new(damage, null, global_position))
	if health.hp <= 0:
		return
	global_position = last_grounded_position + Vector3.UP * fall_respawn_height
	velocity = Vector3.ZERO
	reset_physics_interpolation()

func die() -> void:
	Game.player_died.emit()
	sound.on_die()
	player_died.emit()
	release_control()

func ascend() -> void:
	release_control()
	health.invulnerable = true
	ascending = true
	velocity = Vector3.ZERO
	collision_layer = 0
	collision_mask = 0
	var stop := get_tree().get_first_node_in_group("AscendStop") as Node3D
	if stop:
		ascend_stop_height = stop.global_position.y

func ascend_step(delta: float) -> void:
	var remaining := ascend_stop_height - global_position.y
	if remaining <= 0.01:
		velocity = Vector3.ZERO
		return
	var speed := velocity.y
	var braking := speed * speed / (2.0 * remaining)
	var acceleration := -braking if braking >= ascend_acceleration else ascend_acceleration
	speed = maxf(speed + acceleration * delta, 0.5)
	global_position.y = minf(global_position.y + speed * delta, ascend_stop_height)
	velocity = Vector3(0.0, speed, 0.0)

func release_control() -> void:
	move_input = Vector2.ZERO
	clear_jump_buffer()

	player_input.input_direction.disconnect(update_direction)
	player_input.input_look.disconnect(update_camera)
	player_input.input_try_jump.disconnect(try_jump)
	player_input.input_try_attack.disconnect(weapon_manager.try_attack)
	player_input.input_switch_to_weapon.disconnect(weapon_manager.switch_to_weapon)
	player_input.input_cycle_weapon.disconnect(weapon_manager.cycle_weapon)
	weapon_manager.unequip()

func arm() -> void:
	armed = true
	weapon_manager.equip_default()

func _on_game_state_changed(state: GameManager.game_state) -> void:
	if state == GameManager.game_state.PLAY and not armed:
		arm()
	elif state == GameManager.game_state.VICTORY and not ascending:
		ascend()
