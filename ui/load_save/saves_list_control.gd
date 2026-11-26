class_name SavesListControl
extends ScrollContainer

const SAVE_ITEM = preload("uid://2nisgg74lp88")

signal slot_clicked(save_slot_info: SaveSlotInfo)

@onready var saves_grid: GridContainer = %SavesGrid


func fill_list() -> void:
	for c in saves_grid.get_children():
		c.queue_free()

	var list := LevelManager.list_save_slots()
	for slot_info in list:
		var slot := SAVE_ITEM.instantiate() as SaveItem
		saves_grid.add_child(slot)
		slot.init(slot_info)
		slot.clicked.connect(_on_slot_clicked)
		slot.delete_clicked.connect(_on_slot_delete_clicked.bind(slot))


func _on_slot_clicked(save_slot_info: SaveSlotInfo) -> void:
	slot_clicked.emit(save_slot_info)


func _on_slot_delete_clicked(save_slot_info: SaveSlotInfo, save_item: SaveItem) -> void:
	LevelManager.delete_save(save_slot_info.slot)
	save_item.queue_free()
