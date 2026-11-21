class_name QuestTaskControl
extends PanelContainer

var _task: QuestTaskData
var _task_state: Dictionary

@onready var name_label: Label = %NameLabel


func init(task: QuestTaskData, task_state: Dictionary) -> void:
	_task = task
	_task_state = task_state
	_update()


func _update() -> void:
	name_label.text = tr(_task.description)
	if _task.counter_goal > 0:
		name_label.text += " " + str(_task_state.get(QuestManager.TASK_COUNTER_KEY, 0)) + "/" + str(_task.counter_goal)
	match _task_state.get(QuestManager.TASK_STATUS_KEY, QuestManager.TaskStatus.HIDDEN):
		QuestManager.TaskStatus.ACTIVE:
			name_label.modulate = Color.WHITE
		QuestManager.TaskStatus.COMPLETED:
			name_label.modulate = Color.DIM_GRAY
		QuestManager.TaskStatus.FAILED:
			name_label.modulate = Color.DARK_RED
