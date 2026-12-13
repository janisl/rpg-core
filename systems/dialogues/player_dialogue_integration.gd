class_name PlayerDialogueIntegration
extends ActorDialogueIntegration

@onready var player: Player = $".."


func item_count(item_id: String) -> int:
	return player.inventory.get_available_amount(_get_item(item_id))


func has_item(item_id: String, amount: int = 1) -> bool:
	return item_count(item_id) >= amount


func give_item(item_id: String, amount: int = 1, metadata: Dictionary[String, Variant] = {}) -> void:
	var item := _get_item(item_id)
	player.inventory.add_item(item, amount, metadata)
	EventBus.show_notification.emit(tr("DIALOGUE ACTION Item added") + ": " + tr(item.display_name))


func take_item(item_id: String, amount: int = 1) -> bool:
	var item := _get_item(item_id)
	if not player.inventory.remove_item(item, amount):
		return false
	EventBus.show_notification.emit(tr("DIALOGUE ACTION Item removed") + ": " + tr(item.display_name))
	return true


func get_attribute(attribute: BaseAttribute.AttributeType) -> float:
	return player.player_attributes[attribute].value


func check_attribute(attribute: BaseAttribute.AttributeType, required: float) -> bool:
	return player.player_attributes[attribute].value >= required


func get_money() -> float:
	return player.player_attributes[BaseAttribute.AttributeType.CURRENCY].value


func check_money(required: float) -> bool:
	return player.player_attributes[BaseAttribute.AttributeType.CURRENCY].value >= required


func add_money(amount: float) -> void:
	player.increase_attribute(BaseAttribute.AttributeType.CURRENCY, amount, BaseAttribute.ValueType.CURRENT)


func remove_money(amount: float) -> bool:
	if not check_money(amount):
		return false
	player.decrease_attribute(BaseAttribute.AttributeType.CURRENCY, amount)
	return true
