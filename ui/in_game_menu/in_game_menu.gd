class_name InGameMenu
extends Control

@onready var main_screen: Control = $MainScreen
@onready var load_game_screen: LoadGameScreen = $LoadGameScreen
@onready var save_game_screen: SaveGameScreen = $SaveGameScreen


func show_screen() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	show()


func hide_screen() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().paused = false
	hide()


func _on_load_game_button_pressed() -> void:
	main_screen.hide()
	load_game_screen.show()


func _on_load_game_screen_back_pressed() -> void:
	load_game_screen.hide()
	main_screen.show()


func _on_save_game_button_pressed() -> void:
	main_screen.hide()
	save_game_screen.show()


func _on_save_game_screen_back_pressed() -> void:
	save_game_screen.hide()
	main_screen.show()
