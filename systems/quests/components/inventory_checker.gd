class_name InventoryChecker
extends Node

signal item_found

@export var container_to_check: InteractableContainer
@export var item_to_check_for: ItemData


func check_inventory() -> void:
	if _is_item_in_inventory(item_to_check_for, container_to_check.inventory):
		item_found.emit()


func _is_item_in_inventory(sought_item: ItemData, inventory: Inventory) -> bool:
	for slot in inventory.slots:
		if slot.item == sought_item:
			return true
	return false
