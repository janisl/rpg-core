extends Node3D


func _ready() -> void:
	UserInterface.show_main_menu()


func _exit_tree() -> void:
	UserInterface.hide_main_menu()
