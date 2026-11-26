extends Node

var _sfx_bus_index: int
var _music_bus_index: int


func _ready() -> void:
	_sfx_bus_index = AudioServer.get_bus_index(&"SFX")
	_music_bus_index = AudioServer.get_bus_index(&"Music")

	EventBus.settings_changed.connect(_apply_settings)
	_apply_settings()


func play_sound_3d(sfx: AudioStream, position: Vector3, volume := 0.0) -> void:
	if not sfx:
		return

	var player := AudioStreamPlayer3D.new()
	get_tree().current_scene.add_child(player)
	player.stream = sfx
	player.bus = "SFX"
	player.global_position = position
	player.volume_db = volume
	player.finished.connect(player.queue_free)
	player.play()


func play_ui_sound(sfx: AudioStream, volume := 0.0) -> void:
	if not sfx:
		return

	var player := AudioStreamPlayer.new()
	get_tree().current_scene.add_child(player)
	player.stream = sfx
	player.bus = "SFX"
	player.volume_db = volume
	player.finished.connect(player.queue_free)
	player.play()


func _apply_settings() -> void:
	AudioServer.set_bus_volume_db(_sfx_bus_index, linear_to_db(SettingsManager.settings.sfx_volume))
	AudioServer.set_bus_volume_db(_music_bus_index, linear_to_db(SettingsManager.settings.music_volume))
