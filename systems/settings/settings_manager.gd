extends Node

const SETTINGS_FILE = "user://setttings.tres"
const DEFAULT_SETTINGS = preload("uid://lm0cisl7a74v")

var settings: SettingsData


func _ready() -> void:
	settings = _read_settings()
	if not settings:
		settings = DEFAULT_SETTINGS

	EventBus.settings_changed.connect(_apply_graphics_settings)
	_apply_graphics_settings()


func save() -> void:
	_write_settings(settings)


func _read_settings() -> SettingsData:
	if not FileAccess.file_exists(SETTINGS_FILE):
		return null
	return ResourceLoader.load(SETTINGS_FILE, "", ResourceLoader.CACHE_MODE_IGNORE)


func _write_settings(data: SettingsData) -> void:
	ResourceSaver.save(data, SETTINGS_FILE, ResourceSaver.FLAG_CHANGE_PATH)


func _apply_graphics_settings() -> void:
	if settings.fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		#DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)

	if settings.vsync:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)

	var msaa := _convert_msaa(settings.msaa)
	get_viewport().msaa_2d = msaa
	get_viewport().msaa_3d = msaa


func _convert_msaa(index: int) -> Viewport.MSAA:
	match index:
		1:
			return Viewport.MSAA_2X
		2:
			return Viewport.MSAA_4X
		3:
			return Viewport.MSAA_8X
		_:
			return Viewport.MSAA_DISABLED
