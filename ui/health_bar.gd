extends Control
class_name HealthBar

@export var health : Health
@export var bar : ProgressBar

func _ready() -> void:
	bar.max_value = health.start_hp
	health.health_changed.connect(_update)
	_update.call_deferred()

func _update() -> void:
	bar.value = health.hp
