extends EnemyState

func tick(_delta: float) -> void:
	enemy.pathfinding.set_target_position(enemy.aggro_target.global_position)
	enemy.pathfinding.follow_path()
	enemy.character_velocity.move_body(enemy)
	
	enemy.rotate_towards_velocity(_delta)

func enter() -> void:
	enemy.animation_player.play("Run")

func exit() -> void:
	pass

