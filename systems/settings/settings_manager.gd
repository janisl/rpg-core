extends Node

const SETTINGS_FILE = "user://setttings.tres"
const DEFAULT_SETTINGS = preload("uid://lm0cisl7a74v")

var settings: SettingsData


func _ready() -> void:
	settings = _read_settings()
	if not settings:
		settings = DEFAULT_SETTINGS


func save() -> void:
	_write_settings(settings)


func _read_settings() -> SettingsData:
	return ResourceLoader.load(SETTINGS_FILE, "", ResourceLoader.CACHE_MODE_IGNORE)


func _write_settings(data: SettingsData) -> void:
	ResourceSaver.save(data, SETTINGS_FILE, ResourceSaver.FLAG_CHANGE_PATH)
