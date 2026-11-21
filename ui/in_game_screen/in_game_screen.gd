class_name InGameScreen
extends Control

@onready var inventory_tab: InventoryTab = $TabContainer/Inventory
@onready var quests_tab: QuestsTab = $TabContainer/Quests


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("inventory"):
		hide_screen()
		get_viewport().set_input_as_handled()


func connect_to_player(player: Player) -> void:
	inventory_tab.connect_to_player(player)


func show_screen() -> void:
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	inventory_tab.on_show()
	quests_tab.on_show()


func hide_screen() -> void:
	visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
