class_name SettingsScreen
extends Control

signal closed

@onready var mouse_sensitivity_slider: HSlider = %MouseSensitivitySlider
@onready var invert_y_axis_check_button: CheckButton = %InvertYAxisCheckButton
@onready var toggle_crouch_check_button: CheckButton = %ToggleCrouchCheckButton
@onready var sfx_volume_slider: HSlider = %SfxVolumeSlider
@onready var music_volume_slider: HSlider = %MusicVolumeSlider
@onready var v_sync_check_button: CheckButton = %VSyncCheckButton
@onready var msaa_option_button: OptionButton = %MsaaOptionButton
@onready var fullscreen_check_button: CheckButton = %FullscreenCheckButton


func init() -> void:
	mouse_sensitivity_slider.value = SettingsManager.settings.mouse_sensitivity * 10000 - 1
	invert_y_axis_check_button.button_pressed = SettingsManager.settings.invert_y_axis
	toggle_crouch_check_button.button_pressed = SettingsManager.settings.toggle_crouch

	fullscreen_check_button.button_pressed = SettingsManager.settings.fullscreen
	v_sync_check_button.button_pressed = SettingsManager.settings.vsync
	msaa_option_button.selected = SettingsManager.settings.msaa

	sfx_volume_slider.value = SettingsManager.settings.sfx_volume
	music_volume_slider.value = SettingsManager.settings.music_volume


func _on_back_button_pressed() -> void:
	closed.emit()


func _on_apply_button_pressed() -> void:
	SettingsManager.settings.mouse_sensitivity = (mouse_sensitivity_slider.value + 1) / 10000.0
	SettingsManager.settings.invert_y_axis = invert_y_axis_check_button.button_pressed
	SettingsManager.settings.toggle_crouch = toggle_crouch_check_button.button_pressed

	SettingsManager.settings.fullscreen = fullscreen_check_button.button_pressed
	SettingsManager.settings.vsync = v_sync_check_button.button_pressed
	SettingsManager.settings.msaa = msaa_option_button.selected

	SettingsManager.settings.sfx_volume = sfx_volume_slider.value
	SettingsManager.settings.music_volume = music_volume_slider.value

	SettingsManager.save()
	EventBus.settings_changed.emit()
	closed.emit()
