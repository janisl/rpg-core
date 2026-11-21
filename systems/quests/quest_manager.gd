extends Node

enum QuestStatus {
	NONE,
	ACTIVE,
	COMPLETED,
	FAILED,
}

enum TaskStatus {
	HIDDEN,
	ACTIVE,
	COMPLETED,
	FAILED,
}

const QUEST_STATUS_KEY = &"status"
const QUEST_TASKS_KEY = &"tasks"

const TASK_STATUS_KEY = &"status"
const TASK_COUNTER_KEY = &"counter"

const QUEST_1 = preload("uid://dsq2mh3teqtnb")
const QUEST_2 = preload("uid://citivwukvkhci")

var quests: Dictionary[QuestData, Dictionary]


func _ready() -> void:
	start_quest(QUEST_1)
	start_quest(QUEST_2)
	var s1 := get_quest_state(QUEST_1)
	_set_task_status(s1, "t2", TaskStatus.COMPLETED)
	_set_task_status(s1, "t3", TaskStatus.FAILED)
	_set_quest_status(s1, QuestStatus.FAILED)
	var s2 := get_quest_state(QUEST_2)
	_set_quest_status(s2, QuestStatus.COMPLETED)


func start_quest(quest: QuestData) -> void:
	var quest_state := get_quest_state(quest)
	if quest_state.get(QUEST_STATUS_KEY, QuestStatus.NONE) >= QuestStatus.ACTIVE:
		return

	quest_state[QUEST_STATUS_KEY] = QuestStatus.ACTIVE
	_set_task_status(quest_state, quest.tasks[0].id, TaskStatus.ACTIVE)


func get_quest_state(quest: QuestData) -> Dictionary:
	if not quests.has(quest):
		quests[quest] = Dictionary();
	return quests[quest]


func get_task_state(quest_state: Dictionary, task_id: String) -> Dictionary:
	if not quest_state.has(QUEST_TASKS_KEY):
		quest_state[QUEST_TASKS_KEY] = Dictionary()
	var task_states: Dictionary = quest_state[QUEST_TASKS_KEY]
	if not task_states.has(task_id):
		task_states[task_id] = Dictionary()
	return task_states[task_id]


func _set_quest_status(quest_state: Dictionary, status: QuestStatus) -> void:
	quest_state[QUEST_STATUS_KEY] = status


func _set_task_status(quest_state: Dictionary, task_id: String, status: TaskStatus) -> void:
	var task_state := get_task_state(quest_state, task_id)
	task_state[TASK_STATUS_KEY] = status
