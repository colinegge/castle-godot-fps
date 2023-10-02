extends EnemyState

@export var attack_frequency : float = 1.0
@export var attack_range : float = 2.5
var attack_timer : Timer

func _ready():
	attack_timer = Timer.new()
	attack_timer.timeout.connect(attack)
	attack_timer.wait_time = attack_frequency
	attack_timer.one_shot = true
	add_child(attack_timer)

func tick(_delta: float) -> void:
	enemy.character_velocity.decelerate()
	enemy.rotate_towards(enemy.aggro_target.global_position, _delta)
	
func enter() -> void:
	attack()
	
func exit() -> void:
	attack_timer.stop()

func attack():
	enemy.animation_player.play("Attack1")
	attack_timer.start()
	
