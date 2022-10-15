class_name StateMachine
extends Node

# Emitted when transitioning to a new state.
signal transitioned(state_name)

# Path to the initial active state. We export it to be able to pick the initial state in the inspector.
@export var initial_state := NodePath()

# The current active state. At the start of the game, we get the `initial_state`.
@onready var state: State = get_node(initial_state)

# Called when the node enters the scene tree for the first time.
func _ready():
	await owner.ready
	# The state machine assigns itself to the State objects' state_machine property.
	for child in get_children():
		child.state_machine = self
	state.enter()


func _unhandled_input(event):
	state.handle_input(event)
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	state.update(delta)
	
func _physics_process(delta):
	state.physics_update(delta)

func transition_to(state_name: String, msg: Dictionary = {}):
	if not has_node(state_name):
		return
		
	state.exit()
	state = get_node(state_name)
	state.enter(msg)
	emit_signal("transitioned", state.name)
