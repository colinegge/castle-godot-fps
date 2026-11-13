@tool
extends EditorPlugin

const PLAYER_SCENE := "res://player/player_character.tscn"
const OVERLAY_PATH := "CanvasLayer/ColorRect"
const META_SECTION := "palette_preview"
const META_KEY := "enabled"
const VIEWPORT_COUNT := 4

var _button: Button
var _layers: Array[CanvasLayer] = []

func _enter_tree() -> void:
	_button = Button.new()
	_button.text = "Palette"
	_button.tooltip_text = "Preview the player's colour-quantize overlay in the 3D viewports."
	_button.toggle_mode = true
	_button.flat = true
	_button.toggled.connect(_on_toggled)
	add_control_to_container(CONTAINER_SPATIAL_EDITOR_MENU, _button)
	var enabled: bool = EditorInterface.get_editor_settings().get_project_metadata(META_SECTION, META_KEY, false)
	_button.set_pressed_no_signal(enabled)
	if enabled:
		_show_overlay.call_deferred()

func _exit_tree() -> void:
	_hide_overlay()
	remove_control_from_container(CONTAINER_SPATIAL_EDITOR_MENU, _button)
	_button.queue_free()

func _on_toggled(pressed: bool) -> void:
	EditorInterface.get_editor_settings().set_project_metadata(META_SECTION, META_KEY, pressed)
	if pressed:
		_show_overlay()
	else:
		_hide_overlay()

func _show_overlay() -> void:
	_hide_overlay()
	var material := _find_player_overlay_material()
	if material == null:
		push_warning("Palette Preview: no overlay material found on %s in %s" % [OVERLAY_PATH, PLAYER_SCENE])
		return
	for i in VIEWPORT_COUNT:
		var viewport := EditorInterface.get_editor_viewport_3d(i)
		if viewport == null:
			continue
		var layer := CanvasLayer.new()
		var rect := ColorRect.new()
		rect.material = material
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		layer.add_child(rect)
		viewport.add_child(layer)
		_layers.append(layer)

func _hide_overlay() -> void:
	for layer in _layers:
		if is_instance_valid(layer):
			layer.queue_free()
	_layers.clear()

func _find_player_overlay_material() -> Material:
	var scene := load(PLAYER_SCENE) as PackedScene
	if scene == null:
		return null
	var state := scene.get_state()
	for node_idx in state.get_node_count():
		if not String(state.get_node_path(node_idx)).ends_with(OVERLAY_PATH):
			continue
		for prop_idx in state.get_node_property_count(node_idx):
			if state.get_node_property_name(node_idx, prop_idx) == &"material":
				var material := state.get_node_property_value(node_idx, prop_idx) as Material
				return material.duplicate() if material else null
	return null
