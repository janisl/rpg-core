class_name SettingsData
extends Resource

@export_group("Input device settings")
@export_range(0, 10, 0.001, "radians_as_degrees") var mouse_sensitivity := 0.001
@export var joypad_deadzone := 0.25
@export_range(0, 10, 0.001, "radians_as_degrees") var joypad_horizontal_sensitivity := deg_to_rad(2.0)
@export_range(0, 10, 0.001, "radians_as_degrees") var joypad_vertical_sensitivity := deg_to_rad(2.0)
@export var invert_y_axis := false
@export var toggle_crouch := false

@export_group("Graphics settings")
@export var fullscreen := true
@export var msaa := 0
@export var vsync := true

@export_group("Sound settings")
@export var sfx_volume := 1.0
@export var music_volume := 1.0
