extends Menu
class_name SettingsMenu

signal closed

@export var sensitivity_slider : HSlider
@export var sensitivity_label : Label
@export var quantize_toggle : CheckButton
@export var resolution_option : OptionButton
@export var back_button : Button

func _ready() -> void:
	super()
	sensitivity_slider.value_changed.connect(_on_sensitivity_changed)
	quantize_toggle.toggled.connect(Settings.set_quantize)
	resolution_option.item_selected.connect(func(index: int): Settings.set_retro_resolution(index == 0))
	back_button.pressed.connect(close)
	resolution_option.get_popup().add_theme_font_size_override("font_size", resolution_option.get_theme_font_size("font_size"))

func show_menu() -> void:
	sensitivity_slider.set_value_no_signal(Settings.mouse_sensitivity)
	_update_sensitivity_label()
	quantize_toggle.set_pressed_no_signal(Settings.quantize)
	resolution_option.select(0 if Settings.retro_resolution else 1)
	super()

func close() -> void:
	Settings.save_settings()
	closed.emit()

func _on_sensitivity_changed(value: float) -> void:
	Settings.set_mouse_sensitivity(value)
	_update_sensitivity_label()

func _update_sensitivity_label() -> void:
	sensitivity_label.text = "%.3f" % Settings.mouse_sensitivity
