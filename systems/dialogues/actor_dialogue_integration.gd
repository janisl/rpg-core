class_name ActorDialogueIntegration
extends Node

const ITEMS_ROOT = "res://items/"

@onready var actor: Actor = $".."


func get_attribute(attribute: BaseAttribute.AttributeType) -> float:
	return actor.attributes[attribute].value


func check_attribute(attribute: BaseAttribute.AttributeType, required: float) -> bool:
	return actor.attributes[attribute].value >= required


func get_money() -> float:
	return actor.attributes[BaseAttribute.AttributeType.CURRENCY].value


func check_money(required: float) -> bool:
	return actor.attributes[BaseAttribute.AttributeType.CURRENCY].value >= required


func add_money(amount: float) -> void:
	actor.increase_attribute(BaseAttribute.AttributeType.CURRENCY, amount, BaseAttribute.ValueType.CURRENT)


func remove_money(amount: float) -> bool:
	if not check_money(amount):
		return false
	actor.decrease_attribute(BaseAttribute.AttributeType.CURRENCY, amount)
	return true


func _get_item(item_id: StringName) -> ItemData:
	var file_name := ITEMS_ROOT + item_id + ".tres"
	var item: ItemData = load(file_name)
	assert(item, "Item %s does not exist" % item_id)
	return item
