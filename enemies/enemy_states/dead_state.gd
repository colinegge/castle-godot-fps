extends EnemyState

func enter() -> void:
	enemy.alive = false
	enemy.set_direction(Vector3.ZERO)
	enemy.animation_player.play("Die")
	enemy.pathfinding.queue_free()
	enemy.vfx.on_dead()
	enemy.sfx.on_die()
