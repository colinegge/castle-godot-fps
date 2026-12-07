extends Control
class_name HealthBar

@export var health : Health
@export var bar : ProgressBar

func _ready() -> void:
	bar.max_value = health.start_hp
	health.health_changed.connect(_update)
	_update.call_deferred()
	Game.state_changed.connect(_on_game_state_changed)
	_on_game_state_changed(Game.current_state)

func _on_game_state_changed(state: GameManager.game_state) -> void:
	visible = state == GameManager.game_state.PLAY

func _update() -> void:
	bar.value = health.hp
