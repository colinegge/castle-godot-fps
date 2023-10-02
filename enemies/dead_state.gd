extends EnemyState

func enter() -> void:
	enemy.alive = false
	enemy.character_velocity.decelerate()
	enemy.animation_player.play("Die")
	enemy.pathfinding.queue_free()
	$"../../CollisionShape".queue_free()
	enemy.vfx.on_dead()
	enemy.sfx.on_die()
