class_name InGameMenu
extends Control

@onready var main_screen: Control = $MainScreen
@onready var load_game_screen: LoadGameScreen = $LoadGameScreen
@onready var save_game_screen: SaveGameScreen = $SaveGameScreen
@onready var settings_screen: SettingsScreen = $SettingsScreen

var _screen_image: Image


func show_screen() -> void:
	_screen_image = get_viewport().get_texture().get_image()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	main_screen.show()
	load_game_screen.hide()
	save_game_screen.hide()
	settings_screen.hide()
	show()


func hide_screen() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().paused = false
	hide()


func _on_load_game_button_pressed() -> void:
	main_screen.hide()
	load_game_screen.init()
	load_game_screen.show()


func _on_load_game_screen_back_pressed() -> void:
	load_game_screen.hide()
	main_screen.show()


func _on_save_game_button_pressed() -> void:
	main_screen.hide()
	save_game_screen.init(_screen_image)
	save_game_screen.show()


func _on_save_game_screen_back_pressed() -> void:
	save_game_screen.hide()
	main_screen.show()


func _on_load_game_screen_game_loaded() -> void:
	hide_screen()


func _on_save_game_screen_game_saved() -> void:
	hide_screen()


func _on_new_game_button_pressed() -> void:
	LevelManager.start_new_game("res://levels/test.tscn")
	hide_screen()


func _on_settings_button_pressed() -> void:
	main_screen.hide()
	settings_screen.init()
	settings_screen.show()


func _on_settings_screen_closed() -> void:
	settings_screen.hide()
	main_screen.show()


func _on_quit_button_pressed() -> void:
	get_tree().quit()
