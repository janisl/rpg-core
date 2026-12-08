class_name GameOverScreen
extends Control

@onready var main_screen: Control = $MainScreen
@onready var load_game_screen: LoadGameScreen = $LoadGameScreen


func show_screen() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	main_screen.show()
	load_game_screen.hide()
	show()


func hide_screen() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().paused = false
	hide()


func esc_pressed() -> void:
	if load_game_screen.visible:
		_on_load_game_screen_back_pressed()


func _on_load_game_button_pressed() -> void:
	main_screen.hide()
	load_game_screen.init()
	load_game_screen.show()


func _on_load_game_screen_back_pressed() -> void:
	load_game_screen.hide()
	main_screen.show()


func _on_load_game_screen_game_loaded() -> void:
	hide_screen()


func _on_quit_button_pressed() -> void:
	get_tree().quit()


func _on_quit_to_title_button_pressed() -> void:
	hide_screen()
	LevelManager.show_title()
