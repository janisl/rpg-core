class_name SaveGameScreen
extends Control

signal back_pressed
signal game_saved

@onready var saves_list_control: SavesListControl = $SavesListControl

var _screen_image: Image


func init(screen_image: Image) -> void:
	_screen_image = screen_image
	saves_list_control.fill_list()


func _on_back_button_pressed() -> void:
	back_pressed.emit()


func _on_saves_list_control_slot_clicked(save_slot_info: SaveSlotInfo) -> void:
	LevelManager.save_game(save_slot_info.slot, _screen_image)
	game_saved.emit()


func _on_new_save_button_pressed() -> void:
	var slot := LevelManager.get_next_available_slot()
	LevelManager.save_game(slot, _screen_image)
	game_saved.emit()
