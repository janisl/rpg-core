class_name SaveItem
extends Control

signal clicked(save_slot_info: SaveSlotInfo)
signal delete_clicked(save_slot_info: SaveSlotInfo)

@onready var texture_rect: TextureRect = %TextureRect
@onready var time_label: Label = %TimeLabel

var _save_slot_info: SaveSlotInfo


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			clicked.emit(_save_slot_info)


func init(save_slot_info: SaveSlotInfo) -> void:
	_save_slot_info = save_slot_info
	texture_rect.texture = LevelManager.get_slot_screenshot(save_slot_info.slot)
	time_label.text = Time.get_datetime_string_from_unix_time(save_slot_info.savetime)


func _on_button_pressed() -> void:
	delete_clicked.emit(_save_slot_info)
