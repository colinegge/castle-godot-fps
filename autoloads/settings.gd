extends Node
class_name SettingsManager

signal changed

const PATH := "user://settings.cfg"
const RETRO_HEIGHT := 360.0

var mouse_sensitivity := 0.115
var quantize := true
var retro_resolution := false

func _ready() -> void:
	load_settings()
	var root := get_tree().root
	changed.connect(apply_resolution.bind(root))
	root.size_changed.connect(apply_resolution.bind(root))
	apply_resolution(root)

func set_mouse_sensitivity(value: float) -> void:
	mouse_sensitivity = value
	changed.emit()

func set_quantize(value: bool) -> void:
	quantize = value
	changed.emit()

func set_retro_resolution(value: bool) -> void:
	retro_resolution = value
	changed.emit()

func apply_resolution(viewport: Viewport) -> void:
	viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_NEAREST
	if not retro_resolution:
		viewport.scaling_3d_scale = 1.0
		return
	# fraction of full render esolution to get retro resolution
	var height: int = (viewport as Window).size.y if viewport is Window else (viewport as SubViewport).size.y
	viewport.scaling_3d_scale = clampf(RETRO_HEIGHT / height, 0.1, 1.0)

func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(PATH) != OK:
		return
	mouse_sensitivity = config.get_value("input", "mouse_sensitivity", mouse_sensitivity)
	retro_resolution = config.get_value("video", "retro_resolution", retro_resolution)

func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("input", "mouse_sensitivity", mouse_sensitivity)
	config.set_value("video", "quantize", quantize)
	config.set_value("video", "retro_resolution", retro_resolution)
	config.save(PATH)
