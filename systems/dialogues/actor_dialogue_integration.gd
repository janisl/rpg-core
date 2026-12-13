class_name ActorDialogueIntegration
extends Node

const ITEMS_ROOT = "res://items/"

@onready var actor: Actor = $".."


func _get_item(item_id: StringName) -> ItemData:
	var file_name := ITEMS_ROOT + item_id + ".tres"
	var item: ItemData = load(file_name)
	assert(item, "Item %s does not exist" % item_id)
	return item
