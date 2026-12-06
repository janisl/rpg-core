extends BTAction


func _tick(_delta: float) -> Status:
	var npc := agent as Npc
	npc.hearing_detection.reset()
	npc.sight_detection.reset()
	return SUCCESS
