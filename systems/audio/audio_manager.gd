extends Node

const SFX_BUS_NAME = &"SFX"
const MUSIC_BUS_NAME = &"Music"
const UI_BUS_NAME = &"UI"

var _sfx_bus_index: int
var _music_bus_index: int

var _music_player: AudioStreamPlayer


func _ready() -> void:
	_sfx_bus_index = AudioServer.get_bus_index(SFX_BUS_NAME)
	_music_bus_index = AudioServer.get_bus_index(MUSIC_BUS_NAME)

	EventBus.settings_changed.connect(_apply_settings)
	_apply_settings()


func play_sound_3d(sfx: AudioStream, position: Vector3, volume := 0.0) -> void:
	if not sfx:
		return

	var player := AudioStreamPlayer3D.new()
	get_tree().current_scene.add_child(player)
	player.stream = sfx
	player.bus = SFX_BUS_NAME
	player.global_position = position
	player.volume_db = volume
	player.finished.connect(player.queue_free)
	player.play()


func play_ui_sound(sfx: AudioStream, volume := 0.0) -> void:
	if not sfx:
		return

	var player := AudioStreamPlayer.new()
	add_child(player)
	player.stream = sfx
	player.bus = UI_BUS_NAME
	player.volume_db = volume
	player.finished.connect(player.queue_free)
	player.play()


func play_music(stream: AudioStream) -> void:
	if _music_player and _music_player.stream == stream:
		return

	await stop_music()
	if not stream:
		return

	_music_player = AudioStreamPlayer.new()
	add_child(_music_player)
	_music_player.stream = stream
	_music_player.bus = MUSIC_BUS_NAME
	_music_player.play()
	_music_player.finished.connect(_music_player.play)


func stop_music() -> void:
	if not _music_player:
		return
	var tween := create_tween()
	tween.tween_property(_music_player, "volume_linear", 0.0, 0.3)
	await tween.finished
	_music_player.queue_free()


func _apply_settings() -> void:
	AudioServer.set_bus_volume_db(_sfx_bus_index, linear_to_db(SettingsManager.settings.sfx_volume))
	AudioServer.set_bus_volume_db(_music_bus_index, linear_to_db(SettingsManager.settings.music_volume))
