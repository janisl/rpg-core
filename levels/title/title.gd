extends Level


func _ready() -> void:
	super()
	UserInterface.show_main_menu()


func _exit_tree() -> void:
	UserInterface.hide_main_menu()
