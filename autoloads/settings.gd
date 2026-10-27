extends Node
class_name SettingsManager

signal changed

const PATH := "user://settings.cfg"
const RETRO_SCALE := 0.25

var mouse_sensitivity := 0.115
var quantize := true
var retro_resolution := true

func _ready() -> void:
	load_settings()
	changed.connect(apply_resolution.bind(get_tree().root))
	apply_resolution(get_tree().root)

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
	viewport.scaling_3d_scale = RETRO_SCALE if retro_resolution else 1.0

func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(PATH) != OK:
		return
	mouse_sensitivity = config.get_value("input", "mouse_sensitivity", mouse_sensitivity)
	quantize = config.get_value("video", "quantize", quantize)
	retro_resolution = config.get_value("video", "retro_resolution", retro_resolution)

func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("input", "mouse_sensitivity", mouse_sensitivity)
	config.set_value("video", "quantize", quantize)
	config.set_value("video", "retro_resolution", retro_resolution)
	config.save(PATH)
