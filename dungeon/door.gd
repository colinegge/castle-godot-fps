extends Node3D
class_name Door

signal closed

@export var closed_door : Node3D
@export var door_frame : Node3D
@export var light : Light3D
@export var sconces : Array[Sconce]
@export var clearance : Area3D
@export var open_offset := Vector3(0, 4.2, 0)
@export var move_time := 0.4
@export var close_time := 0.4

var closed_position : Vector3
var is_open := false
var close_pending := false
var tween : Tween
var close_condition : Callable

func _ready() -> void:
	closed_position = closed_door.position
	set_physics_process(false)
	set_light(light.visible)

func open(instant := false) -> void:
	is_open = true
	close_pending = false
	set_physics_process(false)
	move_to(closed_position + open_offset, instant)

func close(instant := false) -> void:
	is_open = false
	if instant:
		set_light(false)
		move_to(closed_position, true)
		return
	close_pending = true
	set_physics_process(true)

func set_light(on: bool) -> void:
	light.visible = on
	for sconce in sconces:
		sconce.lit = on

func remove_blocker() -> void:
	closed_door.queue_free()
	door_frame.queue_free()
	clearance.queue_free()

func is_blocked() -> bool:
	for body in clearance.get_overlapping_bodies():
		if body is CharacterBody3D:
			return true
	return false

func _physics_process(_delta: float) -> void:
	if is_open:
		set_physics_process(false)
		return
	if is_blocked() or (close_condition.is_valid() and not close_condition.call()):
		if not close_pending:
			close_pending = true
			move_to(closed_position + open_offset, false)
		return
	if close_pending:
		close_pending = false
		move_to(closed_position, false, close_time)
		tween.finished.connect(on_closed)
	elif not tween or not tween.is_running():
		set_physics_process(false)

func move_to(target: Vector3, instant: bool, time := move_time) -> void:
	if tween:
		tween.kill()
	if instant:
		closed_door.position = target
		return
	tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(closed_door, "position", target, time)

func on_closed() -> void:
	set_light(false)
	closed.emit()
