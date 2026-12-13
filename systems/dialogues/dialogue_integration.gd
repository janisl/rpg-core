extends Node

const QUESTS_ROOT = "res://quests/"


func get_world_property(key: StringName, default: Variant = null) -> Variant:
	return LevelManager.world_properties.get(key, default)


func set_world_property(key: StringName, value: Variant) -> void:
	LevelManager.world_properties[key] = value


func start_quest(quest_id: StringName) -> void:
	QuestManager.start_quest(_get_quest(quest_id))


func complete_quest(quest_id: StringName) -> void:
	QuestManager.complete_quest(_get_quest(quest_id))


func fail_quest(quest_id: StringName) -> void:
	QuestManager.fail_quest(_get_quest(quest_id))


func start_task(quest_id: StringName, task_id: StringName) -> void:
	QuestManager.start_task(_get_quest(quest_id), task_id)


func complete_task(quest_id: StringName, task_id: StringName) -> void:
	QuestManager.complete_task(_get_quest(quest_id), task_id)


func fail_task(quest_id: StringName, task_id: StringName) -> void:
	QuestManager.fail_task(_get_quest(quest_id), task_id)


func advance_to_next_task(quest_id: StringName, completed_task_id: StringName, next_task_id: StringName) -> void:
	QuestManager.advance_to_next_task(_get_quest(quest_id), completed_task_id, next_task_id)


func update_task_counter(quest_id: StringName, task_id: StringName, change: int) -> void:
	QuestManager.update_task_counter(_get_quest(quest_id), task_id, change)


func is_quest_active(quest_id: StringName) -> bool:
	return QuestManager.is_quest_active(_get_quest(quest_id))


func is_task_active(quest_id: StringName, task_id: StringName) -> bool:
	return QuestManager.is_task_active(_get_quest(quest_id), task_id)


func _get_quest(quest_id: StringName) -> QuestData:
	var file_name := QUESTS_ROOT + quest_id + ".tres"
	var quest: QuestData = load(file_name)
	assert(quest, "Quest %s does not exist" % quest_id)
	return quest
