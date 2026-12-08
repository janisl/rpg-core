class_name Level
extends Node3D

@export var connectors: Array[Node3D]
@export var ambient_illumination: float
@export var music: AudioStream


func _ready() -> void:
	if LevelManager.is_loading:
		EventBus.load_level_finished.connect(_on_load_level_finished)
	else:
		_on_load_level_finished()
	GameManager.game_state = GameManager.GameState.LEVEL


func move_player_to_connector(player: Player, connector_name: String) -> void:
	for node in connectors:
		if node.get_name() == connector_name:
			player.global_position = node.global_position
			player.global_rotation = node.global_rotation
			player.velocity = Vector3.ZERO
			return


func _on_load_level_finished() -> void:
	AudioManager.play_music(music)
