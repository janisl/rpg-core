class_name LoadGameScreen
extends Control

signal back_pressed
signal game_loaded

@onready var saves_list_control: SavesListControl = $SavesListControl


func init() -> void:
	saves_list_control.fill_list()


func _on_back_button_pressed() -> void:
	back_pressed.emit()


func _on_saves_list_control_slot_clicked(save_slot_info: SaveSlotInfo) -> void:
	LevelManager.load_game(save_slot_info.slot)
	game_loaded.emit()
