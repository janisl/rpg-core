class_name QuestsTab
extends Control

const QUEST_CONTROL = preload("uid://c0uv3lcee8g4h")
const QUEST_TASK_CONTROL = preload("uid://bm0k1ld4t7ue3")

@onready var quest_list: VBoxContainer = %QuestList
@onready var detils_container: ScrollContainer = $DetilsContainer
@onready var name_label: Label = %NameLabel
@onready var status_label: Label = %StatusLabel
@onready var description_label: RichTextLabel = %DescriptionLabel
@onready var tasks_container: VBoxContainer = %TasksContainer

func on_show() -> void:
	detils_container.hide()
	_clear()
	_populate_list(QuestManager.QuestStatus.ACTIVE)
	_populate_list(QuestManager.QuestStatus.COMPLETED)
	_populate_list(QuestManager.QuestStatus.FAILED)


func _clear() -> void:
	for c in quest_list.get_children():
		c.queue_free()


func _populate_list(status: QuestManager.QuestStatus) -> void:
	for quest in QuestManager.quests:
		var state := QuestManager.get_quest_state(quest)
		if state.get(QuestManager.QUEST_STATUS_KEY, QuestManager.QuestStatus.NONE) != status:
			continue
		var item: QuestControl = QUEST_CONTROL.instantiate()
		quest_list.add_child(item)
		item.init(quest, state)
		item.clicked.connect(_on_item_clicked)


func _on_item_clicked(quest: QuestData, quest_state: Dictionary) -> void:
	name_label.text = quest.title
	description_label.text = quest.description
	match quest_state.get(QuestManager.QUEST_STATUS_KEY, QuestManager.QuestStatus.NONE):
		QuestManager.QuestStatus.ACTIVE:
			status_label.text = tr("QUEST STATUS Active")
		QuestManager.QuestStatus.COMPLETED:
			status_label.text = tr("QUEST STATUS Completed")
		QuestManager.QuestStatus.FAILED:
			status_label.text = tr("QUEST STATUS Failed")
	_clear_tasks()
	_populate_task_list(quest, quest_state)
	detils_container.show()


func _clear_tasks() -> void:
	for c in tasks_container.get_children():
		c.queue_free()


func _populate_task_list(quest: QuestData, quest_state: Dictionary) -> void:
	for task in quest.tasks:
		var state := QuestManager.get_task_state(quest_state, task.id)
		if state.get(QuestManager.TASK_STATUS_KEY, QuestManager.TaskStatus.HIDDEN) == QuestManager.TaskStatus.HIDDEN:
			continue
		var item: QuestTaskControl = QUEST_TASK_CONTROL.instantiate()
		tasks_container.add_child(item)
		item.init(task, state)
