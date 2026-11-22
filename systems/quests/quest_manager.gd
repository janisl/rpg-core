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
	await get_tree().create_timer(5).timeout
	start_quest(QUEST_1)
	start_quest(QUEST_2)
	await get_tree().create_timer(5).timeout
	advance_to_next_task(QUEST_1, "t1", "t2")
	advance_to_next_task(QUEST_1, "t2", "t3")
	fail_quest(QUEST_1)
	await get_tree().create_timer(5).timeout
	update_task_counter(QUEST_2, "t1", 1)
	update_task_counter(QUEST_2, "t1", 1)
	update_task_counter(QUEST_2, "t1", 1)
	update_task_counter(QUEST_2, "t1", 1)
	update_task_counter(QUEST_2, "t1", 1)
	await get_tree().create_timer(5).timeout
	start_task(QUEST_2, "t2")
	complete_quest(QUEST_2)


func start_quest(quest: QuestData) -> void:
	var quest_state := get_quest_state(quest)
	if quest_state.get(QUEST_STATUS_KEY, QuestStatus.NONE) >= QuestStatus.ACTIVE:
		return

	_set_quest_status(quest_state, QuestStatus.ACTIVE)
	_set_task_status(quest_state, quest.tasks[0].id, TaskStatus.ACTIVE)

	EventBus.quest_started.emit(quest)


func complete_quest(quest: QuestData) -> void:
	var quest_state := get_quest_state(quest)
	if quest_state.get(QUEST_STATUS_KEY, QuestStatus.NONE) != QuestStatus.ACTIVE:
		return

	_set_quest_status(quest_state, QuestStatus.COMPLETED)
	_close_active_tasks(quest, quest_state, TaskStatus.COMPLETED)

	EventBus.quest_completed.emit(quest)


func fail_quest(quest: QuestData) -> void:
	var quest_state := get_quest_state(quest)
	if quest_state.get(QUEST_STATUS_KEY, QuestStatus.NONE) != QuestStatus.ACTIVE:
		return

	_set_quest_status(quest_state, QuestStatus.FAILED)
	_close_active_tasks(quest, quest_state, TaskStatus.FAILED)

	EventBus.quest_failed.emit(quest)


func start_task(quest: QuestData, task_id: StringName) -> void:
	var quest_state := get_quest_state(quest)
	if quest_state.get(QUEST_STATUS_KEY, QuestStatus.NONE) != QuestStatus.ACTIVE:
		return

	var task_state := get_task_state(quest_state, task_id)
	if task_state.get(TASK_STATUS_KEY, TaskStatus.HIDDEN) >= TaskStatus.ACTIVE:
		return

	task_state[TASK_STATUS_KEY] = TaskStatus.ACTIVE

	EventBus.quest_updated.emit(quest)


func complete_task(quest: QuestData, task_id: StringName) -> void:
	var quest_state := get_quest_state(quest)
	if quest_state.get(QUEST_STATUS_KEY, QuestStatus.NONE) != QuestStatus.ACTIVE:
		return

	var task_state := get_task_state(quest_state, task_id)
	if task_state.get(TASK_STATUS_KEY, TaskStatus.HIDDEN) != TaskStatus.ACTIVE:
		return

	task_state[TASK_STATUS_KEY] = TaskStatus.COMPLETED

	EventBus.quest_updated.emit(quest)


func fail_task(quest: QuestData, task_id: StringName) -> void:
	var quest_state := get_quest_state(quest)
	if quest_state.get(QUEST_STATUS_KEY, QuestStatus.NONE) != QuestStatus.ACTIVE:
		return

	var task_state := get_task_state(quest_state, task_id)
	if task_state.get(TASK_STATUS_KEY, TaskStatus.HIDDEN) != TaskStatus.ACTIVE:
		return

	task_state[TASK_STATUS_KEY] = TaskStatus.FAILED

	EventBus.quest_updated.emit(quest)


func advance_to_next_task(quest: QuestData, completed_task_id: StringName, next_task_id: StringName) -> void:
	complete_task(quest, completed_task_id)
	start_task(quest, next_task_id)


func update_task_counter(quest: QuestData, task_id: StringName, change: int) -> void:
	var quest_state := get_quest_state(quest)
	if quest_state.get(QUEST_STATUS_KEY, QuestStatus.NONE) != QuestStatus.ACTIVE:
		return

	var task := _get_task(quest, task_id)
	if task.counter_goal <= 0:
		return

	var task_state := get_task_state(quest_state, task_id)
	if task_state.get(TASK_STATUS_KEY, TaskStatus.HIDDEN) != TaskStatus.ACTIVE:
		return

	var count: int = task_state.get(TASK_COUNTER_KEY, 0)
	count = mini(count + change, task.counter_goal)
	task_state[TASK_COUNTER_KEY] = count

	if count == task.counter_goal:
		task_state[TASK_STATUS_KEY] = TaskStatus.COMPLETED

	EventBus.quest_updated.emit(quest)


func is_quest_active(quest: QuestData) -> bool:
	var quest_state := get_quest_state(quest)
	return quest_state.get(QUEST_STATUS_KEY, QuestStatus.NONE) == QuestStatus.ACTIVE


func is_task_active(quest: QuestData, task_id: StringName) -> bool:
	var quest_state := get_quest_state(quest)
	if quest_state.get(QUEST_STATUS_KEY, QuestStatus.NONE) != QuestStatus.ACTIVE:
		return false
	var task_state := get_task_state(quest_state, task_id)
	return task_state.get(TASK_STATUS_KEY, TaskStatus.HIDDEN) == TaskStatus.ACTIVE


func get_quest_state(quest: QuestData) -> Dictionary:
	if not quests.has(quest):
		quests[quest] = Dictionary();
	return quests[quest]


func get_task_state(quest_state: Dictionary, task_id: StringName) -> Dictionary:
	if not quest_state.has(QUEST_TASKS_KEY):
		quest_state[QUEST_TASKS_KEY] = Dictionary()
	var task_states: Dictionary = quest_state[QUEST_TASKS_KEY]
	if not task_states.has(task_id):
		task_states[task_id] = Dictionary()
	return task_states[task_id]


func _set_quest_status(quest_state: Dictionary, status: QuestStatus) -> void:
	quest_state[QUEST_STATUS_KEY] = status


func _set_task_status(quest_state: Dictionary, task_id: StringName, status: TaskStatus) -> void:
	var task_state := get_task_state(quest_state, task_id)
	task_state[TASK_STATUS_KEY] = status


func _close_active_tasks(quest: QuestData, quest_state: Dictionary, status: TaskStatus) -> void:
	for task in quest.tasks:
		var task_state := get_task_state(quest_state, task.id)
		if task_state.get(TASK_STATUS_KEY, TaskStatus.HIDDEN) == TaskStatus.ACTIVE:
			task_state[TASK_STATUS_KEY] = status


func _get_task(quest: QuestData, task_id: StringName) -> QuestTaskData:
	for task in quest.tasks:
		if task.id == task_id:
			return task
	assert(false, "Task " + task_id + " not found")
	return null
