extends EnemyState

func tick(_delta: float) -> void:
		enemy.nav_agent.target_position = enemy.aggro_target.global_position
		if enemy.nav_agent.is_target_reachable() and not enemy.nav_agent.is_target_reached():
			var next_location = enemy.nav_agent.get_next_path_position()
			var dir = enemy.global_position.direction_to(next_location)

			enemy.set_direction(dir)
		
		enemy.rotate_towards_velocity(_delta)

func enter() -> void:
	enemy.animation_player.play("Run")

func exit() -> void:
	pass

