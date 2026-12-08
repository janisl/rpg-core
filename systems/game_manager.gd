extends Node

enum GameState {
	TITLE,
	LEVEL,
	DEAD,
}

var game_state: GameState


func can_save() -> bool:
	return game_state == GameState.LEVEL
