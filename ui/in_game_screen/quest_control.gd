class_name QuestControl
extends PanelContainer

signal clicked(quest: QuestData, quest_state: Dictionary)

var _quest: QuestData
var _quest_state: Dictionary

@onready var name_label: Label = %NameLabel


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			clicked.emit(_quest, _quest_state)


func init(quest: QuestData, quest_state: Dictionary) -> void:
	_quest = quest
	_quest_state = quest_state
	_update()


func _update() -> void:
	name_label.text = tr(_quest.title)
	match _quest_state.get(QuestManager.QUEST_STATUS_KEY, QuestManager.QuestStatus.NONE):
		QuestManager.QuestStatus.ACTIVE:
			name_label.modulate = Color.WHITE
		QuestManager.QuestStatus.COMPLETED:
			name_label.modulate = Color.DIM_GRAY
		QuestManager.QuestStatus.FAILED:
			name_label.modulate = Color.DARK_RED
