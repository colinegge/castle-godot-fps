extends EnemyState
class_name StaggerState

@export var freeze := false
@export var animation_names : PackedStringArray = ["Hit", "GotHit"]
@export var min_damage := 5.0
@export var cooldown := 1.0
@export var knockback := 3.0

var last_stagger_time := -INF

func can_stagger(info: DamageInfo) -> bool:
	var now := Time.get_ticks_msec() / 1000.0
	return info.amount >= min_damage and now - last_stagger_time >= cooldown

func stagger(info: DamageInfo) -> void:
	last_stagger_time = Time.get_ticks_msec() / 1000.0
	var push := Vector3(info.direction.x, 0, info.direction.z) * knockback
	enemy.add_velocity(push)

func tick(_delta: float) -> void:
	enemy.set_direction(Vector3.ZERO)

func enter() -> void:
	enemy.set_direction(Vector3.ZERO)
	if freeze:
		enemy.velocity = Vector3.ZERO
		enemy.animation_player.pause()
		return
	for animation_name in animation_names:
		if enemy.animation_player.has_animation(animation_name):
			enemy.animation_player.play(animation_name)
			break

func exit() -> void:
	if freeze:
		enemy.animation_player.play()
