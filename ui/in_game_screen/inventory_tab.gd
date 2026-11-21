class_name InventoryTab
extends Control

@onready var inventory_list: InventoryList = %InventoryList
@onready var detailsl_container: ScrollContainer = %DetailslContainer
@onready var name_label: Label = %NameLabel
@onready var icon_rect: TextureRect = %IconRect
@onready var description_label: Label = %DescriptionLabel
@onready var equip_button: Button = %EquipButton
@onready var unequip_button: Button = %UnequipButton
@onready var use_button: Button = %UseButton
@onready var drop_button: Button = %DropButton

var _player: Player
var _selected_item: ItemStack


func connect_to_player(player: Player) -> void:
	_player = player
	inventory_list.connect_to_inventory(player.inventory)


func on_show() -> void:
	_selected_item = null
	detailsl_container.hide()


func _on_inventory_list_item_selected(item: ItemStack) -> void:
	_selected_item = item
	name_label.text = tr(item.item.display_name)
	icon_rect.texture = item.item.icon
	description_label.text = tr(item.item.description)
	equip_button.visible = item.item is WieldableData and _player.wield_controller.current_item_stack != item
	unequip_button.visible = item.item is WieldableData and _player.wield_controller.current_item_stack == item
	use_button.visible = item.item is ConsumableItem
	drop_button.visible = item.item.drop_stack_size > 0 and _player.wield_controller.current_item_stack != item
	detailsl_container.show()


func _on_equip_button_pressed() -> void:
	_player.wield_controller.switch_wieldable(_selected_item)


func _on_unequip_button_pressed() -> void:
	_player.wield_controller.switch_wieldable(null)


func _on_use_button_pressed() -> void:
	_player.inventory.use_item(_selected_item)
	if not _selected_item.is_valid:
		detailsl_container.hide()


func _on_drop_button_pressed() -> void:
	_player.drop_item(_selected_item)
	if not _selected_item.is_valid:
		detailsl_container.hide()
