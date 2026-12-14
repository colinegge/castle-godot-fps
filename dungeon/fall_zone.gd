extends Area3D
class_name FallZone

@export var damage := 20.0

func _ready() -> void:
	body_entered.connect(on_body_entered)

func on_body_entered(body: Node3D) -> void:
	if body is PlayerCharacter:
		(body as PlayerCharacter).handle_fall.call_deferred(damage)
