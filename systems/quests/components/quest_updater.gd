@warning_ignore("missing_tool")
class_name QuestUpdater
extends DynamicObject

enum UpdateType {
	StartQuest,
	CompleteQuest,
	FailQuest,
	StartTask,
	CompleteTask,
	FailTask,
	ChangeCounter,
}

@export var quest_to_update: QuestData
@export var task_to_update: StringName
@export var update_type: UpdateType
@export var counter_change: int = 0

var has_been_triggered: bool


func save_state() -> Dictionary:
	var state := super()
	state[&"has_been_triggered"] = has_been_triggered
	return state


func load_state(state: Dictionary) -> void:
	super(state)
	has_been_triggered = state.get(&"has_been_triggered", false)


func update_quest() -> void:
	match update_type:
		UpdateType.StartQuest:
			QuestManager.start_quest(quest_to_update)

		UpdateType.CompleteQuest:
			QuestManager.complete_quest(quest_to_update)

		UpdateType.FailQuest:
			QuestManager.fail_quest(quest_to_update)

		UpdateType.StartTask:
			QuestManager.start_task(quest_to_update, task_to_update)

		UpdateType.CompleteTask:
			QuestManager.complete_task(quest_to_update, task_to_update)

		UpdateType.FailTask:
			QuestManager.fail_task(quest_to_update, task_to_update)

		UpdateType.ChangeCounter:
			if has_been_triggered:
				return
			if !QuestManager.is_quest_active(quest_to_update):
				QuestManager.start_quest(quest_to_update)
			QuestManager.update_task_counter(quest_to_update, task_to_update, counter_change)
			has_been_triggered = true


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		update_quest()


func _on_pickup_interaction_was_interacted_with() -> void:
	update_quest()


func _on_health_attribute_died(_hit_info: HitInfo) -> void:
	update_quest()
